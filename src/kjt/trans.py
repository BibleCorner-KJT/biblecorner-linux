# Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE.
"""4.84 · honest about our translations: not yet reviewed by native speakers who know the Orthodox words. Said once for each
language, and always in Settings (Language, About), with a way to send a correction: no name, email or account."""
from gi.repository import Gtk, Adw, GLib
from .core import NET, SET, lang, run_bg
from .i18n import _

EN = 'This translation has not yet been reviewed by a native speaker who knows Orthodox terms. It may contain mistakes. Please help us improve it.'
REVIEWED = ()   # the languages that a native speaker who knows the Orthodox words has reviewed: nothing is shown in them


def on():
    return lang() != 'en' and lang() not in REVIEWED


def first(win):
    def go():
        k = 'trnote_' + lang()
        if on() and not SET.get(k) and win.get_visible():
            SET.set(k, 1); about(win)
        return False
    GLib.timeout_add(1500, go)


def about(win):
    d = Adw.AlertDialog(heading=_('About this translation'), body=_(EN) + '\n\n\u2066' + EN + '\u2069\n\n' + _('This is about our own texts, not the published Bible translations.'))
    d.add_response('tell', _('Tell us')); d.add_response('ok', _('OK')); d.set_response_appearance('ok', Adw.ResponseAppearance.SUGGESTED); d.set_default_response('ok'); d.set_close_response('ok')
    d.connect('response', lambda _d, r: tell(win) if r == 'tell' else None); d.present(win)
    return d


def tell(win):
    d = Adw.AlertDialog(heading=_('What is wrong, and how should it be?'))
    tv = Gtk.TextView(wrap_mode=Gtk.WrapMode.WORD_CHAR, height_request=120, top_margin=6, left_margin=6, right_margin=6); tv.add_css_class('card'); d.set_extra_child(tv)
    d.add_response('cancel', _('Cancel')); d.add_response('send', _('Send')); d.set_response_appearance('send', Adw.ResponseAppearance.SUGGESTED)

    def resp(_d, r):
        if r != 'send':
            return
        b = tv.get_buffer(); msg = b.get_text(b.get_start_iter(), b.get_end_iter(), False).strip()[:1900]
        if not msg:
            win.toast(_('Please write a few words first.')); return
        from .main import VERSION
        info = 'Translation · language: %s · computer app %s' % (lang(), VERSION)
        run_bg(lambda: NET.ajax('kjtb_app_report', {'msg': msg, 'info': info}),
               lambda r: win.toast(('✓ ' + _('Thank you! Your report was sent.')) if isinstance(r, dict) and r.get('success') else _('Could not send. Please try again later.')))
    d.connect('response', resp); d.present(win)
    return d
