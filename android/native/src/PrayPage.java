/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.text.InputType;
import android.view.Gravity;
import android.view.View;
import android.widget.Button;
import android.widget.CheckBox;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.TextView;

import org.json.JSONArray;
import org.json.JSONObject;

import java.util.List;
import java.util.Map;
import java.util.regex.Pattern;

/** 4.2 · Prayer, made by the app: the daily prayers, the Creed and a poem to pray; "Ask for prayer" (a request,
    shown on the prayer board after review); and the prayer board, to pray for one another and reply. The words come
    from the website's own Prayer page in your language, kept on the phone. What is written without the internet
    waits on the phone and is sent by itself later. */
final class PrayPage implements Main.Page {
    final Main m;
    final LinearLayout root, box, tabs;
    final TextView title;
    String tab = "pray"; JSONObject open;
    static final Pattern LORDS = Pattern.compile("lord.?s prayer|notre p|padre nuestro|vater ?unser|pai nosso|oração do senhor|onze vader|gebed des here?n|ojcze nasz|modlitwa pańska|göklerdeki babamız|rab'bin duası|оче наш|молитва господња|സ്വർഗ്ഗസ്ഥനായ|കർത്തൃപ്രാർത്ഥന|отче наш|молитва господня|tatăl nostru|rugăciunea domnească|baba yetu|sala ya bwana|ای پدر ما|دعای ربانی|اے ہمارے آسمانی باپ|دعائے ربانی|আমাদের পিতা|প্রভুর প্রার্থনা|fader vår|vår fader|herrens bön|bapa kami|doa bapa kami|отче|πάτερ|ابانا|أبانا|天父|हे हमारे", Pattern.CASE_INSENSITIVE);

    PrayPage(Main m) {
        this.m = m;
        box = new LinearLayout(m); box.setOrientation(LinearLayout.VERTICAL); box.setPaddingRelative(K.dp(14), K.dp(6), K.dp(14), K.dp(40));
        title = m.barTitle(T.t("Prayer"));
        LinearLayout inner = new LinearLayout(m); inner.setOrientation(LinearLayout.VERTICAL);
        tabs = new LinearLayout(m); tabs.setPaddingRelative(K.dp(10), K.dp(8), K.dp(10), K.dp(4));
        String[][] t = {{"pray", "🙏 Pray"}, {"ask", "✍️ Ask"}, {"board", "🤝 Prayer board"}};
        for (final String[] x : t) {
            Button b = K.button(m, x[1], false); b.setTag(x[0]); b.setTextSize(13.5f);
            b.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { tab = x[0]; draw(); } });
            LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(0, -2, 1); K.margins(lp, K.dp(3), 0, K.dp(3), 0);
            tabs.addView(b, lp);
        }
        inner.addView(tabs); inner.addView(box);
        root = m.scrollPage(m.bar(title), inner);
    }

    public View view() { return root; }
    public boolean back() { if (open != null) { draw(); return true; } return false; }

    String key() { return "pray_" + K.lang(); }
    JSONObject data() {
        Object o = K.kvJson(key());
        if (o instanceof JSONObject) return (JSONObject) o;
        try { String h = Pack.page("pray", K.lang()); JSONObject d = h == null ? null : parse(h); if (d != null) { Db.get().setKv(key(), d.toString()); return d; } } catch (Throwable t) {}   // 4.7: from the pack
        return null;
    }

    public void show() {
        if (open == null) draw();
        if (!Net.online()) return;
        final String k = key(), url = Html.pageUrl("pray", "/prayer/");
        K.bg(new K.Work<JSONObject>() { public JSONObject run() throws Exception {
            JSONObject d = parse(new String(Net.get(url, null, 60000, true), "UTF-8"));
            if (d != null) Db.get().setKv(k, d.toString());
            return d;
        } }, new K.Done<JSONObject>() { public void done(JSONObject d, Throwable e) { if (d != null && open == null && !tab.equals("ask") && k.equals(key()) && root.isAttachedToWindow()) draw(); } });
        if (queue().length() > 0) send(null, "", "");
    }

    // ---------- reading the website's Prayer page ----------
    static JSONObject parse(String html) throws Exception {
        Html.Node r = Html.parse(html);
        JSONObject out = new JSONObject(); JSONArray prayers = new JSONArray(), board = new JSONArray();
        Html.Node po = r.first(Html.id("pray-one-for-another"));
        Html.Node bq = po == null ? null : po.first(Html.tag("blockquote"));
        if (bq != null) { Html.Node a0 = bq.parent.first(Html.tag("a")); out.put("quote", new JSONObject().put("text", bq.text()).put("ref", a0 != null ? a0.text() : "").put("href", a0 != null ? a0.attr("href") : "")); }
        Html.Node dp = r.first(Html.id("daily-prayers"));
        if (dp != null) for (final Html.Node d : dp.all(Html.tag("details"))) {
            Html.Node h3 = d.first(Html.tag("h3")); final Html.Node sm = d.first(Html.tag("summary"));
            String t = h3 != null && h3.text().length() > 0 ? h3.text() : sm != null ? sm.text() : "";
            JSONObject p = new JSONObject().put("id", d.attr("id")).put("title", t).put("icon", "📿"); JSONArray blocks = new JSONArray();
            for (Html.Node el : d.all(Html.tag("p"))) {
                if (sm != null && el.inside(sm)) continue;
                Html.Node a = el.first(new Html.Pred() { public boolean ok(Html.Node n) { return n.tag.equals("a") && n.attr("href").contains("#/p/"); } });
                if (a != null && el.text().equals(a.text())) { p.put("ref", a.text()).put("href", a.attr("href")); continue; }
                String tx = Html.keepLines(el);
                if (tx.length() > 0) { boolean q = false; for (Html.Node n = el.parent; n != null && n != d; n = n.parent) if (n.tag.equals("blockquote")) q = true; blocks.put(new JSONObject().put("q", q).put("t", tx)); }
            }
            if (LORDS.matcher(t).find() || prayers.length() == 0) p.put("icon", "✝️");
            p.put("blocks", blocks);
            if (blocks.length() > 0) prayers.put(p);
        }
        Html.Node cr = r.first(Html.id("creed")); Html.Node crd = cr == null ? null : cr.first(Html.tag("details"));
        if (crd != null) {
            Html.Node h3 = crd.first(Html.tag("h3")), h2 = cr.first(Html.tag("h2"));
            JSONArray blocks = new JSONArray(); for (Html.Node x : crd.all(Html.tag("p"))) { String tx = Html.keepLines(x); if (tx.length() > 0) blocks.put(new JSONObject().put("t", tx)); }
            prayers.put(new JSONObject().put("id", "creed").put("title", h3 != null && h3.text().length() > 0 ? h3.text() : h2 != null ? h2.text() : "The Creed").put("icon", "☦").put("blocks", blocks));
        }
        Html.Node pm = r.first(Html.id("poem")); Html.Node art = pm == null ? null : pm.first(Html.tag("article"));
        if (art != null) {
            Html.Node h2 = pm.first(Html.tag("h2")); String by = "";
            if (h2 != null && h2.parent != null) { List<Html.Node> sib = h2.parent.children(null); int i = sib.indexOf(h2); if (i >= 0 && i + 1 < sib.size() && sib.get(i + 1).tag.equals("p")) by = sib.get(i + 1).text(); }
            JSONArray blocks = new JSONArray(); for (Html.Node x : art.all(Html.tag("p"))) { String tx = Html.keepLines(x); if (tx.length() > 0) blocks.put(new JSONObject().put("t", tx).put("poem", true)); }
            prayers.put(new JSONObject().put("id", "poem").put("title", h2 != null ? h2.text() : "").put("by", by).put("icon", "🕊️").put("blocks", blocks));
        }
        Html.Node sp = r.first(Html.id("shared-prayers"));
        int n = 0;
        if (sp != null) for (Html.Node ar : sp.all(Html.tag("article"))) {
            n++;
            List<Html.Node> kids = ar.children(null); Html.Node head = !kids.isEmpty() && kids.get(0).tag.equals("div") ? kids.get(0) : null;
            List<Html.Node> direct = ar.children("p");
            JSONObject it = new JSONObject().put("key", ar.attr("id").length() > 0 ? ar.attr("id") : "legacy-" + n);
            if (head != null) { List<Html.Node> hp = head.all(Html.tag("p")); it.put("label", hp.size() > 0 ? hp.get(0).text() : "").put("meta", hp.size() > 1 ? hp.get(1).text() : ""); }
            else { it.put("label", direct.size() > 0 ? direct.get(0).text() : "").put("meta", direct.size() > 1 ? direct.get(1).text() : ""); direct = direct.size() > 2 ? direct.subList(2, direct.size()) : new java.util.ArrayList<Html.Node>(); }
            JSONArray text = new JSONArray(); for (Html.Node p : direct) { String tx = Html.keepLines(p); if (tx.length() > 0) text.put(tx); }
            JSONArray replies = new JSONArray();
            for (Html.Node c : kids) {
                if (!c.tag.equals("div") || c == head) continue;
                Html.Node f = c.first(Html.tag("form"));
                if (f != null) {
                    for (Html.Node rr : c.children("div")) { Html.Node nm = rr.first(Html.tag("strong")); if (nm != null) replies.put(new JSONObject().put("name", nm.text()).put("text", Html.keepLines(rr.first(Html.tag("p"))))); }
                    it.put("form", new JSONObject().put("prayer_id", val(f, "prayer_id")).put("legacy", val(f, "legacy").length() > 0 ? val(f, "legacy") : "0"));
                } else {
                    List<Html.Node> ps = c.all(Html.tag("p"));
                    if (ps.size() >= 2) replies.put(new JSONObject().put("name", ps.get(0).text()).put("text", Html.keepLines(ps.get(ps.size() - 1))));
                }
            }
            it.put("text", text).put("replies", replies);
            if (text.length() > 0) board.put(it);
        }
        out.put("prayers", prayers).put("board", board);
        return prayers.length() > 0 || board.length() > 0 ? out : null;
    }

    static String val(Html.Node f, final String name) {
        Html.Node x = f.first(new Html.Pred() { public boolean ok(Html.Node n) { return name.equals(n.attrs.get("name")); } });
        return x == null ? "" : x.attr("value");
    }

    // ---------- what waits to be sent ----------
    static JSONArray queue() { Object o = K.kvJson("pray_queue"); return o instanceof JSONArray ? (JSONArray) o : new JSONArray(); }
    static void enqueue(JSONObject it) { try { JSONArray q = queue(); q.put(it.put("at", System.currentTimeMillis() / 1000)); Db.get().setKv("pray_queue", q.toString()); } catch (Throwable t) {} }

    /** (in the background) send what waits; true when the last one was received */
    static synchronized Boolean sendAll() throws Exception {
        JSONArray q = queue(); if (q.length() == 0) return null;
        Html.Node r = Html.parse(new String(Net.get(Html.pageUrl("pray", "/prayer/"), null, 60000, true), "UTF-8"));
        List<Html.Node> forms = r.all(Html.tag("form"));
        JSONArray left = new JSONArray(); Boolean last = null;
        for (int i = 0; i < q.length(); i++) {
            JSONObject it = q.getJSONObject(i), data = it.getJSONObject("data");
            Map<String, String> post = new java.util.LinkedHashMap<>();
            java.util.Iterator<String> ks = data.keys(); while (ks.hasNext()) { String k = ks.next(); post.put(k, data.optString(k)); }
            post.put("kjt_json", "1");
            Html.Node f = null;
            if (it.optString("kind").equals("request")) {
                for (Html.Node x : forms) if (x.attrs.containsKey("data-kjt-prayer")) { f = x; break; }
                post.put("action", "kjt_submit_prayer"); if (f != null) post.put("kjt_prayer_nonce", val(f, "kjt_prayer_nonce"));
            } else {
                for (Html.Node x : forms) if (val(x, "prayer_id").equals(data.optString("prayer_id")) && (val(x, "legacy").length() > 0 ? val(x, "legacy") : "0").equals(data.optString("legacy", "0"))) { f = x; break; }
                post.put("action", "kjt_prayer_reply"); if (f != null) post.put("kjt_reply_nonce", val(f, "kjt_reply_nonce"));
            }
            if (f == null) { last = false; continue; }
            String dest = f.attr("action"); if (dest.isEmpty()) dest = "/wp-admin/admin-post.php";
            if (!dest.startsWith("http")) dest = Net.site() + (dest.startsWith("/") ? "" : "/") + dest;
            try {
                JSONObject j = new JSONObject(new String(Net.get(dest, Net.form(post), 60000, false), "UTF-8"));
                last = "sent".equals(j.optString("result"));
            } catch (Throwable t) { left.put(it); }
        }
        Db.get().setKv("pray_queue", left.toString());
        return left.length() > 0 ? null : last;
    }

    void send(final TextView msg, final String ok, final String bad) {
        if (!Net.online()) { if (msg != null) msg.setText(T.t("✓ Kept on the phone. It will be sent by itself when you are back online.")); return; }
        if (msg != null) msg.setText(T.t("Sending…"));
        K.bg(new K.Work<Boolean>() { public Boolean run() throws Exception { return sendAll(); } }, new K.Done<Boolean>() { public void done(Boolean r, Throwable e) {
            if (msg == null) return;
            if (e != null || r == null || queue().length() > 0) msg.setText(T.t("✓ Kept on the phone. It will be sent by itself when you are back online."));
            else msg.setText(r ? "✓ " + ok : bad);
        } });
    }

    // ---------- drawing ----------
    void markTabs() {
        for (int i = 0; i < tabs.getChildCount(); i++) {
            Button b = (Button) tabs.getChildAt(i); boolean on = tab.equals(b.getTag());
            b.setBackground(K.round(on ? 0xff3e093f : K.card(), 20)); b.setTextColor(on ? 0xffffffff : K.fg());
        }
        tabs.setVisibility(open == null ? View.VISIBLE : View.GONE);
    }

    void top() { View p = (View) box.getParent().getParent(); if (p instanceof android.widget.ScrollView) ((android.widget.ScrollView) p).scrollTo(0, 0); }

    TextView ref(final String ref, final String href) {
        TextView t = K.text(m, ref + "  →", 15, K.accent(), true); t.setPaddingRelative(0, K.dp(6), 0, K.dp(6));
        t.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { m.link(href); } });
        return t;
    }

    void pending() {
        int n = queue().length();
        if (n > 0) { TextView t = K.text(m, T.t("⏳ Waiting to be sent (no internet): ") + n, 14, K.dim(), false); t.setPaddingRelative(0, K.dp(10), 0, 0); box.addView(t); }
    }

    void draw() {
        open = null; title.setText(T.t("Prayer")); box.removeAllViews(); markTabs(); top();
        if (tab.equals("ask")) { ask(); return; }
        JSONObject d = data();
        if (d == null) { TextView t = K.text(m, Net.online() ? "Loading…" : "Open this page once with the internet: it is then kept on the phone.", 15, K.dim(), false); t.setPaddingRelative(0, K.dp(16), 0, 0); box.addView(t); return; }
        if (tab.equals("board")) { board(d); return; }
        JSONObject q = d.optJSONObject("quote");
        if (q != null && q.optString("text").length() > 0) {
            LinearLayout hero = new LinearLayout(m); hero.setOrientation(LinearLayout.VERTICAL); hero.setPaddingRelative(K.dp(18), K.dp(14), K.dp(18), K.dp(14));
            hero.setBackground(K.round(K.dark() ? 0xff2d1f35 : 0xfff4e9f8, 16));
            TextView qt = K.para(m, T.q(q.optString("text")), 18, K.fg()); K.reading(qt, q.optString("text"), 18, true); hero.addView(qt);
            if (q.optString("ref").length() > 0) hero.addView(ref(q.optString("ref"), q.optString("href")));
            LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(-1, -2); K.margins(lp, 0, K.dp(6), 0, K.dp(6)); box.addView(hero, lp);
        }
        JSONArray ps = Hymns.with(d.optJSONArray("prayers"));   // 4.62: the hymns of Christmas and Pascha
        for (int i = 0; ps != null && i < ps.length(); i++) {
            final JSONObject p = ps.optJSONObject(i);
            LinearLayout c = K.cardIn(m, box); c.setOrientation(LinearLayout.HORIZONTAL); c.setGravity(Gravity.CENTER_VERTICAL);
            c.addView(K.text(m, p.optString("icon", "📿"), 28, K.fg(), false));
            LinearLayout col = new LinearLayout(m); col.setOrientation(LinearLayout.VERTICAL); col.setPaddingRelative(K.dp(12), 0, 0, 0);
            col.addView(K.text(m, p.optString("title"), 16, K.fg(), true));
            JSONArray b = p.optJSONArray("blocks"); String first = b != null && b.length() > 0 ? T.t(b.optJSONObject(0).optString("t")).replaceAll("\\s+", " ") : "";
            TextView s = K.text(m, first, 13, K.dim(), false); s.setMaxLines(2); s.setEllipsize(android.text.TextUtils.TruncateAt.END); col.addView(s);
            c.addView(col, new LinearLayout.LayoutParams(0, -2, 1));
            c.setForeground(m.getDrawable(android.R.drawable.list_selector_background));
            c.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { read(p); } });
        }
    }

    void read(JSONObject p) {
        open = p; title.setText(p.optString("title")); box.removeAllViews(); markTabs(); top();
        LinearLayout c = K.cardIn(m, box);
        LinearLayout head = new LinearLayout(m); head.setGravity(Gravity.CENTER_VERTICAL);
        head.addView(K.text(m, p.optString("icon", "📿"), 34, K.fg(), false));
        TextView h = K.text(m, p.optString("title"), 21, K.brand(), true); h.setPaddingRelative(K.dp(12), 0, 0, 0); head.addView(h, new LinearLayout.LayoutParams(0, -2, 1));
        c.addView(head);
        if (p.optString("by").length() > 0) c.addView(K.text(m, p.optString("by"), 14, K.dim(), false));
        StringBuilder all = new StringBuilder(p.optString("title")).append("\n\n");
        JSONArray b = p.optJSONArray("blocks");
        for (int i = 0; b != null && i < b.length(); i++) {
            JSONObject x = b.optJSONObject(i);
            TextView t = K.para(m, x.optString("t"), 19, K.fg()); K.reading(t, t.getText(), 19, x.optBoolean("poem"));
            t.setPaddingRelative(x.optBoolean("q") ? K.dp(14) : 0, K.dp(6), 0, K.dp(6));
            c.addView(t); all.append(T.t(x.optString("t"))).append("\n\n");
        }
        if (p.optString("ref").length() > 0) { c.addView(ref(p.optString("ref"), p.optString("href"))); all.append("— ").append(p.optString("ref")); }
        final String txt = all.toString().trim();
        LinearLayout end = new LinearLayout(m); end.setGravity(Gravity.CENTER); end.setPaddingRelative(0, K.dp(10), 0, 0);
        end.addView(K.pill(m, T.t("⎘ Copy"), false, new View.OnClickListener() { public void onClick(View v) { K.copy(txt); } }));
        end.addView(K.pill(m, T.t("↗ Share"), false, new View.OnClickListener() { public void onClick(View v) { Share.text(m, txt + "\n\nbiblecorner.com"); } }));   // 4.5
        end.addView(K.pill(m, T.t("← All prayers"), false, new View.OnClickListener() { public void onClick(View v) { draw(); } }));
        box.addView(end);
    }

    EditText field(LinearLayout into, String label, String value, int type) {
        into.addView(K.text(m, label, 14, K.brand(), true));
        EditText e = new EditText(m); e.setText(value); e.setInputType(type); e.setTextColor(K.fg());
        into.addView(e); return e;
    }

    void ask() {
        JSONObject me = K.kvJson("pray_me") instanceof JSONObject ? (JSONObject) K.kvJson("pray_me") : new JSONObject();
        LinearLayout c = K.cardIn(m, box);
        c.addView(K.text(m, T.t("Share a prayer request"), 19, K.brand(), true));
        c.addView(K.para(m, T.t("Your prayer matters. Your name and email stay private: only the prayer is shown, after review."), 14, K.dim()));
        final EditText name = field(c, "Your name", me.optString("name"), InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_VARIATION_PERSON_NAME | InputType.TYPE_TEXT_FLAG_CAP_WORDS);
        final EditText email = field(c, "Email (optional)", me.optString("email"), InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_VARIATION_EMAIL_ADDRESS);
        final EditText req = field(c, T.t("Your prayer request"), "", InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_FLAG_MULTI_LINE | InputType.TYPE_TEXT_FLAG_CAP_SENTENCES);
        req.setMinLines(4); req.setGravity(Gravity.TOP | Gravity.START);
        final CheckBox cb = new CheckBox(m); cb.setText(T.t("Email me when someone replies")); cb.setChecked(true); cb.setTextColor(K.fg()); c.addView(cb);
        final TextView msg = K.text(m, "", 14, K.dim(), false);
        c.addView(K.pill(m, T.t("🙏 Send my request"), true, new View.OnClickListener() { public void onClick(View v) {
            String n = name.getText().toString().trim(), t = req.getText().toString().trim();
            if (t.length() > 6000) t = t.substring(0, 6000);
            if (n.isEmpty() || t.isEmpty()) { msg.setText(T.t("We could not receive your request. Please check every field and try again.")); return; }
            try {
                Db.get().setKv("pray_me", new JSONObject().put("name", n).put("email", email.getText().toString().trim()).toString());
                enqueue(new JSONObject().put("kind", "request").put("data", new JSONObject().put("name", n).put("email", email.getText().toString().trim()).put("request", t).put("reply_notifications", cb.isChecked() ? "1" : "")));
            } catch (Throwable x) {}
            req.setText("");
            send(msg, T.t("Thank you. Your prayer request was received. It will appear on the prayer board after review."), T.t("We could not receive your request. Please check every field and try again."));
        } }));
        c.addView(msg);
        pending();
    }

    void board(JSONObject d) {
        final JSONObject prayed = K.kvJson("prayed") instanceof JSONObject ? (JSONObject) K.kvJson("prayed") : new JSONObject();
        JSONArray b = d.optJSONArray("board");
        if (b == null || b.length() == 0) { box.addView(K.text(m, T.t("No shared prayers yet."), 15, K.dim(), false)); return; }
        TextView hint = K.text(m, T.t("Pray for one another. Tap 🙏 when you have prayed."), 14, K.dim(), false); hint.setPaddingRelative(0, K.dp(6), 0, K.dp(4)); box.addView(hint);
        for (int i = 0; i < b.length(); i++) {
            final JSONObject it = b.optJSONObject(i);
            final LinearLayout c = K.cardIn(m, box);
            LinearLayout top = new LinearLayout(m);
            top.addView(K.text(m, it.optString("label"), 15, K.brand(), true), new LinearLayout.LayoutParams(0, -2, 1));
            top.addView(K.text(m, it.optString("meta"), 12.5f, K.dim(), false));
            c.addView(top);
            JSONArray tx = it.optJSONArray("text");
            for (int j = 0; tx != null && j < tx.length(); j++) c.addView(K.para(m, tx.optString(j), 16, K.fg()));
            JSONArray rs = it.optJSONArray("replies");
            for (int j = 0; rs != null && j < rs.length(); j++) {
                JSONObject r = rs.optJSONObject(j);
                LinearLayout rb = new LinearLayout(m); rb.setOrientation(LinearLayout.VERTICAL); rb.setPaddingRelative(K.dp(12), K.dp(6), K.dp(8), K.dp(6));
                rb.setBackground(K.round(K.dark() ? 0xff2d2433 : 0xfff6f0f8, 10));
                rb.addView(K.text(m, r.optString("name"), 14, K.fg(), true)); rb.addView(K.para(m, r.optString("text"), 15, K.fg()));
                LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(-1, -2); K.margins(lp, K.dp(10), K.dp(4), 0, K.dp(4)); c.addView(rb, lp);
            }
            LinearLayout row = new LinearLayout(m); row.setPaddingRelative(0, K.dp(6), 0, 0);
            final String key = it.optString("key");
            final Button pb = K.pill(m, (prayed.has(key) ? "✓ " : "🙏 ") + "I prayed", prayed.has(key), null);
            pb.setOnClickListener(new View.OnClickListener() { public void onClick(View v) {
                try { if (prayed.has(key)) prayed.remove(key); else prayed.put(key, System.currentTimeMillis() / 1000); Db.get().setKv("prayed", prayed.toString()); } catch (Throwable t) {}
                pb.setText((prayed.has(key) ? "✓ " : "🙏 ") + T.t("I prayed"));
            } });
            row.addView(pb);
            if (it.optJSONObject("form") != null) row.addView(K.pill(m, "💬 Reply", false, new View.OnClickListener() { public void onClick(View v) { reply(c, it); v.setEnabled(false); } }));
            c.addView(row);
        }
        pending();
    }

    void reply(LinearLayout c, final JSONObject it) {
        JSONObject me0 = K.kvJson("pray_me") instanceof JSONObject ? (JSONObject) K.kvJson("pray_me") : new JSONObject();
        final JSONObject me = me0;
        final EditText name = field(c, "Your name", me.optString("name"), InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_FLAG_CAP_WORDS);
        final EditText text = field(c, T.t("Your reply"), "", InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_FLAG_MULTI_LINE | InputType.TYPE_TEXT_FLAG_CAP_SENTENCES);
        text.setMinLines(3); text.setGravity(Gravity.TOP | Gravity.START);
        final TextView msg = K.text(m, "", 14, K.dim(), false);
        c.addView(K.pill(m, T.t("Send"), true, new View.OnClickListener() { public void onClick(View v) {
            String n = name.getText().toString().trim(), t = text.getText().toString().trim();
            if (t.length() > 3000) t = t.substring(0, 3000);
            if (n.isEmpty() || t.isEmpty()) return;
            try {
                JSONObject f = it.getJSONObject("form");
                enqueue(new JSONObject().put("kind", "reply").put("data", new JSONObject().put("prayer_id", f.optString("prayer_id")).put("legacy", f.optString("legacy", "0"))
                    .put("reply_name", n).put("reply_email", me.optString("email")).put("reply_text", t)));
            } catch (Throwable x) {}
            text.setText("");
            send(msg, T.t("Thank you. Your reply is awaiting review."), T.t("Your reply could not be saved. Check the fields and try again."));
        } }));
        c.addView(msg);
        text.requestFocus();
    }
}
