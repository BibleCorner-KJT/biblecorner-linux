/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.text.SpannableStringBuilder;
import android.text.style.RelativeSizeSpan;
import android.text.style.StyleSpan;
import android.text.style.SuperscriptSpan;
import android.view.Gravity;
import android.view.View;
import android.widget.GridLayout;
import android.widget.LinearLayout;
import android.widget.TextView;

import org.json.JSONArray;
import org.json.JSONObject;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

/** 4.2 · You Today: "How are you today?" – choose a feeling and read what God says to you in the Scriptures.
    The words and verses come from the website's own page in your language (editing that page updates the app);
    a copy is kept on the phone, so it works without the internet. */
final class YouPage implements Main.Page {
    final Main m;
    final LinearLayout root, box;
    final TextView title;
    JSONObject open;
    static final Map<String, String> EMO = new HashMap<>();
    static {
        String[] e = {"thankful", "🙏", "angry", "😠", "anxious", "😟", "betrayed", "💔", "dealing-with-loss", "🕊️", "discouraged", "😞", "financial-issues", "🪙", "hatred", "🔥", "in-danger", "🛡️", "jealous", "😒",
            "lacking-faith", "🕯️", "lazy", "💤", "leaving-on-a-trip", "🧳", "lonely", "🫂", "need-courage", "🦁", "need-direction", "🧭", "prayerful", "📿", "sad", "😢", "scared", "😨", "seeking-peace", "🌿",
            "sinful", "🤲", "tempted", "⚠️", "weak", "🌱", "comfort", "🤍"};
        for (int i = 0; i < e.length; i += 2) EMO.put(e[i], e[i + 1]);
    }

    YouPage(Main m) {
        this.m = m;
        box = new LinearLayout(m); box.setOrientation(LinearLayout.VERTICAL); box.setPaddingRelative(K.dp(14), K.dp(10), K.dp(14), K.dp(40));
        title = m.barTitle(T.t("You Today"));
        root = m.scrollPage(m.bar(title), box);
    }

    public View view() { return root; }
    public boolean back() { if (open != null) { list(); return true; } return false; }

    String key() { return "you_" + K.lang(); }
    JSONObject data() {
        Object o = K.kvJson(key());
        if (o instanceof JSONObject) return (JSONObject) o;
        try { String h = Pack.page("you", K.lang()); JSONObject d = h == null ? null : parse(h); if (d != null) { Db.get().setKv(key(), d.toString()); return d; } } catch (Throwable t) {}   // 4.7: from the pack
        return null;
    }

    public void show() {
        if (open == null) list();
        if (!Net.online()) return;
        final String k = key(), url = Html.pageUrl("you", "/how-are-you-today/");
        K.bg(new K.Work<JSONObject>() { public JSONObject run() throws Exception {
            JSONObject d = parse(new String(Net.get(url, null, 60000, true), "UTF-8"));
            if (d != null) Db.get().setKv(k, d.toString());
            return d;
        } }, new K.Done<JSONObject>() { public void done(JSONObject d, Throwable e) { if (d != null && open == null && k.equals(key()) && root.isAttachedToWindow()) list(); } });
    }

    /** the page -> {feelings: [{id, title, sub, passages: [{ref, href, verses: [[n, text]]}]}], comfort, quote} */
    static JSONObject parse(String html) throws Exception {
        Html.Node rootN = Html.parse(html);
        JSONObject out = new JSONObject(); JSONArray feelings = new JSONArray();
        Html.Node fe = rootN.first(Html.id("feelings"));
        if (fe == null) return null;
        Html.Node q = fe.first(new Html.Pred() { public boolean ok(Html.Node n) { return n.cls("border-l-4") || n.attr("class").contains("border-yellow"); } });
        if (q != null) {
            Html.Node p = q.first(Html.tag("p")), a = q.first(Html.tag("a"));
            out.put("quote", new JSONObject().put("text", p != null ? p.text() : "").put("ref", a != null ? a.text() : "").put("href", a != null ? a.attr("href") : ""));
        }
        for (Html.Node d : fe.all(new Html.Pred() { public boolean ok(Html.Node n) { return n.tag.equals("details") && n.attr("id").length() > 0; } })) {
            final Html.Node sm = d.first(Html.tag("summary"));
            List<Html.Node> spans = sm == null ? new java.util.ArrayList<Html.Node>() : sm.all(new Html.Pred() { public boolean ok(Html.Node n) { return n.tag.equals("span") && n.parent != null && n.parent.tag.equals("span"); } });
            JSONObject f = new JSONObject().put("id", d.attr("id")).put("title", !spans.isEmpty() ? spans.get(0).text() : sm != null ? sm.text() : "").put("sub", spans.size() > 1 ? spans.get(1).text() : "");
            JSONArray passages = new JSONArray();
            for (final Html.Node a : d.all(new Html.Pred() { public boolean ok(Html.Node n) { return n.tag.equals("a") && n.attr("href").contains("#/p/"); } })) {
                if (!a.text().matches(".*\\d.*")) continue;   // "Read the whole chapter", not a passage of its own
                JSONArray verses = new JSONArray();
                for (Html.Node p : a.parent.all(Html.tag("p"))) {
                    if (a.inside(p)) continue;
                    Html.Node sp = p.first(Html.tag("span")); String num = sp != null ? sp.text() : "", whole = p.text("a");
                    if (whole.isEmpty()) continue;
                    verses.put(new JSONArray().put(num).put(num.length() > 0 && whole.startsWith(num) ? whole.substring(num.length()).trim() : whole));
                }
                passages.put(new JSONObject().put("ref", a.text()).put("href", a.attr("href")).put("verses", verses));
            }
            f.put("passages", passages);
            if (f.optString("title").length() > 0) feelings.put(f);
        }
        out.put("feelings", feelings);
        Html.Node cm = rootN.first(Html.id("comfort"));
        if (cm != null) {
            Html.Node h2 = cm.first(Html.tag("h2")), p0 = cm.first(Html.tag("p"));
            JSONObject c = new JSONObject().put("id", "comfort").put("title", h2 != null ? h2.text() : "Comfort verses").put("sub", p0 != null ? p0.text() : "");
            JSONArray ps = new JSONArray();
            for (Html.Node ar : cm.all(Html.tag("article"))) {
                Html.Node a = ar.first(Html.tag("a")); List<Html.Node> pp = ar.all(Html.tag("p"));
                ps.put(new JSONObject().put("ref", a != null ? a.text() : "").put("href", a != null ? a.attr("href") : "").put("verses", new JSONArray().put(new JSONArray().put("").put(pp.isEmpty() ? "" : pp.get(pp.size() - 1).text()))));
            }
            c.put("passages", ps);
            if (ps.length() > 0) out.put("comfort", c);
        }
        return feelings.length() > 0 ? out : null;
    }

    TextView ref(final String ref, final String href) {
        TextView t = K.text(m, ref + "  →", 15, K.accent(), true); t.setPaddingRelative(0, K.dp(6), 0, K.dp(6));
        t.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { m.link(href); } });
        return t;
    }

    void list() {
        open = null; title.setText(T.t("You Today")); box.removeAllViews();
        JSONObject d = data();
        LinearLayout hero = new LinearLayout(m); hero.setOrientation(LinearLayout.VERTICAL); hero.setPaddingRelative(K.dp(18), K.dp(16), K.dp(18), K.dp(16));
        hero.setBackground(K.round(K.dark() ? 0xff2d1f35 : 0xfff4e9f8, 16));
        hero.addView(K.text(m, T.t("💬 YOU TODAY"), 12, K.gold(), true));
        hero.addView(K.text(m, T.t("How are you today?"), 24, K.brand(), true));
        hero.addView(K.text(m, T.t("Choose how you feel. God speaks to you in the Scriptures."), 14, K.dim(), false));
        JSONObject q = d == null ? null : d.optJSONObject("quote");
        if (q != null && q.optString("text").length() > 0) {
            TextView qt = K.para(m, T.q(q.optString("text")), 18, K.fg()); K.reading(qt, q.optString("text"), 18, true); qt.setPaddingRelative(0, K.dp(10), 0, 0); hero.addView(qt);
            if (q.optString("ref").length() > 0) hero.addView(ref(q.optString("ref"), q.optString("href")));
        }
        box.addView(hero);
        if (d == null) { TextView t = K.text(m, Net.online() ? "Loading…" : "Open this page once with the internet: it is then kept on the phone.", 15, K.dim(), false); t.setPaddingRelative(0, K.dp(16), 0, 0); box.addView(t); return; }
        GridLayout g = new GridLayout(m); g.setColumnCount(m.getResources().getDisplayMetrics().widthPixels > K.dp(560) ? 3 : 2);
        JSONArray all = d.optJSONArray("feelings"); JSONArray list = new JSONArray();
        for (int i = 0; all != null && i < all.length(); i++) list.put(all.opt(i));
        if (d.optJSONObject("comfort") != null) list.put(d.optJSONObject("comfort"));
        for (int i = 0; i < list.length(); i++) {
            final JSONObject f = list.optJSONObject(i);
            LinearLayout c = new LinearLayout(m); c.setOrientation(LinearLayout.VERTICAL); c.setPaddingRelative(K.dp(12), K.dp(12), K.dp(12), K.dp(12));
            c.setBackground(K.round(f.optString("id").equals("comfort") ? (K.dark() ? 0xff2a2418 : 0xfffff6df) : K.card(), 14)); c.setElevation(K.dp(1.5f));
            c.addView(K.text(m, EMO.containsKey(f.optString("id")) ? EMO.get(f.optString("id")) : "✨", 26, K.fg(), false));
            c.addView(K.text(m, f.optString("title"), 15.5f, K.fg(), true));
            if (f.optString("sub").length() > 0) { TextView s = K.text(m, f.optString("sub"), 12.5f, K.dim(), false); s.setMaxLines(2); s.setEllipsize(android.text.TextUtils.TruncateAt.END); c.addView(s); }
            c.setForeground(m.getDrawable(android.R.drawable.list_selector_background));
            c.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { detail(f); } });
            GridLayout.LayoutParams lp = new GridLayout.LayoutParams(GridLayout.spec(GridLayout.UNDEFINED), GridLayout.spec(GridLayout.UNDEFINED, 1f));
            lp.width = 0; K.margins(lp, K.dp(5), K.dp(5), K.dp(5), K.dp(5));
            g.addView(c, lp);
        }
        LinearLayout.LayoutParams gl = new LinearLayout.LayoutParams(-1, -2); K.margins(gl, 0, K.dp(10), 0, 0);
        box.addView(g, gl);
        top();
    }

    void top() { View p = (View) box.getParent(); if (p instanceof android.widget.ScrollView) ((android.widget.ScrollView) p).scrollTo(0, 0); }

    void detail(JSONObject f) {
        open = f; title.setText(f.optString("title")); box.removeAllViews();
        LinearLayout head = new LinearLayout(m); head.setGravity(Gravity.CENTER_VERTICAL);
        head.addView(K.text(m, EMO.containsKey(f.optString("id")) ? EMO.get(f.optString("id")) : "✨", 40, K.fg(), false));
        LinearLayout col = new LinearLayout(m); col.setOrientation(LinearLayout.VERTICAL); col.setPaddingRelative(K.dp(12), 0, 0, 0);
        col.addView(K.text(m, f.optString("title"), 22, K.brand(), true));
        if (f.optString("sub").length() > 0) col.addView(K.text(m, f.optString("sub"), 14, K.dim(), false));
        head.addView(col, new LinearLayout.LayoutParams(0, -2, 1)); box.addView(head);
        JSONArray ps = f.optJSONArray("passages");
        for (int i = 0; ps != null && i < ps.length(); i++) {
            JSONObject p = ps.optJSONObject(i);
            LinearLayout c = K.cardIn(m, box);
            LinearLayout top = new LinearLayout(m); top.setGravity(Gravity.CENTER_VERTICAL);
            top.addView(ref(p.optString("ref"), p.optString("href")), new LinearLayout.LayoutParams(0, -2, 1));
            StringBuilder plain = new StringBuilder(p.optString("ref"));
            SpannableStringBuilder sb = new SpannableStringBuilder();
            JSONArray vs = p.optJSONArray("verses");
            for (int j = 0; vs != null && j < vs.length(); j++) {
                JSONArray v = vs.optJSONArray(j); String n = v.optString(0), t = v.optString(1);
                plain.append('\n').append(n.length() > 0 ? n + " " : "").append(t);
                if (n.length() > 0) { int a = sb.length(); sb.append(n).append(' '); sb.setSpan(new SuperscriptSpan(), a, sb.length(), 0); sb.setSpan(new RelativeSizeSpan(0.65f), a, sb.length(), 0); sb.setSpan(new StyleSpan(android.graphics.Typeface.BOLD), a, sb.length(), 0); }
                sb.append(t).append(' ');
            }
            final String cp = plain.toString();
            TextView copy = K.text(m, "⎘", 20, K.dim(), false); copy.setPaddingRelative(K.dp(10), 0, K.dp(4), 0); copy.setContentDescription(T.t("Copy"));
            copy.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { K.copy(cp); } });
            top.addView(copy);
            TextView share = K.text(m, "↗", 20, K.dim(), false); share.setPaddingRelative(K.dp(10), 0, K.dp(4), 0); share.setContentDescription(T.t("Share"));   // 4.5
            share.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { Share.text(m, cp + "\n\nbiblecorner.com"); } });
            top.addView(share); c.addView(top);
            TextView vt = K.para(m, sb, 19, K.fg()); K.reading(vt, sb, 19, false); c.addView(vt);
        }
        LinearLayout end = new LinearLayout(m); end.setGravity(Gravity.CENTER); end.setPaddingRelative(0, K.dp(10), 0, 0);
        end.addView(K.pill(m, T.t("🙏 Pray about it"), true, new View.OnClickListener() { public void onClick(View v) { m.show("pray", true); } }));
        end.addView(K.pill(m, T.t("← All feelings"), false, new View.OnClickListener() { public void onClick(View v) { list(); } }));
        box.addView(end);
        top();
    }
}
