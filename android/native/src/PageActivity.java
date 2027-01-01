/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.app.Activity;
import android.content.Intent;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Typeface;
import android.graphics.drawable.BitmapDrawable;
import android.graphics.drawable.Drawable;
import android.graphics.drawable.LevelListDrawable;
import android.net.Uri;
import android.os.Bundle;
import android.text.Html;
import android.text.SpannableStringBuilder;
import android.text.TextUtils;
import android.text.method.LinkMovementMethod;
import android.text.style.ClickableSpan;
import android.text.style.URLSpan;
import android.view.Gravity;
import android.view.View;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.ScrollView;
import android.widget.TextView;

import org.json.JSONArray;
import org.json.JSONObject;

/** 4.4 · a page, inside the app: an article or page of the website is read in the app's own reader (from the website's
    content, without its menus); any other web page opens in the phone's browser. */
public class PageActivity extends Activity {
    FrameLayout body; TextView title; String url;

    static void open(Activity from, String url) { if (!ours(Uri.parse(url))) { web(from, url); return; } Intent i = new Intent(from, PageActivity.class); i.setData(Uri.parse(url)); from.startActivity(i); }

    /** another website opens in the phone's own browser (4.81: no web page is shown inside the app) */
    static void web(Activity from, String url) { try { Intent i = new Intent(Intent.ACTION_VIEW, Uri.parse(url)); i.setSelector(new Intent(Intent.ACTION_VIEW, Uri.parse("http:")).addCategory(Intent.CATEGORY_BROWSABLE)); from.startActivity(i); /* the browser itself, never this app again */ } catch (Throwable t) { K.toast("No browser was found on this phone"); } }

    static boolean ours(Uri u) { String h = u.getHost() == null ? "" : u.getHost(); return h.endsWith("biblecorner.com") || h.endsWith("knowingjesus.today"); }

    @Override protected void attachBaseContext(android.content.Context c) { super.attachBaseContext(c); T.screen(this, c); }   // 4.48

    @Override protected void onCreate(Bundle s) {
        K.init(this);
        setTheme(K.dark() ? android.R.style.Theme_Material_NoActionBar : android.R.style.Theme_Material_Light_NoActionBar);
        super.onCreate(s);
        getWindow().setStatusBarColor(0xff3e093f);
        LinearLayout root = new LinearLayout(this); root.setOrientation(LinearLayout.VERTICAL); root.setBackgroundColor(K.bg()); T.direction(root);
        LinearLayout bar = new LinearLayout(this); bar.setGravity(Gravity.CENTER_VERTICAL); bar.setBackgroundColor(0xff3e093f); bar.setPaddingRelative(K.dp(4), 0, K.dp(4), 0);
        TextView close = K.text(this, "✕", 20, 0xffffffff, true); close.setPaddingRelative(K.dp(12), 0, K.dp(12), 0); close.setGravity(Gravity.CENTER); close.setContentDescription(T.t("Close"));
        close.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { finish(); } });
        bar.addView(close, new LinearLayout.LayoutParams(-2, K.dp(56)));
        title = K.text(this, "", 17, 0xffffffff, true); title.setSingleLine(true); title.setEllipsize(TextUtils.TruncateAt.END); bar.addView(title, new LinearLayout.LayoutParams(0, -2, 1));
        TextView out = K.text(this, "⤴", 22, 0xfff3c548, true); out.setPaddingRelative(K.dp(12), 0, K.dp(12), 0); out.setGravity(Gravity.CENTER); out.setContentDescription(T.t("Open in the browser"));
        out.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { web(PageActivity.this, url); } });
        bar.addView(out, new LinearLayout.LayoutParams(-2, K.dp(56)));
        root.addView(bar);
        body = new FrameLayout(this); root.addView(body, new LinearLayout.LayoutParams(-1, 0, 1));
        setContentView(root);
        url = getIntent().getData() != null ? getIntent().getData().toString() : Net.site();
        Uri u = Uri.parse(url);
        if (ours(u)) article(u); else webPage(url);
    }

    void spinner() { body.removeAllViews(); ProgressBar p = new ProgressBar(this); body.addView(p, new FrameLayout.LayoutParams(K.dp(48), K.dp(48), Gravity.CENTER)); }

    /** the website's article or page, from its content (no menus around it) */
    void article(final Uri u) {
        spinner();
        String path = u.getPath() == null ? "" : u.getPath().replaceAll("/+$", "");
        final String slug = path.contains("/") ? path.substring(path.lastIndexOf('/') + 1) : path;
        if (slug.isEmpty()) { webPage(u.toString()); return; }
        K.bg(new K.Work<JSONObject>() { public JSONObject run() throws Exception {
            String base = u.getScheme() + "://" + u.getHost() + "/wp-json/wp/v2/";
            for (String kind : new String[]{"posts", "pages"}) {
                JSONArray a = new JSONArray(new String(Net.get(base + kind + "?slug=" + Uri.encode(slug) + "&_fields=title,content,link,date", null, 30000, true), "UTF-8"));
                if (a.length() > 0) return a.getJSONObject(0);
            }
            return null;
        } }, new K.Done<JSONObject>() { public void done(JSONObject j, Throwable e) {
            String html = j == null || j.optJSONObject("content") == null ? "" : j.optJSONObject("content").optString("rendered");
            if (html.trim().length() < 40 || html.contains("<script") || html.contains("[kjt")) { webPage(u.toString()); return; }   // a page made by code: shown as it is
            show(Html.fromHtml(j.optJSONObject("title").optString("rendered"), Html.FROM_HTML_MODE_COMPACT).toString(), html, j.optString("date"));
        } });
    }

    void show(String head, String html, String date) {
        title.setText(head);
        body.removeAllViews();
        ScrollView sv = new ScrollView(this); LinearLayout box = new LinearLayout(this); box.setOrientation(LinearLayout.VERTICAL); box.setPaddingRelative(K.dp(18), K.dp(16), K.dp(18), K.dp(50));
        TextView h = K.text(this, head, 24, K.brand(), true); h.setTypeface(K.read(K.arabic(head), true)); box.addView(h);
        if (date.length() >= 10) box.addView(K.text(this, date.substring(0, 10), 13, K.dim(), false));
        final TextView t = new TextView(this); t.setTextColor(K.fg()); t.setTextSize(18); t.setLineSpacing(K.dp(3), K.arabic(head) ? 1.3f : 1.14f); t.setTextIsSelectable(true); t.setPaddingRelative(0, K.dp(12), 0, 0);
        t.setLinkTextColor(K.accent());
        Html.ImageGetter ig = new Html.ImageGetter() { public Drawable getDrawable(final String src) {
            final LevelListDrawable d = new LevelListDrawable(); d.setBounds(0, 0, 1, 1);
            K.bg(new K.Work<Bitmap>() { public Bitmap run() throws Exception { byte[] b = Net.get(src.startsWith("http") ? src : Net.site() + src, null, 30000, true); return BitmapFactory.decodeByteArray(b, 0, b.length); } },
                new K.Done<Bitmap>() { public void done(Bitmap bm, Throwable e) {
                    if (bm == null) return;
                    int w = t.getWidth() - t.getPaddingLeft() - t.getPaddingRight(); if (w <= 0) w = getResources().getDisplayMetrics().widthPixels - K.dp(36);
                    int bw = Math.min(w, bm.getWidth() * 2), bh = bm.getHeight() * bw / Math.max(1, bm.getWidth());
                    d.addLevel(1, 1, new BitmapDrawable(getResources(), bm)); d.setBounds(0, 0, bw, bh); d.setLevel(1);
                    t.setText(t.getText());
                } });
            return d;
        } };
        SpannableStringBuilder sp = new SpannableStringBuilder(Html.fromHtml(html, Html.FROM_HTML_MODE_COMPACT, ig, null));
        for (URLSpan us : sp.getSpans(0, sp.length(), URLSpan.class)) {
            final String href = us.getURL(); int a = sp.getSpanStart(us), z = sp.getSpanEnd(us); sp.removeSpan(us);
            sp.setSpan(new ClickableSpan() { public void onClick(View w) { link(href); } }, a, z, 0);
        }
        t.setText(K.cx(sp)); t.setMovementMethod(LinkMovementMethod.getInstance());
        box.addView(t);
        sv.addView(box); body.addView(sv);
    }

    /** a link in the page: our own places in the app's own screens, other pages here */
    void link(String href) {
        Uri u = Uri.parse(href.startsWith("http") || href.startsWith("mailto:") || href.startsWith("tel:") ? href : Net.site() + (href.startsWith("/") ? "" : "/") + href);
        String sc = u.getScheme() == null ? "" : u.getScheme();
        if (!sc.startsWith("http")) { try { startActivity(new Intent(Intent.ACTION_VIEW, u)); } catch (Throwable t) {} return; }
        if (ours(u)) { Intent i = new Intent(this, Main.class); i.setAction(Intent.ACTION_VIEW); i.setData(u); startActivity(i); return; }
        open(this, u.toString());
    }

    void webPage(String u) { web(this, u); finish(); }
}
