/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.app.AlertDialog;
import android.content.DialogInterface;
import android.view.View;
import android.widget.LinearLayout;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.File;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/** 4.48 · Download audio: this chapter, this book, a Testament or the whole Bible, each with its size before you choose.
    From the player (⬇), from More › Download audio, from Settings › Listening and from Downloads › Audio Bibles. */
final class Audio {
    /** the chapters of one recording, by the Bible's own books: code -> chapters; and the size of each book */
    static final class Rec { String tr, id, label; Map<String, List<Integer>> ch = new LinkedHashMap<>(); Map<String, Long> size = new LinkedHashMap<>(); }

    static String mb(long n) { return n >= 1000000000L ? String.format(java.util.Locale.US, "%.1f GB", n / 1e9) : n >= 1000000 ? Math.round(n / 1e6) + " MB" : Math.max(1, Math.round(n / 1e3)) + " KB"; }

    static File file(String tr, String track, String book, int ch) { return Db.get().file("audio/" + Player.atr(tr) + (track.length() > 0 ? "-" + track : "") + "/" + book + "/" + ch + ".mp3"); }

    /** the website's list ("tracks") for one Bible, in the order of this Bible's books */
    static List<Rec> recs(String tr, JSONArray tracks) {
        List<Rec> out = new ArrayList<>();
        List<String> codes = new ArrayList<>(); for (String[] b : Db.get().books(tr)) codes.add(b[0]);
        for (int i = 0; tracks != null && i < tracks.length(); i++) {
            JSONObject t = tracks.optJSONObject(i), c = t.optJSONObject("chapters"), sz = t.optJSONObject("bytes"); if (c == null) continue;
            Rec r = new Rec(); r.tr = tr; r.id = t.optString("id"); r.label = t.optString("label");
            for (String b : codes) {
                String k = c.has(b) ? b : Db.canon(b); JSONArray a = c.optJSONArray(k); if (a == null || a.length() == 0) continue;
                List<Integer> l = new ArrayList<>(); for (int j = 0; j < a.length(); j++) l.add(a.optInt(j)); java.util.Collections.sort(l);
                r.ch.put(b, l); r.size.put(b, sz == null ? 0L : sz.optLong(k));
            }
            if (!r.ch.isEmpty()) out.add(r);
        }
        return out;
    }

    static final class Part { String name; boolean one; Map<String, List<Integer>> want = new LinkedHashMap<>(); long bytes; int all, here; }
    static void add(Rec r, Part p, String book, int only) {
        List<Integer> l = r.ch.get(book); if (l == null) return;
        long each = l.isEmpty() || r.size.get(book) == null ? 0 : r.size.get(book) / l.size(); List<Integer> w = new ArrayList<>();
        for (int c : l) { if (only > 0 && c != only) continue; p.all++; if (file(r.tr, r.id, book, c).exists()) p.here++; else { w.add(c); p.bytes += each; } }
        if (!w.isEmpty()) p.want.put(book, w);
    }

    /** the choice, for a Bible: first the recording when there are several, then how much of it */
    static void pick(final Main m, final String tr, final String book, final int ch, final String track) {
        if (tr == null) return;
        if (!Net.online()) { K.toast("Downloading needs the internet"); return; }
        K.toast("Looking for the recordings…");
        K.bg(new K.Work<List<Rec>>() { public List<Rec> run() throws Exception {
            JSONObject d = Net.ajax("kjtb_audio", Net.map("tr", Player.atr(tr)), null).optJSONObject("data");
            return recs(tr, d == null ? null : d.optJSONArray("tracks"));
        } }, new K.Done<List<Rec>>() { public void done(final List<Rec> rs, Throwable e) {
            if (e != null || rs == null) { K.toast("The list comes with the internet"); return; }
            if (rs.isEmpty()) { K.toast("This Bible has no recordings yet"); return; }
            for (Rec r : rs) if (rs.size() == 1 || r.id.equals(track)) { parts(m, r, book, ch); return; }
            String[] n = new String[rs.size()]; for (int i = 0; i < n.length; i++) { long s = 0; for (long x : rs.get(i).size.values()) s += x; n[i] = T.t(rs.get(i).label) + "  ·  " + mb(s); }
            new Ask(m).setTitle(T.t("Choose the recording")).setItems(n, new DialogInterface.OnClickListener() { public void onClick(DialogInterface d, int i) { parts(m, rs.get(i), book, ch); } }).setNegativeButton(T.t("Cancel"), null).show();
        } });
    }

    static void parts(final Main m, final Rec r, String book, int ch) {
        final List<Part> ps = new ArrayList<>();
        if (book != null && ch > 0) { Part p = new Part(); p.name = K.bookName(book, r.tr) + " " + ch; p.one = true; add(r, p, book, ch); ps.add(p); }
        if (book != null) { Part p = new Part(); p.name = T.t("The whole book") + ": " + K.bookName(book, r.tr); add(r, p, book, 0); ps.add(p); }
        Part ot = new Part(), nt = new Part(), all = new Part(); ot.name = T.t("Old Testament"); nt.name = T.t("New Testament"); all.name = T.t("The whole Bible");
        for (String b : r.ch.keySet()) { add(r, K.nt(Db.canon(b)) ? nt : ot, b, 0); add(r, all, b, 0); }
        if (ot.all > 0) ps.add(ot); if (nt.all > 0) ps.add(nt); if (ot.all > 0 && nt.all > 0) ps.add(all);
        final List<Part> show = new ArrayList<>(); for (Part p : ps) if (p.all > 0) show.add(p);
        String[] n = new String[show.size()];
        for (int i = 0; i < n.length; i++) { Part p = show.get(i); n[i] = p.name + "  ·  " + (p.want.isEmpty() ? T.t("✓ On this phone") : (p.one ? "" : mb(p.bytes) + (p.here > 0 ? "  ·  ✓ " + p.here + " / " + p.all : ""))).replaceAll("  ·  $", ""); n[i] = n[i].replaceAll("\\s+·\\s*$", ""); }
        new Ask(m).setTitle(T.t("Download audio") + " · " + K.shortBible(r.tr)).setItems(n, new DialogInterface.OnClickListener() { public void onClick(DialogInterface d, int i) {
            Part p = show.get(i); if (p.want.isEmpty()) { K.toast("✓ On this phone"); return; }
            long free = Db.get().file("").getUsableSpace(); if (free > 0 && free < p.bytes + 100000000L) { K.toast("There is not enough room on this phone"); return; }
            boolean after = Dl.busy; Dl.audio(r.tr, r.id, p.want); K.toast(after ? T.t("Added to the downloads") : T.t("Downloading ") + p.name + "…");
            if (!p.one) DlPage.audio(m);
        } }).setNegativeButton(T.t("Cancel"), null).show();
    }

    /** Downloads › Audio Bibles: every Bible with recordings (the app's language first); a touch opens the choice above */
    static void list(final Main m, final LinearLayout in, final Runnable again) {
        JSONArray a = null; try { a = new JSONArray(Db.get().kv("audio_list")); } catch (Throwable t) {}
        long at = 0; try { at = Long.parseLong(Db.get().kv("audio_list_at")); } catch (Throwable t) {}
        if ((a == null || System.currentTimeMillis() - at > 86400000L) && Net.online() && !asking) {
            asking = true;
            K.bg(new K.Work<Boolean>() { public Boolean run() throws Exception {
                JSONArray d = Net.ajax("kjtb_audio_list", null, null).optJSONArray("data"); if (d == null || d.length() == 0) return false;
                JSONArray o = new JSONArray();   // only what the list shows
                for (int i = 0; i < d.length(); i++) { JSONObject x = d.optJSONObject(i); JSONArray ts = x.optJSONArray("tracks"), t2 = new JSONArray(); for (int k = 0; ts != null && k < ts.length(); k++) t2.put(new JSONObject().put("label", ts.optJSONObject(k).optString("label")).put("bytes", ts.optJSONObject(k).optLong("bytes")).put("seconds", ts.optJSONObject(k).optLong("seconds"))); o.put(new JSONObject().put("tr", x.optString("tr")).put("lang", x.optString("lang")).put("name", x.optString("name")).put("tracks", t2)); }
                Db.get().setKv("audio_list", o.toString()); Db.get().setKv("audio_list_at", "" + System.currentTimeMillis()); return true;
            } }, new K.Done<Boolean>() { public void done(Boolean r, Throwable e) { asking = false; if (Boolean.TRUE.equals(r)) again.run(); } });
        }
        if (a == null) { in.addView(pad(K.para(m, Net.online() ? "Loading…" : "The list comes with the internet", 14, K.dim()))); return; }
        List<JSONObject> l = new ArrayList<>(); String mine = K.defaultBible(K.lang()), cur = K.get("tr", "");
        for (int i = 0; i < a.length(); i++) l.add(a.optJSONObject(i));
        final String m1 = Player.atr(cur), m2 = mine;
        java.util.Collections.sort(l, new java.util.Comparator<JSONObject>() { int k(JSONObject x) { String t = x.optString("tr"); return t.equals(m1) ? 0 : t.equals(m2) ? 1 : t.equals("eng-kjv") ? 2 : 3; } public int compare(JSONObject x, JSONObject y) { return k(x) - k(y); } });
        for (final JSONObject x : l) {
            StringBuilder s = new StringBuilder(T.t(x.optString("lang"))); JSONArray ts = x.optJSONArray("tracks");
            for (int k = 0; ts != null && k < ts.length(); k++) s.append(" · ").append(T.t(ts.optJSONObject(k).optString("label"))).append(" (").append(mb(ts.optJSONObject(k).optLong("bytes"))).append(")");
            final String tr = x.optString("tr"); long here = 0; File[] f = Db.get().file("audio").listFiles(); if (f != null) for (File q : f) if (q.getName().equals(tr) || q.getName().startsWith(tr + "-")) here += DlPage.size(q);
            if (here > 0) s.append("\n✓ ").append(T.t("On this phone")).append(": ").append(mb(here));
            String nm = x.optString("name"); int dot = nm.lastIndexOf(" · "); if (dot > 0) nm = nm.substring(0, dot);
            in.addView(K.row(m, "⬇  " + nm, s, new View.OnClickListener() { public void onClick(View v) {
                if (Db.get().books(tr).isEmpty()) { K.toast("Keep this Bible first, then its audio"); return; }
                BiblePage bp = m.bible(); boolean same = bp != null && Player.atr(bp.tr).equals(tr);
                pick(m, same ? bp.tr : tr, same ? bp.book : null, same ? bp.ch : 0, null);
            } }));
            in.addView(K.divider(m));
        }
    }
    static boolean asking;
    static View pad(View v) { v.setPaddingRelative(K.dp(18), K.dp(10), K.dp(18), K.dp(10)); return v; }
}
