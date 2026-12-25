/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.annotation.SuppressLint;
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
import android.webkit.WebResourceRequest;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.ScrollView;
import android.widget.TextView;

import org.json.JSONArray;
import org.json.JSONObject;

/** 4.4 · a page, inside the app: an article or page of the website is read in the app's own reader (from the website's
    content, without its menus); any other web page opens here too, with "Open in the browser" if you want it. */
public class PageActivity extends Activity {
    FrameLayout body; TextView title; WebView web; String url;

    /** 4.27: the Living Atlas of the Levant, kept inside the app (works with no internet) */
    static final String ATLAS = "file:///android_asset/atlas/levant-atlas.html";
    /** 4.37: The alphabet of the Bible lands (the website's section, with "write your name"), kept inside the app too */
    static final String ALPHABET = "file:///android_asset/alphabet/alphabet.html";
    /** 4.43: Measures and money in the Bible (History & Meaning), and How big? How long? How heavy? for children */
    static final String MEASURES = "file:///android_asset/measures/measures.html";
    static final String MEASURES_KIDS = "file:///android_asset/measures/measures.html#kids=1";
    static boolean local(String u) { return ATLAS.equals(u) || ALPHABET.equals(u) || (u != null && u.startsWith(MEASURES)); }

    static void open(Activity from, String url) { Intent i = new Intent(from, PageActivity.class); i.setData(Uri.parse(url)); from.startActivity(i); }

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
        out.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { try { startActivity(new Intent(Intent.ACTION_VIEW, Uri.parse(web != null && web.getUrl() != null ? web.getUrl() : url))); } catch (Throwable t) {} } });
        bar.addView(out, new LinearLayout.LayoutParams(-2, K.dp(56)));
        root.addView(bar);
        body = new FrameLayout(this); root.addView(body, new LinearLayout.LayoutParams(-1, 0, 1));
        setContentView(root);
        url = getIntent().getData() != null ? getIntent().getData().toString() : Net.site();
        if (url.equals(ATLAS)) { out.setVisibility(View.GONE); title.setText(T.t("Living Atlas")); webPage(url); return; }
        if (url.equals(ALPHABET)) { out.setVisibility(View.GONE); title.setText(T.t("The alphabet of the Bible lands")); webPage(url); return; }
        if (url.startsWith(MEASURES)) { out.setVisibility(View.GONE); title.setText(T.t(url.contains("kids=1") ? "How big? How long? How heavy?" : "Measures and money in the Bible")); webPage(url); return; }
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

    @SuppressLint("SetJavaScriptEnabled")
    void webPage(String u) {
        body.removeAllViews();
        web = new WebView(this);
        WebSettings ws = web.getSettings(); ws.setJavaScriptEnabled(true); ws.setDomStorageEnabled(true);
        web.setWebViewClient(new WebViewClient() {
            @Override public boolean shouldOverrideUrlLoading(WebView v, WebResourceRequest r) {
                Uri x = r.getUrl(); String sc = x.getScheme() == null ? "" : x.getScheme();
                if (!sc.startsWith("http")) { try { startActivity(new Intent(Intent.ACTION_VIEW, x)); } catch (Throwable t) {} return true; }
                if (local(url)) { try { startActivity(new Intent(Intent.ACTION_VIEW, x)); } catch (Throwable t) {} return true; }
                return false;
            }
            @Override public void onPageFinished(WebView v, String s) { v.evaluateJavascript(K.crossJs(PageActivity.this), null); if (v.getTitle() != null && !local(url)) title.setText(v.getTitle()); }
        });
        body.addView(web);
        if (!local(u)) title.setText(Uri.parse(u).getHost());
        web.loadUrl(local(u) ? u + "#lang=" + K.lang() + (K.dark() ? "&dark=1" : "") : u);
    }

    @Override public void onBackPressed() { if (web != null && web.canGoBack()) web.goBack(); else finish(); }
    @Override protected void onDestroy() { if (web != null) { web.stopLoading(); web.destroy(); } super.onDestroy(); }
}
