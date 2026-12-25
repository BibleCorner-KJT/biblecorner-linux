# Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
"""Your study: bookmarks (with colours and notes) and Study Pads, kept here and in step with My KJT."""
import hashlib, json, re, threading, time, uuid
from gi.repository import GLib
from .core import STORE, NET, info, run_bg, log_problem

COLORS = {'yellow': '#f6d365', 'green': '#9be3a4', 'blue': '#9cc9f5', 'pink': '#f7a8c4', 'purple': '#c9a7f0'}


def rid(tr, book, ch, v):
    return hashlib.sha256(('%s|%s|%d|%d' % (tr, book, int(ch), int(v))).encode()).hexdigest()


class Study:
    def __init__(self):
        self.listeners = []
        self.syncing = False
        # 4.26: one sync at a time (sending what waits and taking the website's copy never overlap)
        self.lock = threading.Lock()
        self.again = False

    def listen(self, fn):
        self.listeners.append(fn)

    def changed(self):
        for fn in list(self.listeners):
            GLib.idle_add(lambda fn=fn: (fn(), False)[1])

    def user(self):
        return (STORE.kv('info') or {}).get('user')

    # reading
    def records(self):
        return STORE.records()

    def in_chapter(self, tr, book, ch):
        out = {}
        for r in STORE.records():
            if r.get('translation') == tr and r.get('book') == book and int(r.get('chapter', 0)) <= ch <= int(r.get('chapter_end') or r.get('chapter', 0)):
                c1, v1 = int(r['chapter']), int(r.get('verse') or 1)
                c2 = int(r.get('chapter_end') or c1); v2 = int(r.get('verse_end') or v1)
                span = (c2 - c1) * 400 + (v2 - v1)
                for v in range(1 if ch > c1 else v1, (v2 if ch == c2 else 400) + 1):
                    # 4.26: where bookmarks overlap, the one made for that verse (the shortest) shows
                    o = out.get(v)
                    if o is None or span < o[0] or (span == o[0] and (r.get('updated') or 0) > (o[1].get('updated') or 0)):
                        out[v] = (span, r)
        return {v: x[1] for v, x in out.items()}

    def all_in_chapter(self, tr, book, ch):
        """4.26: every bookmark on each verse (several may overlap)"""
        out = {}
        for r in STORE.records():
            if r.get('translation') == tr and r.get('book') == book and int(r.get('chapter', 0)) <= ch <= int(r.get('chapter_end') or r.get('chapter', 0)):
                c1, v1 = int(r['chapter']), int(r.get('verse') or 1)
                c2 = int(r.get('chapter_end') or c1); v2 = int(r.get('verse_end') or v1)
                for v in range(1 if ch > c1 else v1, (v2 if ch == c2 else 400) + 1):
                    out.setdefault(v, []).append(r)
        return out

    def pads(self):
        return sorted(STORE.pads(), key=lambda p: self.pad_name(p.get('tag', '')).casefold())

    def pad(self, tag):
        return next((p for p in STORE.pads() if p.get('tag') == tag), None)

    def pad_name(self, tag):
        """the Study Pad's own name, as on the website (the short code behind it stays hidden)"""
        p = self.pad(tag)
        return ((p or {}).get('name') or '').strip() or tag.replace('-', ' ').replace('_', ' ').capitalize()

    def pad_label(self, tag):
        p = self.pad(tag) or {}
        return (p.get('icon') or '🗂') + ' ' + self.pad_name(tag)

    PALETTE = ['#e53935', '#fb8c00', '#fdd835', '#c0ca33', '#43a047', '#00897b', '#00acc1', '#1e88e5', '#3949ab', '#8e24aa', '#d81b60', '#6d4c41']
    NAMED = {'yellow': '#fdd835', 'green': '#43a047', 'blue': '#1e88e5', 'pink': '#d81b60', 'purple': '#8e24aa'}

    def pad_color(self, tag):
        """the pad's colour, as on the website; a pad without one gets a steady colour from the same palette"""
        c = ((self.pad(tag) or {}).get('color') or '').strip().lower()
        c = self.NAMED.get(c, c)
        if re.match(r'^#[0-9a-f]{6}$', c):
            return c
        return self.PALETTE[sum(map(ord, tag)) % len(self.PALETTE)]

    def colors_of(self, r):
        """2.15: a bookmark's colours: those of its Study Pads (none when colours are switched off)"""
        from .core import SET
        if SET.get('pad_colours') is False:
            return []
        out = []
        for t in (r or {}).get('tags') or []:
            c = self.pad_color(t)
            if c and c not in out:
                out.append(c)
        return out

    def free_color(self):
        used = {(p.get('color') or '').lower() for p in STORE.pads()}
        return next((c for c in self.PALETTE if c not in used), self.PALETTE[len(used) % len(self.PALETTE)])

    def new_pad(self, name, color=None):
        """a new Study Pad with the name you give it; it returns the pad's code"""
        name = ' '.join(name.split())[:60]
        tag = re.sub(r'[^\w-]+', '-', name.lower()).strip('-')[:30] or 'pad'
        base, n = tag, 2
        while self.pad(tag) and self.pad_name(tag).casefold() != name.casefold():
            tag = '%s-%d' % (base, n); n += 1
        if not self.pad(tag):
            pad = {'tag': tag, 'name': name, 'color': color or self.free_color(), 'updated': int(time.time()), 'items': []}
            STORE.put_pads([pad])
            self.send({'op': 'save', 'pad': json.dumps(pad), 'merge': 1}, pads=True)
            self.changed()
        return tag

    def update_pad(self, tag, name=None, color=None, icon=None):
        """change a Study Pad's name, colour or small picture (emoji)"""
        p = self.pad(tag) or {'tag': tag, 'items': []}
        base = int(p.get('updated') or 0)
        p = dict(p, updated=int(time.time()))
        if name is not None and name.strip():
            p['name'] = ' '.join(name.split())[:60]
        if color:
            p['color'] = color
        if icon is not None:
            if icon.strip():
                p['icon'] = icon.strip()[:4]
            else:
                p.pop('icon', None)
        STORE.put_pads([p])
        self.send({'op': 'save', 'pad': json.dumps(dict(p, base=base)), 'merge': 1}, pads=True); self.changed()

    def rename_pad(self, tag, name):
        self.update_pad(tag, name=name)

    # 2.58: words of the Church Fathers in a Study Pad (a text of the pad, as on the website)
    def add_text(self, tag, html):
        p = self.pad(tag)
        if not p:
            return
        base = int(p.get('updated') or 0)
        item = {'t': 'text', 'id': 'l%x%04x' % (int(time.time() * 1000), int(time.time() * 1e6) & 0xffff), 'html': html, 'indent': 0}
        p = dict(p, updated=int(time.time()), items=list(p.get('items') or []) + [item])
        STORE.put_pads([p])
        self.send({'op': 'save', 'pad': json.dumps(dict(p, base=base)), 'merge': 1}, pads=True); self.changed()

    def delete_pad(self, tag):
        """the Study Pad goes; the bookmarks stay, without it"""
        for r in self.records():
            if tag in (r.get('tags') or []):
                self.set_tags(r, [t for t in r['tags'] if t != tag])
        STORE.del_pad(tag)
        self.send({'op': 'delete', 'tag': tag}, pads=True); self.changed()

    # changing (here at once; on the website now, or as soon as it can be reached)
    def save(self, tr, book, ch, v, v_end=0, color=None, note=None):
        i = rid(tr, book, ch, v)
        old = next((r for r in STORE.records() if r['id'] == i), {})
        r = dict(old, id=i, translation=tr, book=book, chapter=int(ch), verse=int(v), note=old.get('note', '') if note is None else note,
                 created=old.get('created', int(time.time())), updated=int(time.time()))
        if v_end and int(v_end) > int(v):
            r['verse_end'] = int(v_end)
        else:
            r.pop('verse_end', None)   # 4.26: a range made shorter, down to one verse
            r.pop('chapter_end', None)
        if color:
            r['color'] = color
        STORE.put_records([r])
        post = {'op': 'save', 'translation': tr, 'book': book, 'chapter': ch, 'verse': v, 'note': r['note']}
        post['verse_end'] = r.get('verse_end') or 0   # 4.26: always sent, so the website forgets an old end too
        if r.get('color'):
            post['color'] = r['color']
        self.send(post)
        if r.get('tags'):
            self.send({'op': 'update_tags', 'id': i, 'tags': ' '.join(r['tags'])})
        self.changed()
        return r

    def set_note(self, r, note):
        r = dict(r, note=note, updated=int(time.time())); STORE.put_records([r])
        self.send({'op': 'update_note', 'id': r['id'], 'note': note}); self.changed()

    def set_color(self, r, color):
        r = dict(r, updated=int(time.time()))
        if color:
            r['color'] = color
        else:
            r.pop('color', None)
        STORE.put_records([r])
        self.send({'op': 'edit', 'id': r['id'], 'color': color or ''}); self.changed()

    def set_tags(self, r, tags):
        r = dict(r, tags=sorted(set(t for t in tags if t))[:12], updated=int(time.time())); STORE.put_records([r])
        self.send({'op': 'update_tags', 'id': r['id'], 'tags': ' '.join(r['tags'])})
        for t in r['tags']:
            if not any(p['tag'] == t for p in STORE.pads()):
                STORE.put_pads([{'tag': t, 'color': '', 'updated': int(time.time()), 'items': []}])
        self.changed()

    def delete(self, r):
        STORE.del_record(r['id']); self.send({'op': 'delete', 'id': r['id']}); self.changed()

    # the website
    def account(self):
        u = self.user() or {}
        return str(u.get('id') or '')

    def send(self, post, pads=False):
        if not self.user():
            return
        # 4.26: each change carries the account it belongs to and a key of its own
        STORE.queue({'pads': pads, 'post': post, 'acct': self.account(), 'key': uuid.uuid4().hex, 'tries': 0})
        run_bg(self.flush)

    def pending(self):
        """the changes of this account that have not reached the website yet"""
        a = self.account()
        return [(n, j) for n, j in STORE.outbox() if str(j.get('acct') or a) == a]

    @staticmethod
    def retry_later(r):
        """an answer that means "not now" (signed out, a page open too long, no answer): the change waits"""
        if not isinstance(r, dict) or 'success' not in r:
            return True
        d = r.get('data') if isinstance(r.get('data'), dict) else {}
        m = str(d.get('message') or '')
        return (not d) or any(w in m for w in ('Sign in', 'long time', 'Account changed', 'unexpected', 'busy', 'again'))

    def flush(self):
        """4.26: send what waits, one at a time and in order; a change leaves the queue only when the website
        has said yes. "Not now" keeps it for later; a change the website refuses is kept aside (study_rejected),
        never thrown away."""
        if not self.lock.acquire(blocking=False):
            self.again = True
            return False
        try:
            while True:
                self.again = False
                ok = self._flush_once()
                if not ok or not self.again:
                    return ok
        finally:
            self.lock.release()

    def _flush_once(self):
        i = STORE.kv('info') or {}
        if not i.get('nonce_study') or not NET.online() or not i.get('user'):
            return False
        for n, job in self.pending():
            post = dict(job['post'], nonce=i['nonce_study'])
            if not job.get('pads'):
                post['clientUser'] = i['user']['id']
            try:
                r = NET.ajax('kjtb_studypads' if job.get('pads') else 'kjtb_study', post)
            except Exception:
                return False
            if r.get('success'):
                STORE.done(n)
                continue
            if self.retry_later(r):
                job['tries'] = int(job.get('tries') or 0) + 1
                STORE.update_job(n, job)
                return False
            # refused for good (a bookmark already gone, a name too long…): kept aside, so nothing is lost
            kept = STORE.kv('study_rejected') or []
            kept.append(dict(job, refused=(r.get('data') or {}).get('message', ''), at=int(time.time())))
            STORE.set_kv('study_rejected', kept[-200:])
            STORE.done(n)
            log_problem('A study change was refused by the website and kept aside: %s' % ((r.get('data') or {}).get('message', '')))
        return True

    def sync(self, done=None):
        """send what waits, then take the website's copy (it is the one shared by all your devices).
        4.26: the website's copy replaces this one only when everything here has reached it; otherwise this
        copy stays as it is, and the next sync tries again."""
        if self.syncing:
            return
        self.syncing = True
        def work():
            i = info(refresh=True)
            if not i.get('user'):
                return 'guest'
            self.flush()
            if self.pending():
                self._fill_from_backup()
                return 'waiting'
            with self.lock:
                if self.pending():
                    return 'waiting'
                r = NET.ajax('kjtb_study', {'op': 'list', 'nonce': i['nonce_study'], 'clientUser': i['user']['id']})
                p = NET.ajax('kjtb_studypads', {'op': 'get', 'nonce': i['nonce_study']})
                if self.pending():
                    return 'waiting'
                if r.get('success') and isinstance(r.get('data'), dict):
                    STORE.put_records(r['data'].get('records') or [], replace=True)
                    if r['data'].get('position'):
                        STORE.set_kv('server_position', r['data']['position'])
                if p.get('success') and isinstance(p.get('data'), dict):
                    STORE.put_pads(p['data'].get('pads') or [], replace=True)
            STORE.set_kv('synced', int(time.time()))
            return 'ok'
        def fin(res):
            self.syncing = False; self.changed()
            if done:
                done(res)
        run_bg(work, fin)

    def sign_in(self, login, password, done, key=None):
        """with a name (or e-mail) and password, or with a study key (KJT-XXXX-XXXX-XXXX-XXXX), as on the website"""
        def work():
            i = info(refresh=True)
            if key:
                r = NET.ajax('kjtb_app_key', {'key': key, 'nonce': i.get('nonce_pw', '')})
            else:
                r = NET.ajax('kjtb_app_pw', {'log': login, 'pwd': password, 'nonce': i.get('nonce_pw', '')})
            if not r.get('success'):
                code = (r.get('data') or {}).get('code') if isinstance(r.get('data'), dict) else ''
                return {'ok': False, 'why': 'wrong' if code == 'wrong' else ('limit' if code == 'limit' else 'error')}
            i = info(refresh=True)
            acct = str(((i.get('user') or {}).get('id')) or '')
            # what was kept here as a guest goes up to your account: the bookmarks and the whole Study Pads
            # (4.26: their names, colours, pictures and texts too)
            if not STORE.kv('study_guest_moved_' + acct):
                for pad in STORE.pads():
                    STORE.queue({'pads': True, 'post': {'op': 'save', 'pad': json.dumps(pad), 'merge': 1}, 'acct': acct, 'key': uuid.uuid4().hex, 'tries': 0})
                for x in STORE.records():
                    post = {'op': 'save', 'translation': x['translation'], 'book': x['book'], 'chapter': x['chapter'], 'verse': x['verse'], 'note': x.get('note', ''), 'verse_end': x.get('verse_end') or 0}
                    if x.get('color'):
                        post['color'] = x['color']
                    STORE.queue({'pads': False, 'post': post, 'acct': acct, 'key': uuid.uuid4().hex, 'tries': 0})
                    if x.get('tags'):
                        STORE.queue({'pads': False, 'post': {'op': 'update_tags', 'id': x['id'], 'tags': ' '.join(x['tags'])}, 'acct': acct, 'key': uuid.uuid4().hex, 'tries': 0})
                STORE.set_kv('study_guest_moved_' + acct, int(time.time()))
            return {'ok': True, 'name': r['data'].get('name')}
        def fin(res):
            if isinstance(res, dict) and res.get('ok'):
                self.sync(lambda _: done(res))
            else:
                done(res if isinstance(res, dict) else {'ok': False, 'why': 'net'})
        run_bg(work, fin)

    def sign_out(self, done):
        """4.26: nothing is lost by signing out. Changes that have not reached the website stay in the queue with
        their account, and go up the next time that account signs in; a copy of your study is kept here too
        (study_backup_<account>), from which it can be put back."""
        def work():
            with self.lock:
                i = STORE.kv('info') or {}
                acct = self.account()
                if acct:
                    STORE.set_kv('study_backup_' + acct, {'at': int(time.time()), 'records': STORE.records(), 'pads': STORE.pads()})
                try:
                    if i.get('nonce_out'):
                        NET.ajax('kjtb_app_out', {'nonce': i['nonce_out']})
                except Exception:
                    pass
                NET.signed_out()
                STORE.put_records([], replace=True); STORE.put_pads([], replace=True)
            info(refresh=True)
            return True
        run_bg(work, lambda _: (self.changed(), done()))

    def _fill_from_backup(self):
        """changes still waiting and nothing shown (just signed back in): show the copy kept at sign-out"""
        if not STORE.records() and not STORE.pads():
            b = STORE.kv('study_backup_' + self.account()) or {}
            STORE.put_records(b.get('records') or []); STORE.put_pads(b.get('pads') or [])

    def restore_backup(self):
        """put back the copy kept when this account signed out (for a change that never reached the website)"""
        b = STORE.kv('study_backup_' + self.account())
        if not b:
            return False
        have = {r['id'] for r in STORE.records()}
        STORE.put_records([r for r in b.get('records') or [] if r.get('id') not in have])
        tags = {p['tag'] for p in STORE.pads()}
        STORE.put_pads([p for p in b.get('pads') or [] if p.get('tag') not in tags])
        self.changed()
        return True


STUDY = Study()


def fathers_html(quote, who, cite='', url=''):
    """2.58: words of a Father as a text of a Study Pad: the quotation, his name, and where it comes from"""
    from html import escape as e
    q = ' '.join(str(quote or '').split())
    if len(q) > 3000:
        q = q[:2990] + ' …'
    link = ('<a href="%s">%s</a>' % (e(url), e(cite or url))) if url and url.startswith('http') else e(cite or '')
    return '<blockquote>%s</blockquote><p>☦ <b>%s</b>%s</p>' % (e(q), e(who or ''), (' · ' + link) if link else '')


def pick_pad(parent, html, done=None):
    """2.58: choose a Study Pad (or name a new one) and put the words in it"""
    from gi.repository import Gtk, Adw
    from .i18n import _
    d = Adw.AlertDialog(heading='🗂 ' + _('Add to a Study Pad'))
    box = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=6)
    lb = Gtk.ListBox(selection_mode=Gtk.SelectionMode.NONE); lb.add_css_class('boxed-list')
    pads = sorted(STUDY.pads(), key=lambda p: -(int(p.get('updated') or 0)))
    def put(tag):
        STUDY.add_text(tag, html); d.close()
        if done:
            done(STUDY.pad_name(tag))
    for p in pads:
        row = Adw.ActionRow(title=GLib.markup_escape_text(STUDY.pad_label(p['tag'])), activatable=True)
        row.connect('activated', lambda _r, t=p['tag']: put(t)); lb.append(row)
    if pads:
        sc = Gtk.ScrolledWindow(max_content_height=320, propagate_natural_height=True, hscrollbar_policy=Gtk.PolicyType.NEVER); sc.set_child(lb); box.append(sc)
    else:
        box.append(Gtk.Label(label=_('You have no Study Pad yet: give the first one a name below.'), wrap=True, xalign=0))
    nb = Gtk.Box(spacing=6); en = Gtk.Entry(placeholder_text=_('New Study Pad'), hexpand=True); en.set_max_length(60)
    ok = Gtk.Button(label='＋'); ok.add_css_class('suggested-action')
    def new(*_):
        nm = en.get_text().strip()
        if nm:
            put(STUDY.new_pad(nm))
    ok.connect('clicked', new); en.connect('activate', new); nb.append(en); nb.append(ok); box.append(nb)
    d.set_extra_child(box); d.add_response('close', _('Close')); d.present(parent)

