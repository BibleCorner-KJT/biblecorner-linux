package today.knowingjesus.biblecorner;

import org.json.JSONArray;
import org.json.JSONObject;

import java.security.MessageDigest;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.TreeSet;

/** Your study: bookmarks (with colours and notes) and Study Pads, kept here and in step with My KJT. */
final class Study {
    interface Listener { void changed(); }
    static final List<Listener> listeners = new ArrayList<>();
    static volatile boolean syncing;

    static void changed() { padsChanged(); K.ui.post(new Runnable() { public void run() { for (Listener l : new ArrayList<>(listeners)) l.changed(); } }); }

    static JSONObject user() { return K.info().optJSONObject("user"); }

    static String rid(String tr, String book, int ch, int v) {
        try {
            byte[] h = MessageDigest.getInstance("SHA-256").digest((tr + "|" + book + "|" + ch + "|" + v).getBytes("UTF-8"));
            StringBuilder b = new StringBuilder(); for (byte x : h) b.append(String.format("%02x", x)); return b.toString();
        } catch (Throwable t) { return tr + book + ch + v; }
    }

    static long now() { return System.currentTimeMillis() / 1000; }

    /** verse -> its record, for one chapter. 4.26: where bookmarks overlap, the one made for that verse (the shortest) shows */
    static Map<Integer, JSONObject> inChapter(String tr, String book, int ch) {
        Map<Integer, JSONObject> out = new HashMap<>(); Map<Integer, Integer> span = new HashMap<>();
        for (JSONObject r : Db.get().records()) {
            if (!tr.equals(r.optString("translation")) || !book.equals(r.optString("book"))) continue;
            int c1 = r.optInt("chapter"), v1 = Math.max(1, r.optInt("verse", 1));
            int c2 = r.optInt("chapter_end", 0) > 0 ? r.optInt("chapter_end") : c1;
            int v2 = r.optInt("verse_end", 0) > 0 ? r.optInt("verse_end") : v1;
            if (ch < c1 || ch > c2) continue;
            int sp = (c2 - c1) * 400 + (v2 - v1);
            for (int v = (ch > c1 ? 1 : v1); v <= (ch == c2 ? v2 : 400); v++) {
                JSONObject o = out.get(v); Integer os = span.get(v);
                if (o == null || sp < os || (sp == os && r.optLong("updated") > o.optLong("updated"))) { out.put(v, r); span.put(v, sp); }
            }
        }
        return out;
    }

    static JSONObject save(String tr, String book, int ch, int v, int vEnd, String color) {
        try {
            String id = rid(tr, book, ch, v);
            JSONObject old = null;
            for (JSONObject r : Db.get().records()) if (id.equals(r.optString("id"))) old = r;
            JSONObject r = old != null ? new JSONObject(old.toString()) : new JSONObject();
            r.put("id", id).put("translation", tr).put("book", book).put("chapter", ch).put("verse", v)
             .put("note", old != null ? old.optString("note") : "").put("created", old != null ? old.optLong("created", now()) : now()).put("updated", now());
            if (vEnd > v) r.put("verse_end", vEnd); else { r.remove("verse_end"); r.remove("chapter_end"); }   // 4.26: a range made shorter
            if (color != null) r.put("color", color);
            Db.get().putRecords(new JSONArray().put(r), false);
            JSONObject post = new JSONObject().put("op", "save").put("translation", tr).put("book", book).put("chapter", ch).put("verse", v).put("note", r.optString("note"));
            post.put("verse_end", r.optInt("verse_end", 0));   // 4.26: always sent, so the website forgets an old end too
            if (r.has("color")) post.put("color", r.getString("color"));
            send(post, false);
            changed();
            return r;
        } catch (Throwable t) { return new JSONObject(); }
    }

    static void setNote(JSONObject r, String note) {
        try {
            r = new JSONObject(r.toString()).put("note", note).put("updated", now());
            Db.get().putRecords(new JSONArray().put(r), false);
            send(new JSONObject().put("op", "update_note").put("id", r.getString("id")).put("note", note), false);
            changed();
        } catch (Throwable t) {}
    }

    static void setTags(JSONObject r, List<String> tags) {
        try {
            TreeSet<String> s = new TreeSet<>(); for (String t : tags) if (t != null && t.length() > 0) s.add(t);
            JSONArray a = new JSONArray(); for (String t : s) a.put(t);
            r = new JSONObject(r.toString()).put("tags", a).put("updated", now());
            Db.get().putRecords(new JSONArray().put(r), false);
            StringBuilder j = new StringBuilder(); for (String t : s) { if (j.length() > 0) j.append(' '); j.append(t); }
            send(new JSONObject().put("op", "update_tags").put("id", r.getString("id")).put("tags", j.toString()), false);
            List<String> have = new ArrayList<>(); for (JSONObject p : Db.get().pads()) have.add(p.optString("tag"));
            JSONArray add = new JSONArray();
            for (String t : s) if (!have.contains(t)) add.put(new JSONObject().put("tag", t).put("name", padName(t)).put("color", freeColor()).put("updated", now()).put("items", new JSONArray()));
            if (add.length() > 0) Db.get().putPads(add, false); padsChanged();
            for (int i = 0; i < add.length(); i++) send(new JSONObject().put("op", "save").put("pad", add.getJSONObject(i).toString()).put("merge", 1), true);
            changed();
        } catch (Throwable t) {}
    }

    static void delete(JSONObject r) {
        try { Db.get().delRecord(r.getString("id")); send(new JSONObject().put("op", "delete").put("id", r.getString("id")), false); changed(); } catch (Throwable t) {}
    }

    static List<String> tags(JSONObject r) {
        List<String> out = new ArrayList<>(); JSONArray a = r.optJSONArray("tags");
        if (a != null) for (int i = 0; i < a.length(); i++) out.add(a.optString(i));
        return out;
    }

    // the website: now, or as soon as it can be reached
    static String account() { JSONObject u = user(); return u != null ? "" + u.optInt("id") : ""; }

    static JSONObject job(JSONObject post, boolean pads, String acct) throws Exception {
        // 4.26: each change carries the account it belongs to and a key of its own
        return new JSONObject().put("pads", pads).put("post", post).put("acct", acct).put("key", java.util.UUID.randomUUID().toString()).put("tries", 0);
    }

    static void send(JSONObject post, boolean pads) {
        if (user() == null) return;
        try { Db.get().queue(job(post, pads, account())); } catch (Throwable t) {}
        K.bg.execute(new Runnable() { public void run() { flush(); } });
    }

    /** the changes of this account that have not reached the website yet */
    static List<Object[]> pending() {
        String a = account(); List<Object[]> out = new ArrayList<>();
        for (Object[] j : Db.get().outbox()) { String ja = ((JSONObject) j[1]).optString("acct", a); if (ja.isEmpty() || ja.equals(a)) out.add(j); }
        return out;
    }

    /** an answer that means "not now" (signed out, a page open too long, no answer): the change waits */
    static boolean retryLater(JSONObject r) {
        if (r == null || !r.has("success")) return true;
        JSONObject d = r.optJSONObject("data"); if (d == null) return true;
        String m = d.optString("message");
        return m.contains("Sign in") || m.contains("long time") || m.contains("Account changed") || m.contains("unexpected") || m.contains("busy") || m.contains("again");
    }

    static final Object LOCK = new Object();

    /** 4.26: send what waits, one at a time and in order; a change leaves the queue only when the website has said
     *  yes. "Not now" keeps it for later; a change the website refuses is kept aside (study_rejected), never lost. */
    static boolean flush() {
        synchronized (LOCK) {
            JSONObject i = K.info();
            if (i.optString("nonce_study").isEmpty() || !Net.online() || i.optJSONObject("user") == null) return false;
            for (Object[] job : pending()) {
                JSONObject j = (JSONObject) job[1];
                JSONObject r;
                boolean pads = j.optBoolean("pads");
                try {
                    JSONObject p = j.getJSONObject("post");
                    Map<String, String> post = new HashMap<>();
                    java.util.Iterator<String> it = p.keys();
                    while (it.hasNext()) { String k = it.next(); post.put(k, p.get(k).toString()); }
                    post.put("nonce", i.getString("nonce_study"));
                    if (!pads) post.put("clientUser", "" + i.getJSONObject("user").optInt("id"));
                    r = Net.ajax(pads ? "kjtb_studypads" : "kjtb_study", null, post);
                } catch (Throwable t) { return false; }
                try {
                    if (r.optBoolean("success")) { Db.get().done((Long) job[0]); continue; }
                    if (retryLater(r)) { j.put("tries", j.optInt("tries") + 1); Db.get().updateJob((Long) job[0], j); return false; }
                    JSONArray kept; try { kept = new JSONArray(Db.get().kv("study_rejected")); } catch (Throwable t) { kept = new JSONArray(); }
                    JSONObject d = r.optJSONObject("data");
                    kept.put(new JSONObject(j.toString()).put("refused", d != null ? d.optString("message") : "").put("at", now()));
                    while (kept.length() > 200) kept.remove(0);
                    Db.get().setKv("study_rejected", kept.toString());
                    Db.get().done((Long) job[0]);
                } catch (Throwable t) { return false; }
            }
            return true;
        }
    }

    interface Done { void done(String result); }

    /** send what waits, then take the website's copy (shared by all your devices).
     *  4.26: the website's copy replaces this one only when everything here has reached it. */
    static void sync(final Done done) {
        if (syncing) return;
        syncing = true;
        K.bg(new K.Work<String>() { public String run() throws Exception {
            JSONObject i = Net.info(true);
            if (i.optJSONObject("user") == null) return "guest";
            flush();
            if (!pending().isEmpty()) { fillFromBackup(); return "waiting"; }
            synchronized (LOCK) {
                JSONObject r = Net.ajax("kjtb_study", null, Net.map("op", "list", "nonce", i.getString("nonce_study"), "clientUser", "" + i.getJSONObject("user").optInt("id")));
                JSONObject p = Net.ajax("kjtb_studypads", null, Net.map("op", "get", "nonce", i.getString("nonce_study")));
                if (!pending().isEmpty()) return "waiting";
                if (r.optBoolean("success") && r.optJSONObject("data") != null) Db.get().putRecords(r.getJSONObject("data").optJSONArray("records") != null ? r.getJSONObject("data").getJSONArray("records") : new JSONArray(), true);
                if (p.optBoolean("success") && p.optJSONObject("data") != null) Db.get().putPads(p.getJSONObject("data").optJSONArray("pads") != null ? p.getJSONObject("data").getJSONArray("pads") : new JSONArray(), true);
            }
            Db.get().setKv("synced", "" + now());
            return "ok";
        } }, new K.Done<String>() { public void done(String r, Throwable e) {
            syncing = false; changed();
            if (done != null) done.done(e != null ? "net" : r);
        } });
    }

    static void signIn(final String login, final String password, final Done done) { signIn(login, password, null, done); }
    /** 4.20: or with a study key (KJT-XXXX-XXXX-XXXX-XXXX), as on the website and in the Linux app */
    static void signIn(final String login, final String password, final String key, final Done done) {
        K.bg(new K.Work<String>() { public String run() throws Exception {
            JSONObject i = Net.info(true);
            JSONObject r = key != null && key.length() > 0
                ? Net.ajax("kjtb_app_key", null, Net.map("key", key, "nonce", i.optString("nonce_pw")))
                : Net.ajax("kjtb_app_pw", null, Net.map("log", login, "pwd", password, "nonce", i.optString("nonce_pw")));
            if (!r.optBoolean("success")) {
                JSONObject d = r.optJSONObject("data"); String code = d != null ? d.optString("code") : "";
                return "wrong".equals(code) ? "wrong" : "limit".equals(code) ? "limit" : "error";
            }
            // what was kept here as a guest goes up to the account: the bookmarks and (4.26) the whole Study Pads
            List<JSONObject> mine = Db.get().records();
            List<JSONObject> pads = Db.get().pads();
            JSONObject ni = Net.info(true);
            String acct = ni.optJSONObject("user") != null ? "" + ni.getJSONObject("user").optInt("id") : "";
            if (Db.get().kv("study_guest_moved_" + acct) == null) {
                for (JSONObject pad : pads) Db.get().queue(job(new JSONObject().put("op", "save").put("pad", pad.toString()).put("merge", 1), true, acct));
                for (JSONObject x : mine) {
                    JSONObject post = new JSONObject().put("op", "save").put("translation", x.optString("translation")).put("book", x.optString("book"))
                            .put("chapter", x.optInt("chapter")).put("verse", x.optInt("verse")).put("note", x.optString("note")).put("verse_end", x.optInt("verse_end", 0));
                    if (x.has("color")) post.put("color", x.optString("color"));
                    Db.get().queue(job(post, false, acct));
                    if (x.optJSONArray("tags") != null && x.getJSONArray("tags").length() > 0) {
                        StringBuilder j = new StringBuilder(); JSONArray a = x.getJSONArray("tags");
                        for (int k = 0; k < a.length(); k++) { if (j.length() > 0) j.append(' '); j.append(a.getString(k)); }
                        Db.get().queue(job(new JSONObject().put("op", "update_tags").put("id", x.getString("id")).put("tags", j.toString()), false, acct));
                    }
                }
                Db.get().setKv("study_guest_moved_" + acct, "" + now());
            }
            return "ok";
        } }, new K.Done<String>() { public void done(String r, Throwable e) {
            if (e != null) { done.done("net"); return; }
            if ("ok".equals(r)) sync(new Done() { public void done(String x) { done.done("ok"); } });
            else done.done(r);
        } });
    }

    /** 4.26: nothing is lost by signing out. Changes not yet on the website stay in the queue with their account and
     *  go up when that account signs in again; a copy of the study is kept here (study_backup_<account>). */
    static void signOut(final Runnable done) {
        K.bg(new K.Work<Boolean>() { public Boolean run() throws Exception {
            synchronized (LOCK) {
                JSONObject i = K.info();
                String acct = account();
                if (!acct.isEmpty()) backup(acct);
                try { if (!i.optString("nonce_out").isEmpty()) Net.ajax("kjtb_app_out", null, Net.map("nonce", i.getString("nonce_out"))); } catch (Throwable t) {}
                Net.signedOut();
                Db.get().putRecords(new JSONArray(), true); Db.get().putPads(new JSONArray(), true);
            }
            Net.info(true);
            return true;
        } }, new K.Done<Boolean>() { public void done(Boolean r, Throwable e) { changed(); done.run(); } });
    }

    static void backup(String acct) {
        try {
            JSONArray rs = new JSONArray(); for (JSONObject x : Db.get().records()) rs.put(x);
            JSONArray ps = new JSONArray(); for (JSONObject x : Db.get().pads()) ps.put(x);
            Db.get().setKv("study_backup_" + acct, new JSONObject().put("at", now()).put("records", rs).put("pads", ps).toString());
        } catch (Throwable t) {}
    }

    static JSONObject backupOf(String acct) { try { String s = Db.get().kv("study_backup_" + acct); return s != null ? new JSONObject(s) : null; } catch (Throwable t) { return null; } }

    /** changes still waiting and nothing shown (just signed back in): show the copy kept at sign-out */
    static void fillFromBackup() {
        try {
            if (!Db.get().records().isEmpty() || !Db.get().pads().isEmpty()) return;
            JSONObject b = backupOf(account()); if (b == null) return;
            if (b.optJSONArray("records") != null) Db.get().putRecords(b.getJSONArray("records"), false);
            if (b.optJSONArray("pads") != null) Db.get().putPads(b.getJSONArray("pads"), false);
        } catch (Throwable t) {}
    }

    /** put back the copy kept when this account signed out (what never reached the website) */
    static boolean restoreBackup() {
        try {
            JSONObject b = backupOf(account()); if (b == null) return false;
            java.util.Set<String> have = new java.util.HashSet<>(); for (JSONObject x : Db.get().records()) have.add(x.optString("id"));
            JSONArray add = new JSONArray(); JSONArray rs = b.optJSONArray("records");
            if (rs != null) for (int k = 0; k < rs.length(); k++) if (!have.contains(rs.getJSONObject(k).optString("id"))) add.put(rs.getJSONObject(k));
            Db.get().putRecords(add, false);
            java.util.Set<String> tags = new java.util.HashSet<>(); for (JSONObject x : Db.get().pads()) tags.add(x.optString("tag"));
            JSONArray padd = new JSONArray(); JSONArray ps = b.optJSONArray("pads");
            if (ps != null) for (int k = 0; k < ps.length(); k++) if (!tags.contains(ps.getJSONObject(k).optString("tag"))) padd.put(ps.getJSONObject(k));
            Db.get().putPads(padd, false);
            changed(); return true;
        } catch (Throwable t) { return false; }
    }


    static String freeColor() {
        java.util.Set<String> used = new java.util.HashSet<>(); for (JSONObject p : Db.get().pads()) used.add(p.optString("color").toLowerCase(java.util.Locale.ROOT));
        for (int c : PALETTE) { String h = String.format("#%06x", c & 0xffffff); if (!used.contains(h)) return h; }
        return String.format("#%06x", PALETTE[used.size() % PALETTE.length] & 0xffffff);
    }

    /** a new Study Pad with the name you give it (kept on the website too); returns its short code */
    static String newPad(String name) {
        name = name.trim().replaceAll("\\s+", " "); if (name.length() > 60) name = name.substring(0, 60);
        String base = name.toLowerCase(java.util.Locale.ROOT).replaceAll("[^\\p{L}\\p{N}_-]+", "-").replaceAll("^-+|-+$", "");
        if (base.length() > 30) base = base.substring(0, 30);
        if (base.isEmpty()) base = "pad";
        String tag = base; int n = 2;
        while (pad(tag) != null && !padName(tag).equalsIgnoreCase(name)) tag = base + "-" + (n++);
        if (pad(tag) == null) try {
            JSONObject p = new JSONObject().put("tag", tag).put("name", name).put("color", freeColor()).put("updated", now()).put("items", new JSONArray());
            Db.get().putPads(new JSONArray().put(p), false); padsChanged();
            send(new JSONObject().put("op", "save").put("pad", p.toString()).put("merge", 1), true);
        } catch (Throwable t) {}
        return tag;
    }
    // ---------- 4.17: words of the Church Fathers in a Study Pad (a text of the pad, as on the website) ----------
    static String fathersHtml(String quote, String who, String cite, String url) {
        String q = quote.replaceAll("\\s+", " ").trim(); if (q.length() > 3000) q = q.substring(0, 2990) + " …";
        String link = url != null && url.startsWith("http") ? "<a href=\"" + K.esc(url) + "\">" + K.esc(cite == null || cite.isEmpty() ? url : cite) + "</a>" : K.esc(cite == null ? "" : cite);
        return "<blockquote>" + K.esc(q) + "</blockquote><p>☦ <b>" + K.esc(who == null ? "" : who) + "</b>" + (link.length() > 0 ? " · " + link : "") + "</p>";
    }
    static void addText(String tag, String html) {
        try {
            JSONObject p = pad(tag); if (p == null) return;
            p = new JSONObject(p.toString()); long base = p.optLong("updated");
            JSONArray items = p.optJSONArray("items"); if (items == null) { items = new JSONArray(); p.put("items", items); }
            items.put(new JSONObject().put("t", "text").put("id", "a" + Long.toString(System.currentTimeMillis(), 36) + Integer.toString((int) (Math.random() * 46656), 36)).put("html", html).put("indent", 0));
            p.put("updated", now());
            Db.get().putPads(new JSONArray().put(p), false); padsChanged();
            send(new JSONObject().put("op", "save").put("pad", new JSONObject(p.toString()).put("base", base).toString()).put("merge", 1), true);
            changed();
        } catch (Throwable t) {}
    }
    /** choose a Study Pad (or name a new one) and put the words in it */
    static void pick(final android.app.Activity a, final String html) {
        final List<JSONObject> ps = Db.get().pads();
        final List<String> names = new ArrayList<>(); for (JSONObject p : ps) names.add(padLabel(p.optString("tag")));
        names.add("＋ " + T.t("New Study Pad"));
        new android.app.AlertDialog.Builder(a).setTitle("🗂 " + T.t("Add to a Study Pad"))
            .setItems(names.toArray(new String[0]), new android.content.DialogInterface.OnClickListener() { public void onClick(android.content.DialogInterface d, int i) {
                if (i < ps.size()) { String tag = ps.get(i).optString("tag"); addText(tag, html); K.toast("✓ " + T.t("Added to") + " " + padName(tag)); return; }
                final android.widget.EditText in = new android.widget.EditText(a); in.setHint(T.t("New Study Pad")); in.setSingleLine(true);
                new android.app.AlertDialog.Builder(a).setTitle(T.t("New Study Pad")).setView(in)
                    .setPositiveButton(T.t("OK"), new android.content.DialogInterface.OnClickListener() { public void onClick(android.content.DialogInterface d2, int w) {
                        String nm = in.getText().toString().trim(); if (nm.isEmpty()) return;
                        String tag = newPad(nm); addText(tag, html); K.toast("✓ " + T.t("Added to") + " " + padName(tag));
                    } }).setNegativeButton(T.t("Cancel"), null).show();
            } }).setNegativeButton(T.t("Close"), null).show();
    }
    /** what the Church Fathers say on a verse (the commentary kept on the phone), each one can go into a pad */
    static void fathersOn(final android.app.Activity a, String book, final int ch, final int v, int vEnd) {
        final int ve = Math.max(v, vEnd);
        Object o = Db.get().readJson("fathers/" + Db.canon(book) + ".json.gz");
        final List<String[]> rows = new ArrayList<>();
        try {
            JSONObject d = (JSONObject) o; JSONArray e = d.getJSONObject("e").optJSONArray(String.valueOf(ch)); JSONArray au = d.optJSONArray("a"), src = d.optJSONArray("s");
            JSONObject names = K.info().optJSONObject("fathers");
            if (e != null) for (int i = 0; i < e.length(); i++) {
                JSONArray r = e.getJSONArray(i); int a1 = r.optInt(0), b1 = Math.max(a1, r.optInt(1));
                if (v > 0 && a1 > 0 && !(a1 <= ve && b1 >= v)) continue;
                String id = au.optString(r.optInt(2)); JSONArray nma = names != null ? names.optJSONArray(id) : null; String nm = nma != null && nma.optString(0).length() > 0 ? nma.optString(0) : id;
                String s0 = src.optString(r.optInt(3)); if (s0.contains("Catena Aurea")) s0 = T.t("from the Catena Aurea");
                rows.add(new String[]{nm, s0, r.optString(4).replaceAll("^\\(in loco\\.?\\)\\s*", "").replaceAll("<[^>]+>", " ").replaceAll("\\s+", " ").trim()});
            }
        } catch (Throwable t) {}
        if (rows.isEmpty()) { K.toast(o == null ? T.t("Not on this phone yet. Open the menu, then Downloads.") : T.t("The Fathers in our library do not comment on this verse.")); return; }
        String[] items = new String[rows.size()];
        for (int i = 0; i < rows.size(); i++) { String q = rows.get(i)[2]; items[i] = "☦ " + rows.get(i)[0] + "\n" + (q.length() > 220 ? q.substring(0, 210) + "…" : q); }
        new android.app.AlertDialog.Builder(a).setTitle(T.t("The Church Fathers on this verse"))
            .setItems(K.cx(items), new android.content.DialogInterface.OnClickListener() { public void onClick(android.content.DialogInterface dd, int i) {
                final String[] r = rows.get(i);
                new android.app.AlertDialog.Builder(a).setTitle(K.cx("☦ " + r[0])).setMessage(r[2] + (r[1].isEmpty() ? "" : "\n\n— " + r[1]))
                    .setPositiveButton("＋ " + T.t("Study Pad"), new android.content.DialogInterface.OnClickListener() { public void onClick(android.content.DialogInterface d3, int w) { pick(a, fathersHtml(r[2], r[0], r[1], null)); } })
                    .setNegativeButton(T.t("Close"), null).show();
            } }).setNegativeButton(T.t("Close"), null).show();
    }
    // ---------- 4.1: Study Pads as on the website: their own name, icon and colour (not the short code) ----------
    private static Map<String, JSONObject> padMemo; private static long padAt;
    static synchronized JSONObject pad(String tag) {
        long now = System.currentTimeMillis();
        if (padMemo == null || now - padAt > 1500) { padMemo = new HashMap<>(); for (JSONObject p : Db.get().pads()) padMemo.put(p.optString("tag"), p); padAt = now; }
        return padMemo.get(tag);
    }
    static synchronized void padsChanged() { padMemo = null; }

    static String padName(String tag) {
        JSONObject p = pad(tag); String n = p == null ? "" : p.optString("name").trim();
        if (n.length() > 0) return n;
        String t = tag.replace('-', ' ').replace('_', ' ');
        return t.isEmpty() ? t : Character.toUpperCase(t.charAt(0)) + t.substring(1);
    }

    static String padLabel(String tag) {
        JSONObject p = pad(tag); String ic = p == null ? "" : p.optString("icon").trim();
        return (ic.length() > 0 ? ic : "🗂") + " " + padName(tag);
    }

    static final int[] PALETTE = {0xffe53935, 0xfffb8c00, 0xfffdd835, 0xffc0ca33, 0xff43a047, 0xff00897b, 0xff00acc1, 0xff1e88e5, 0xff3949ab, 0xff8e24aa, 0xffd81b60, 0xff6d4c41};

    static int padColor(String tag) {
        JSONObject p = pad(tag); String c = p == null ? "" : p.optString("color").trim().toLowerCase(java.util.Locale.ROOT);
        switch (c) { case "yellow": c = "#fdd835"; break; case "green": c = "#43a047"; break; case "blue": c = "#1e88e5"; break; case "pink": c = "#d81b60"; break; case "purple": c = "#8e24aa"; break; }
        if (c.matches("#[0-9a-f]{6}")) return 0xff000000 | Integer.parseInt(c.substring(1), 16);
        int sum = 0; for (int i = 0; i < tag.length(); i++) sum += tag.charAt(i);
        return PALETTE[sum % PALETTE.length];
    }

    /** a bookmark's colours: those of its Study Pads (none when pad colours are switched off) */
    static List<Integer> colorsOf(JSONObject r) {
        List<Integer> out = new ArrayList<>();
        if (!K.get("pad_colours", "1").equals("1")) return out;
        for (String t : tags(r)) { int c = padColor(t); if (!out.contains(c)) out.add(c); }
        return out;
    }

    /** "● name" for each pad, each dot in its pad's colour */
    static android.text.SpannableStringBuilder padChips(List<String> tags) {
        android.text.SpannableStringBuilder b = new android.text.SpannableStringBuilder();
        for (String t : tags) {
            if (b.length() > 0) b.append("   ");
            int a = b.length(); b.append("● ");
            b.setSpan(new android.text.style.ForegroundColorSpan(padColor(t)), a, a + 1, 0);
            b.append(padName(t));
        }
        return b;
    }
}
