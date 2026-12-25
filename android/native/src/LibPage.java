/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.text.Html;
import android.view.Gravity;
import android.view.View;
import android.widget.Button;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.InputStream;
import java.util.ArrayList;
import java.util.List;

/** The Church Fathers: their writings, kept on the phone, to read like books. */
final class LibPage implements Main.Page {
    final Main m;
    final LinearLayout root;
    final TextView title;
    final ScrollView sv;
    final List<Runnable> trail = new ArrayList<>();   // where Back goes
    JSONObject meta;
    float size;

    LibPage(Main m) {
        this.m = m;
        size = K.getf("lib_size", 1f);
        title = m.barTitle(T.t("The Church Fathers"));
        root = new LinearLayout(m); root.setOrientation(LinearLayout.VERTICAL); root.setBackgroundColor(K.bg());
        root.addView(m.bar(title,
            m.barButton("ic_minus", T.t("Smaller text"), new View.OnClickListener() { public void onClick(View v) { zoom(1 / 1.12f); } }),
            m.barButton("ic_plus", T.t("Larger text"), new View.OnClickListener() { public void onClick(View v) { zoom(1.12f); } })));
        sv = new ScrollView(m); root.addView(sv, new LinearLayout.LayoutParams(-1, 0, 1));
        try {
            InputStream in = m.getAssets().open("fathers_meta.json");   // 4.48: it was looked for in a place where it is not, so the list of the Fathers stayed empty
            java.io.ByteArrayOutputStream o = new java.io.ByteArrayOutputStream(); byte[] b = new byte[16384]; int n; while ((n = in.read(b)) > 0) o.write(b, 0, n); in.close();
            meta = new JSONObject(o.toString("UTF-8"));
        } catch (Throwable t) { meta = new JSONObject(); }
    }

    public View view() { return root; }
    public void show() { if (trail.isEmpty()) home(); }
    public boolean back() {
        if (trail.size() <= 1) { trail.clear(); return false; }
        trail.remove(trail.size() - 1); trail.get(trail.size() - 1).run(); return true;
    }

    Runnable current;
    void zoom(float f) { size = Math.max(0.7f, Math.min(2.4f, size * f)); K.putf("lib_size", size); if (!trail.isEmpty()) trail.get(trail.size() - 1).run(); }

    LinearLayout list() {
        LinearLayout box = new LinearLayout(m); box.setOrientation(LinearLayout.VERTICAL); box.setPaddingRelative(0, K.dp(4), 0, K.dp(30));
        sv.removeAllViews(); sv.addView(box); sv.scrollTo(0, 0); return box;
    }

    void push(Runnable r) { trail.add(r); r.run(); }

    TextView head(LinearLayout box, String s) { TextView t = K.text(m, s, 14, K.brand(), true); t.setPaddingRelative(K.dp(16), K.dp(16), K.dp(16), K.dp(4)); box.addView(t); return t; }

    JSONObject index() {
        Object o = Db.get().readJson("library/index.json");
        JSONObject by = new JSONObject();
        if (o instanceof JSONArray) for (int i = 0; i < ((JSONArray) o).length(); i++) { JSONObject x = ((JSONArray) o).optJSONObject(i); try { by.put(x.optString("id"), x); } catch (Throwable t) {} }
        return by;
    }

    void home() {
        trail.clear();
        trail.add(new Runnable() { public void run() { drawHome(); } });
        drawHome();
    }

    void drawHome() {
        title.setText(T.t("The Church Fathers"));
        LinearLayout box = list();
        final JSONObject idx = index();
        try {
            final JSONObject last = new JSONObject(K.get("lib_last", "{}"));
            if (last.has("a") && idx.has(last.optString("a"))) {
                Button b = K.button(m, T.f("Continue: %s", last.optString("title")), true);
                b.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { open(last.optString("a"), last.optString("w"), last.optInt("p")); } });
                LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(-1, -2); K.margins(lp, K.dp(14), K.dp(12), K.dp(14), K.dp(4)); box.addView(b, lp);
            }
        } catch (Throwable t) {}
        if (idx.length() == 0) { TextView t = K.text(m, T.t("The writings of the Church Fathers are not on this phone yet. Open the menu, then Downloads."), 15, K.fg(), false); t.setPaddingRelative(K.dp(16), K.dp(16), K.dp(16), 0); box.addView(t); return; }
        JSONArray eras = meta.optJSONArray("eras"); JSONObject life = meta.optJSONObject("life");
        if (eras != null) for (int i = 0; i < eras.length(); i++) {
            JSONArray era = eras.optJSONArray(i); JSONArray ids = era.optJSONArray(2);
            boolean any = false;
            for (int k = 0; k < ids.length(); k++) if (idx.has(ids.optString(k))) any = true;
            if (!any) continue;
            head(box, T.t(era.optString(0)));
            if (era.optString(1).length() > 0) { TextView el = K.text(m, era.optString(1), 13, K.dim(), false); el.setPaddingRelative(K.dp(16), 0, K.dp(16), K.dp(6)); box.addView(el); }
            for (int k = 0; k < ids.length(); k++) {
                final String a = ids.optString(k); JSONObject x = idx.optJSONObject(a); if (x == null) continue;
                box.addView(K.row(m, T.t(x.optString("name")), life != null ? when(life.optString(a, x.optString("when"))) : when(x.optString("when")), new View.OnClickListener() { public void onClick(View v) {
                    push(new Runnable() { public void run() { author(a); } });
                } }));
                box.addView(K.divider(m));
            }
        }
    }

    /** "c. 347 – 407", "† 304", "2nd century" in the reader's language */
    static String when(String s) {
        if (T.at() < 0) return s;
        String r = T.t(s); if (!r.equals(s)) return r;
        return s.replaceAll("\\bc\\. ", java.util.regex.Matcher.quoteReplacement(T.t("c.")) + " ");
    }

    void author(final String a) {
        JSONObject x = index().optJSONObject(a);
        if (x == null) return;
        title.setText(T.t(x.optString("name")));
        LinearLayout box = list();
        TextView about = K.text(m, meta.optJSONObject("about") != null ? meta.optJSONObject("about").optString(a) : "", 15, K.fg(), false);
        about.setPaddingRelative(K.dp(16), K.dp(12), K.dp(16), K.dp(4)); about.setLineSpacing(K.dp(2), 1.08f);
        if (about.getText().length() > 0) box.addView(about);
        if (T.at() >= 0 && !(K.lang().equals("ru") && "ru".equals(x.optString("lang")))) {   // 4.48: said plainly
            TextView en = K.text(m, "These writings are in English, in translations free for everyone. In your language only their names, dates and introductions are given: the good translations belong to their publishers.", 12.5f, K.dim(), false);
            en.setPaddingRelative(K.dp(16), K.dp(4), K.dp(16), K.dp(6)); box.addView(en);
        }
        Object o = Db.get().readJson("library/" + a + ".json.gz");
        if (!(o instanceof JSONObject)) { box.addView(K.text(m, T.t("Not on this phone yet. Open the menu, then Downloads."), 15, K.dim(), false)); return; }
        JSONObject data = (JSONObject) o;
        sayings(a, box, data);
        JSONArray works = x.optJSONArray("works");
        if (works != null) for (int i = 0; i < works.length(); i++) {
            final JSONObject w = works.optJSONObject(i);
            JSONObject work = data.optJSONObject(w.optString("id"));
            final JSONArray parts = work != null ? work.optJSONArray("p") : null;
            int n = parts != null ? parts.length() : 0;
            box.addView(K.row(m, w.optString("t"), n > 1 ? T.f("%s parts", n) : "", new View.OnClickListener() { public void onClick(View v) {
                if (parts != null && parts.length() > 1) push(new Runnable() { public void run() { parts(a, w.optString("id")); } });
                else open(a, w.optString("id"), 0);
            } }));
            box.addView(K.divider(m));
        }
    }

    /* 4.16: sayings of this Father by theme (assets/sayings.json, the same as the website); each opens the homily it comes from */
    static JSONObject sayingsAll;
    void sayings(final String a, LinearLayout box, JSONObject data) {
        if (sayingsAll == null) try { java.io.InputStream in = m.getAssets().open("sayings.json"); java.io.ByteArrayOutputStream b = new java.io.ByteArrayOutputStream(); byte[] buf = new byte[16384]; int k; while ((k = in.read(buf)) > 0) b.write(buf, 0, k); in.close(); sayingsAll = new JSONObject(b.toString("UTF-8")); } catch (Throwable t) { sayingsAll = new JSONObject(); }
        JSONObject s = sayingsAll.optJSONObject(a); JSONArray th = s != null ? s.optJSONArray("themes") : null;
        if (th == null || th.length() == 0) return;
        int total = 0; for (int i = 0; i < th.length(); i++) total += th.optJSONObject(i).optJSONArray("s").length();
        TextView h = K.text(m, "❝ " + T.t("Sayings by theme") + " (" + total + ")", 13, K.brand(), true); h.setPaddingRelative(K.dp(16), K.dp(14), K.dp(16), K.dp(4)); box.addView(h);
        for (int i = 0; i < th.length(); i++) {
            final JSONObject t = th.optJSONObject(i);
            final LinearLayout body = new LinearLayout(m); body.setOrientation(LinearLayout.VERTICAL); body.setVisibility(i == 0 ? View.VISIBLE : View.GONE);
            final TextView head = K.text(m, "", 16, K.fg(), true); head.setPaddingRelative(K.dp(16), K.dp(10), K.dp(16), K.dp(10));
            final String label = t.optString("i") + "  " + T.t(t.optString("t")) + " · " + t.optJSONArray("s").length();
            head.setText(label + (i == 0 ? "  ▴" : "  ▾"));
            head.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { boolean open = body.getVisibility() != View.VISIBLE; body.setVisibility(open ? View.VISIBLE : View.GONE); head.setText(label + (open ? "  ▴" : "  ▾")); } });
            box.addView(head);
            JSONArray ss = t.optJSONArray("s");
            for (int j = 0; j < ss.length(); j++) {
                final JSONObject x = ss.optJSONObject(j);
                TextView q = K.text(m, x.optString("q"), 18 * size, K.fg(), false); K.reading(q, x.optString("q"), 19 * size, false);
                q.setPaddingRelative(K.dp(28), K.dp(6), K.dp(16), K.dp(2)); body.addView(q);
                final String fname = index().optJSONObject(a) != null ? index().optJSONObject(a).optString("name") : a;
                final String surl = x.optString("w").length() > 0 ? Net.site() + "/know-the-faith/church-fathers/#/" + a + "/" + x.optString("w") + "/" + x.optInt("n") : null;
                TextView add = K.text(m, "＋ " + T.t("Study Pad"), 13, K.brand(), true); add.setPaddingRelative(K.dp(28), K.dp(2), K.dp(16), K.dp(2));
                add.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { Study.pick(m, Study.fathersHtml(x.optString("q"), fname, x.optString("c"), surl)); } });
                body.addView(add);
                final String wid = x.optString("w");
                boolean have = wid.length() > 0 && data.optJSONObject(wid) != null;
                TextView c = K.text(m, (have ? "📖 " : "— ") + x.optString("c"), 13, have ? K.brand() : K.dim(), have);
                c.setGravity(Gravity.END); c.setPaddingRelative(K.dp(16), K.dp(2), K.dp(16), K.dp(12));
                if (have) c.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { open(a, wid, x.optInt("n")); } });
                body.addView(c);
            }
            box.addView(body); box.addView(K.divider(m));
        }
        if (s.optString("src").length() > 0) { TextView src = K.text(m, T.t(s.optString("src")), 12, K.dim(), false); src.setPaddingRelative(K.dp(16), K.dp(4), K.dp(16), K.dp(12)); box.addView(src); }
    }

    void parts(final String a, final String wid) {
        Object o = Db.get().readJson("library/" + a + ".json.gz");
        JSONObject work = o instanceof JSONObject ? ((JSONObject) o).optJSONObject(wid) : null;
        if (work == null) return;
        title.setText(work.optString("t"));
        LinearLayout box = list();
        JSONArray parts = work.optJSONArray("p");
        for (int i = 0; i < parts.length(); i++) {
            final int n = i;
            box.addView(K.row(m, parts.optJSONObject(i).optString("t", T.f("Part %s", i + 1)), null, new View.OnClickListener() { public void onClick(View v) { open(a, wid, n); } }));
            box.addView(K.divider(m));
        }
    }

    void open(final String a, final String wid, final int n) {
        push(new Runnable() { public void run() { read(a, wid, n); } });
    }

    void read(final String a, final String wid, int n) {
        Object o = Db.get().readJson("library/" + a + ".json.gz");
        JSONObject work = o instanceof JSONObject ? ((JSONObject) o).optJSONObject(wid) : null;
        if (work == null) return;
        final JSONArray parts = work.optJSONArray("p");
        if (parts == null || parts.length() == 0) return;
        final int k = Math.max(0, Math.min(n, parts.length() - 1));
        JSONObject p = parts.optJSONObject(k);
        String t = work.optString("t") + (parts.length() > 1 && p.optString("t").length() > 0 ? " · " + p.optString("t") : "");
        title.setText(t);
        try { K.put("lib_last", new JSONObject().put("a", a).put("w", wid).put("p", k).put("title", t).toString()); } catch (Throwable x) {}
        LinearLayout box = list();
        TextView body = new TextView(m); body.setPaddingRelative(K.dp(18), K.dp(14), K.dp(18), K.dp(20));
        body.setTextColor(K.fg()); K.reading(body, p.optString("h"), 20 * size, false);
        body.setText(Html.fromHtml("<h2>" + K.esc(t) + "</h2>" + p.optString("h"), Html.FROM_HTML_MODE_COMPACT)); body.setTextIsSelectable(true);
        /* 4.17: choose words, then "Study Pad": they go into one of your Study Pads, with where they come from */
        final String who = index().optJSONObject(a) != null ? index().optJSONObject(a).optString("name") : a, cite = t, url = Net.site() + "/know-the-faith/church-fathers/#/" + a + "/" + wid + "/" + k;
        final TextView bodyF = body;
        body.setCustomSelectionActionModeCallback(new android.view.ActionMode.Callback() {
            public boolean onCreateActionMode(android.view.ActionMode mode, android.view.Menu menu) { menu.add(0, 0x5ad, 0, "🗂 " + T.t("Study Pad")); return true; }
            public boolean onPrepareActionMode(android.view.ActionMode mode, android.view.Menu menu) { return false; }
            public boolean onActionItemClicked(android.view.ActionMode mode, android.view.MenuItem item) {
                if (item.getItemId() != 0x5ad) return false;
                int s0 = Math.max(0, Math.min(bodyF.getSelectionStart(), bodyF.getSelectionEnd())), s1 = Math.max(bodyF.getSelectionStart(), bodyF.getSelectionEnd());
                String q = bodyF.getText().subSequence(s0, Math.min(s1, bodyF.getText().length())).toString().trim();
                if (q.length() > 0) Study.pick(m, Study.fathersHtml(q, who, cite, url));
                mode.finish(); return true;
            }
            public void onDestroyActionMode(android.view.ActionMode mode) {}
        });
        box.addView(body);
        if (parts.length() > 1) {
            LinearLayout nav = new LinearLayout(m); nav.setGravity(Gravity.CENTER); nav.setPaddingRelative(K.dp(12), 0, K.dp(12), K.dp(20));
            if (k > 0) { Button b = K.button(m, T.t("← Before"), false); b.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { trail.remove(trail.size() - 1); open(a, wid, k - 1); } }); nav.addView(b); }
            TextView c = K.text(m, "  " + (k + 1) + " / " + parts.length() + "  ", 14, K.dim(), false); nav.addView(c);
            if (k < parts.length() - 1) { Button b = K.button(m, T.t("Next →"), true); b.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { trail.remove(trail.size() - 1); open(a, wid, k + 1); } }); nav.addView(b); }
            box.addView(nav);
        }
    }
}
