/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.app.AlertDialog;
import android.content.DialogInterface;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.TextView;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.File;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;

/** Downloads and language: what the app keeps on the phone. */
final class DlPage implements Main.Page {
    final Main m;
    final LinearLayout root, box, progress;
    final ProgressBar bar;
    final TextView what;

    DlPage(Main m) {
        this.m = m;
        box = new LinearLayout(m); box.setOrientation(LinearLayout.VERTICAL); box.setPaddingRelative(0, K.dp(4), 0, K.dp(30));
        root = m.scrollPage(m.bar(m.barTitle(T.t("Downloads and language"))), box);
        progress = new LinearLayout(m); progress.setOrientation(LinearLayout.VERTICAL); progress.setPaddingRelative(K.dp(16), K.dp(8), K.dp(16), K.dp(8));
        progress.setBackgroundColor(K.dark() ? 0xff2a2030 : 0xfff6efe0);
        bar = new ProgressBar(m, null, android.R.attr.progressBarStyleHorizontal); bar.setMax(1000);
        what = K.text(m, "", 13, K.fg(), false);
        android.widget.Button stop = K.button(m, T.t("Stop"), false);
        stop.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { Dl.cancel(); } });
        progress.addView(what); progress.addView(bar); progress.addView(stop, new LinearLayout.LayoutParams(-2, -2));
        root.addView(progress, 1);
        Dl.listeners.add(new Dl.Listener() { public void changed() { tick(); } });
    }

    public View view() { return root; }
    public boolean back() { return false; }

    boolean wasBusy;
    void tick() {
        progress.setVisibility(Dl.busy ? View.VISIBLE : View.GONE);
        if (Dl.busy) { wasBusy = true; bar.setProgress((int) (1000L * Dl.done.get() / Math.max(1, Dl.total.get()))); what.setText(Dl.now()); }
        else if (wasBusy && root.isAttachedToWindow()) {   // 4.3: only when a download has just ended (it called itself for ever before)
            wasBusy = false;
            show();
            if (!Dl.stop) K.toast(Dl.errors.get() == 0 ? T.t("Everything is kept on the phone") : T.t("Downloaded, with ") + Dl.errors.get() + T.t(" problems: try again later"));
        }
    }

    TextView heading(String s) { TextView t = K.text(m, s, 14, K.brand(), true); t.setPaddingRelative(K.dp(16), K.dp(16), K.dp(16), K.dp(6)); box.addView(t); return t; }

    static long size(File f) { if (f.isFile()) return f.length(); long t = 0; File[] k = f.listFiles(); if (k != null) for (File x : k) t += size(x); return t; }

    static String mb(long n) { return n > 1000000 ? (n / 1000000) + " MB" : (n / 1000) + " KB"; }

    // ---------- 4.5: categories that open and close (remembered), a search for Bibles, each Bible clearly apart ----------
    interface Fill { void fill(LinearLayout into); }

    boolean isOpen(String key, boolean def) { return K.get("dl_open_" + key, def ? "1" : "0").equals("1"); }

    void section(final String key, String icon, String title, String sub, boolean def, Fill f) {
        final boolean open = isOpen(key, def);
        LinearLayout h = new LinearLayout(m); h.setGravity(android.view.Gravity.CENTER_VERTICAL); h.setPaddingRelative(K.dp(14), K.dp(14), K.dp(14), K.dp(12));
        h.setBackgroundColor(K.dark() ? 0xff241c28 : 0xfff4eef6);
        h.addView(K.text(m, icon, 22, K.fg(), false));
        LinearLayout col = new LinearLayout(m); col.setOrientation(LinearLayout.VERTICAL); col.setPaddingRelative(K.dp(12), 0, 0, 0);
        col.addView(K.text(m, title, 16.5f, K.brand(), true));
        if (sub != null && sub.length() > 0) col.addView(K.text(m, sub, 12.5f, K.dim(), false));
        h.addView(col, new LinearLayout.LayoutParams(0, -2, 1));
        h.addView(K.text(m, open ? "▾" : "▸", 22, K.brand(), true));
        h.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { K.put("dl_open_" + key, open ? "0" : "1"); show(); } });
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(-1, -2); K.margins(lp, 0, K.dp(8), 0, 0);
        box.addView(h, lp);
        if (open) { LinearLayout in = new LinearLayout(m); in.setOrientation(LinearLayout.VERTICAL); f.fill(in); box.addView(in); }
    }

    /** one Bible, as a row of its own: its name, then what it is (language, New Testament only, recommended) */
    View bibleRow(final String tr, boolean here, String lang) {
        JSONArray v = K.info().optJSONObject("versions") != null ? K.info().optJSONObject("versions").optJSONArray(tr) : null;
        String name = v != null ? v.optString(1, tr) : K.bibleName(tr);
        int dot = name.lastIndexOf(" · "); if (dot > 0) name = name.substring(0, dot);
        boolean nt = name.contains("(New Testament)"); name = name.replace(" (New Testament)", "");
        StringBuilder sub = new StringBuilder(T.t(lang != null ? lang : (v != null ? v.optString(0) : "")));
        if (nt) sub.append(" · New Testament only");
        if (tr.equals(K.defaultBible(K.lang())) || tr.equals("eng-kjv")) sub.append(" · ☦ recommended");
        if (here) { int n = Db.get().books(tr).size(); sub.append(" · ").append(T.f("%s books", n)); }
        LinearLayout r = new LinearLayout(m); r.setGravity(android.view.Gravity.CENTER_VERTICAL); r.setPaddingRelative(K.dp(18), K.dp(10), K.dp(12), K.dp(10));
        r.addView(K.text(m, here ? "✓" : "–", 18, here ? 0xff2e7d32 : K.dim(), true), new LinearLayout.LayoutParams(K.dp(26), -2));
        LinearLayout col = new LinearLayout(m); col.setOrientation(LinearLayout.VERTICAL);
        TextView t = K.text(m, name, 15.5f, K.fg(), true); col.addView(t);
        col.addView(K.text(m, sub.toString(), 12.5f, K.dim(), false));
        r.addView(col, new LinearLayout.LayoutParams(0, -2, 1));
        if (here) {
            r.addView(K.pill(m, "⟳", false, new View.OnClickListener() { public void onClick(View x) { Dl.start(one(tr), null, false, false); } }));
            if (!Db.builtIn(tr)) r.addView(K.pill(m, "✕", false, new View.OnClickListener() { public void onClick(View x) { remove(tr); } }));
        } else r.addView(K.pill(m, T.t("Keep"), true, new View.OnClickListener() { public void onClick(View x) { Dl.start(one(tr), null, false, false); K.toast(T.t("Downloading ") + K.shortBible(tr) + "…"); } }));
        r.setBackgroundResource(android.R.drawable.list_selector_background);
        return r;
    }

    int audioHead = -1;
    /** opens Downloads at the Audio Bibles */
    static void audio(final Main m) {
        K.put("dl_open_audio", "1"); m.show("downloads", true);
        final DlPage p = (DlPage) m.pages.get("downloads"); if (p == null) return;
        p.box.post(new Runnable() { public void run() { View v = p.audioHead >= 0 ? p.box.getChildAt(p.audioHead) : null; View o = (View) p.box.getParent(); if (v != null && o instanceof android.widget.ScrollView) ((android.widget.ScrollView) o).scrollTo(0, v.getTop()); } });
    }

    String filter = "";

    public void show() {
        tick();
        box.removeAllViews();
        // language
        String cur = K.lang(); String curName = cur;
        for (int i = 0; i < K.LANGS.length; i++) if (K.LANGS[i].equals(cur)) curName = Flags.name(Hant.pick());
        final String cn = curName;
        section("lang", "🌐", T.t("Language"), curName, false, new Fill() { public void fill(LinearLayout in) {
            in.addView(K.row(m, cn + T.t("  (change)"), "The language of Today with God and the Bible Dictionary. Your Bibles can be in any language.", new View.OnClickListener() { public void onClick(View v) { chooseLang(); } }));
        } });
        // the Bibles here
        final List<String> have = Db.get().bibles();
        section("have", "📖", T.t("Bibles on this phone"), T.f("%s Bibles", have.size()), true, new Fill() { public void fill(LinearLayout in) {
            for (String tr : have) { in.addView(bibleRow(tr, true, null)); in.addView(K.divider(m)); }
        } });
        // 4.48: the recordings, right after the Bibles
        final File audio = Db.get().file("audio");
        audioHead = box.getChildCount();
        section("audio", "🎧", T.t("Audio Bibles"), audio.exists() && size(audio) > 0 ? T.t("On this phone") + ": " + Audio.mb(size(audio)) : T.t("Listen without the internet"), true, new Fill() { public void fill(LinearLayout in) {
            Audio.list(m, in, new Runnable() { public void run() { if (root.isAttachedToWindow()) show(); } });
            if (audio.exists() && size(audio) > 0) in.addView(K.row(m, "Remove the recordings kept here", Audio.mb(size(audio)), new View.OnClickListener() { public void onClick(View v) {
                new Ask(m).setTitle(T.t("Remove the recordings?")).setMessage(T.t("They can be kept again at any time.")).setPositiveButton(T.t("Remove"), new DialogInterface.OnClickListener() { public void onClick(DialogInterface d, int w) { delete(Db.get().file("audio")); show(); } }).setNegativeButton(T.t("Cancel"), null).show();
            } }));
        } });
        // more Bibles, by language
        final JSONObject vers = K.info().optJSONObject("versions");
        int more = 0; if (vers != null) { Iterator<String> it = vers.keys(); while (it.hasNext()) if (!have.contains(it.next())) more++; }
        section("more", "➕", T.t("More Bibles"), vers == null ? T.t("The list comes with the internet") : T.f("%s Bibles in many languages", more), false, new Fill() { public void fill(LinearLayout in) {
            if (vers == null) { in.addView(K.para(m, "   Open this page once with the internet to see the Bibles you can keep.", 14, K.dim())); return; }
            final android.widget.EditText q = new android.widget.EditText(m); q.setHint(T.t("🔎 Search a language or a Bible")); q.setSingleLine(true); q.setText(filter); q.setTextColor(K.fg());
            LinearLayout.LayoutParams ql = new LinearLayout.LayoutParams(-1, -2); K.margins(ql, K.dp(12), K.dp(6), K.dp(12), K.dp(4)); in.addView(q, ql);
            final LinearLayout list = new LinearLayout(m); list.setOrientation(LinearLayout.VERTICAL); in.addView(list);
            final Runnable draw = new Runnable() { public void run() {
                list.removeAllViews(); String f = filter.toLowerCase(java.util.Locale.ROOT).trim();
                Map<String, List<String>> byLang = new TreeMap<>(String.CASE_INSENSITIVE_ORDER);
                Iterator<String> it = vers.keys();
                while (it.hasNext()) {
                    String tr = it.next(); if (have.contains(tr)) continue; JSONArray v = vers.optJSONArray(tr); String l = v != null ? v.optString(0) : "?", n = v != null ? v.optString(1) : tr;
                    if (f.length() > 0 && !l.toLowerCase(java.util.Locale.ROOT).contains(f) && !n.toLowerCase(java.util.Locale.ROOT).contains(f) && !tr.toLowerCase(java.util.Locale.ROOT).contains(f)) continue;
                    if (!byLang.containsKey(l)) byLang.put(l, new ArrayList<String>()); byLang.get(l).add(tr);
                }
                if (byLang.isEmpty()) { list.addView(K.para(m, T.t("   Nothing found."), 14, K.dim())); return; }
                for (final Map.Entry<String, List<String>> e : byLang.entrySet()) {
                    final String key = "lang_" + e.getKey(); final boolean open = f.length() > 0 || isOpen(key, false);
                    LinearLayout h = new LinearLayout(m); h.setGravity(android.view.Gravity.CENTER_VERTICAL); h.setPaddingRelative(K.dp(18), K.dp(12), K.dp(16), K.dp(12));
                    h.addView(K.text(m, (open ? "▾  " : "▸  ") + T.t(e.getKey()), 15.5f, K.fg(), true), new LinearLayout.LayoutParams(0, -2, 1));
                    h.addView(K.text(m, "" + e.getValue().size(), 13, K.dim(), false));
                    h.setBackgroundResource(android.R.drawable.list_selector_background);
                    h.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { K.put("dl_open_" + key, open ? "0" : "1"); show(); } });
                    list.addView(h); list.addView(K.divider(m));
                    if (open) {
                        java.util.Collections.sort(e.getValue(), new java.util.Comparator<String>() { public int compare(String a, String b) {
                            boolean ra = a.equals(K.defaultBible(K.lang())), rb = b.equals(K.defaultBible(K.lang())); if (ra != rb) return ra ? -1 : 1;
                            return K.bibleName(a).compareToIgnoreCase(K.bibleName(b)); } });
                        for (String tr : e.getValue()) { list.addView(bibleRow(tr, false, e.getKey())); View d = K.divider(m); list.addView(d); }
                    }
                }
            } };
            q.addTextChangedListener(new android.text.TextWatcher() {
                public void beforeTextChanged(CharSequence a, int b, int c, int d) {}
                public void onTextChanged(CharSequence a, int b, int c, int d) {}
                public void afterTextChanged(android.text.Editable a) { filter = a.toString(); draw.run(); }
            });
            draw.run();
        } });
        // study helps
        section("helps", "📚", T.t("Study helps"), T.t("Bible Dictionary, maps"), false, new Fill() { public void fill(LinearLayout in) {
            item(in, T.t("Bible Dictionary"), "dictionary", new Runnable() { public void run() { Dl.start(new ArrayList<String>(), langs(), false, false); } });
            item(in, "Bible Maps (for the dictionary's places)", "maps", new Runnable() { public void run() { Dl.start(new ArrayList<String>(), langs(), true, false); } });
        } });
        section("fathers", "☦", T.t("The Church Fathers"), T.t("Writings and commentary"), false, new Fill() { public void fill(LinearLayout in) {
            item(in, "The Church Fathers: writings and commentary", "library", new Runnable() { public void run() { Dl.start(new ArrayList<String>(), null, false, true); } });
        } });
        section("games", "🎲", T.t("Good Fun games"), T.t("Kept when opened once with the internet"), false, new Fill() { public void fill(LinearLayout in) {
            in.addView(K.row(m, "Open Good Fun", "Open the games once with the internet: they are then kept and play without it.", new View.OnClickListener() { public void onClick(View v) { m.show("fun", true); } }));
        } });
        android.widget.Button all = K.button(m, T.t("Bring everything up to date"), true);
        all.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { Dl.start(have.isEmpty() ? one(K.defaultBible(K.lang())) : have, langs(), true, true); } });
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(-1, -2); K.margins(lp, K.dp(16), K.dp(20), K.dp(16), 0); box.addView(all, lp);
    }

    static List<String> one(String s) { List<String> l = new ArrayList<>(); l.add(s); return l; }
    static List<String> langs() { return one(K.lang()); }

    void item(LinearLayout in, String title, String folder, final Runnable fetch) {
        File f = Db.get().file(folder); boolean here = f.exists() && f.list() != null && f.list().length > 0;
        in.addView(K.row(m, (here ? "✓ " : "– ") + title, (here ? mb(size(f)) + " · touch to fetch again" : "Not yet · touch to keep it"), new View.OnClickListener() { public void onClick(View v) { fetch.run(); } }));
        in.addView(K.divider(m));
    }

    static void delete(File f) { File[] k = f.listFiles(); if (k != null) for (File x : k) delete(x); f.delete(); }

    void chooseLang() { chooseLang(m); }

    static void chooseLang(final Main m) {
        Flags.choose(m, new Flags.Pick() { public void go(String l) {
            if (l.equals(Hant.pick())) return;
            boolean same = l.startsWith("zh") && K.lang().equals("zh"); l = Hant.chosen(l);
            if (same) { Main.reopen = m.current != null ? m.current : "downloads"; m.recreate(); return; }   // 4.80: only the letters change
            K.follow(K.lang(), l); K.put("lang", l);
            List<String> b = new ArrayList<>(); String def = K.defaultBible(l);
            if (!Db.get().bibles().contains(def)) b.add(def);
            if (Net.online()) Dl.start(b, one(l), false, false); else K.toast("The new language's files come with the internet");
            Main.reopen = m.current != null ? m.current : "downloads"; try { m.player.stop(); } catch (Throwable t) {} m.recreate();   // 4.48: every screen is made again in the new language, with its direction and its size of letters
        } });
    }

    void pickBible(final List<String> trs) {
        String[] names = new String[trs.size()]; for (int i = 0; i < trs.size(); i++) names[i] = K.bibleName(trs.get(i));
        new Ask(m).setTitle(T.t("Keep on this phone")).setItems(names, new DialogInterface.OnClickListener() { public void onClick(DialogInterface d, int i) { Dl.start(one(trs.get(i)), null, false, false); } }).show();
    }

    void remove(final String tr) {
        if (Db.get().bibles().size() <= 1) { K.toast("Keep at least one Bible"); return; }
        new Ask(m).setTitle(T.t("Remove ") + K.shortBible(tr) + "?").setMessage(T.t("It can be downloaded again at any time."))
            .setPositiveButton(T.t("Remove"), new DialogInterface.OnClickListener() { public void onClick(DialogInterface d, int w) { Db.get().deleteBible(tr); show(); } })
            .setNegativeButton(T.t("Cancel"), null).show();
    }
}
