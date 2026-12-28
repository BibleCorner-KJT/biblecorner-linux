/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.annotation.SuppressLint;
import android.app.Activity;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.view.View;
import android.view.Window;
import android.webkit.WebChromeClient;
import android.webkit.WebResourceRequest;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;

/** 4.3 · a Good Fun game, full screen: the website's own game engine (the same games as on the website and in the
    Linux app), shown alone, without the website around it. Opened once with the internet, the games are kept on the
    phone and play without it. Links that leave the games open in the phone's browser. */
public class GameActivity extends Activity {
    WebView web;
    static volatile GameActivity cur;
    boolean one, whole;   // one game (not the list of games); the whole screen (games, not the Daily Helps)

    /** 4.66: a game has the whole screen: no bar above, no buttons below (they come with a swipe from the edge) */
    void full() {
        if (!whole) return;
        try {
            Window w = getWindow();
            if (android.os.Build.VERSION.SDK_INT >= 28) { android.view.WindowManager.LayoutParams p = w.getAttributes(); p.layoutInDisplayCutoutMode = android.view.WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES; w.setAttributes(p); }
            if (android.os.Build.VERSION.SDK_INT >= 30) {
                w.setDecorFitsSystemWindows(false);
                android.view.WindowInsetsController c = w.getInsetsController();
                if (c != null) { c.setSystemBarsBehavior(android.view.WindowInsetsController.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE); c.hide(android.view.WindowInsets.Type.systemBars()); }
            } else w.getDecorView().setSystemUiVisibility(View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY | View.SYSTEM_UI_FLAG_FULLSCREEN | View.SYSTEM_UI_FLAG_HIDE_NAVIGATION | View.SYSTEM_UI_FLAG_LAYOUT_STABLE | View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN | View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION);
        } catch (Throwable t) {}
    }
    void kind(Uri u) {
        String s = u == null ? "" : u.toString(); whole = !s.contains(TOOLS);
        one = u != null && u.getFragment() != null && u.getFragment().startsWith("play-"); full();
    }
    @Override public void onWindowFocusChanged(boolean f) { super.onWindowFocusChanged(f); if (f) full(); }

    static void open(Activity from, String url) {
        Uri u = Uri.parse(url);
        Uri.Builder b = u.buildUpon();
        if (u.getQueryParameter("kjt_embed") == null) b.appendQueryParameter("kjt_embed", "1");
        if (u.getQueryParameter("kjt_app") == null) b.appendQueryParameter("kjt_app", "1");
        String l = K.lang(); if (!l.equals("en") && u.getQueryParameter("lang") == null) b.appendQueryParameter("lang", l);
        Intent i = new Intent(from, GameActivity.class); i.setData(b.build()); from.startActivity(i);
    }

    /** 4.8: the Daily Helps (My Agenda, prayer rope, rule of prayer, names, thanks, fasting): kept inside the app */
    static void tools(Activity from, String only) {
        String u = Net.site() + TOOLS + "tools.html?lang=" + K.lang() + (only == null || only.isEmpty() ? "" : "&only=" + only);
        Intent i = new Intent(from, GameActivity.class); i.setData(Uri.parse(u)); from.startActivity(i);
    }
    static final String TOOLS = "/wp-content/plugins/kjt-local-bible/assets/tools/";

    /** 4.8: a file of the Daily Helps from inside the app (also asked by the website's offline helper, which some
        pages of the games register) */
    static android.webkit.WebResourceResponse toolsFile(android.content.Context c, WebResourceRequest r) {
        try {
            String path = r.getUrl().getPath() == null ? "" : r.getUrl().getPath();
            int at = path.indexOf(TOOLS); if (at < 0) return null;
            String name = path.substring(at + TOOLS.length()); if (name.isEmpty() || name.contains("/") || name.contains("..")) name = "tools.html";
            String mime = name.endsWith(".js") ? "application/javascript" : name.endsWith(".css") ? "text/css" : "text/html";
            return new android.webkit.WebResourceResponse(mime, "UTF-8", c.getAssets().open("tools/" + name));
        } catch (Throwable t) { return null; }
    }

    /** what the Daily Helps can ask the app */
    /** 4.26: the bridge answers only while a page of Bible Corner's own website is shown */
    static volatile boolean ours;
    static boolean ourUrl(String url) {
        try { Uri u = Uri.parse(url); String h = u.getHost() == null ? "" : u.getHost().toLowerCase(java.util.Locale.ROOT);
            String site = ""; try { site = Uri.parse(Net.site()).getHost(); } catch (Throwable t) {}
            return "https".equals(u.getScheme()) && (h.equals(site) || h.equals("biblecorner.com") || h.endsWith(".biblecorner.com") || h.equals("knowingjesus.today") || h.endsWith(".knowingjesus.today")); }
        catch (Throwable t) { return false; }
    }
    public static class Bridge {
        /** 4.66: "All games" in a game opened from the app's own list goes back to that list */
        @android.webkit.JavascriptInterface public void game(String what) {
            final GameActivity a = cur; if (!ours || a == null || !"close".equals(what)) return;
            a.runOnUiThread(new Runnable() { public void run() { if (a.one && !a.isFinishing()) a.finish(); } });
        }
        /** 4.9: the Church's days from a given day (for the month and year views) */
        @android.webkit.JavascriptInterface public String days(String lang, String from, int n) { if (!ours) return "[]"; try { return Pack.daysJson(lang == null || lang.length() != 2 ? K.lang() : lang, from, Math.max(1, Math.min(400, n))); } catch (Throwable t) { return "[]"; } }
        /** 4.9: My Agenda's coming reminders, set with the phone's alarm clock */
        @android.webkit.JavascriptInterface public void reminders(String json) { if (ours && json != null && json.length() < 200000) AgendaAlarm.set(K.app, json); }
        @android.webkit.JavascriptInterface public String today(String lang) { if (!ours) return "[]"; try { return Pack.daysJson(lang == null || lang.length() != 2 ? K.lang() : lang); } catch (Throwable t) { return "[]"; } }
    }

    static String game(String id) { return Net.site() + "/fun-and-games/" + (id == null || id.isEmpty() ? "" : "#play-" + id); }

    @Override protected void attachBaseContext(android.content.Context c) { super.attachBaseContext(c); T.screen(this, c); }   // 4.48

    @SuppressLint("SetJavaScriptEnabled")
    @Override protected void onCreate(Bundle s) {
        K.init(this);
        setTheme(K.dark() ? android.R.style.Theme_Material_NoActionBar : android.R.style.Theme_Material_Light_NoActionBar);
        super.onCreate(s);
        Window w = getWindow(); w.setStatusBarColor(0xff3e093f);
        web = new WebView(this);
        WebSettings ws = web.getSettings();
        ws.setJavaScriptEnabled(true); ws.setDomStorageEnabled(true); ws.setDatabaseEnabled(true); ws.setMediaPlaybackRequiresUserGesture(false);
        ws.setUserAgentString(ws.getUserAgentString() + " BibleCornerApp/" + Main.VER);
        web.setBackgroundColor(K.bg());
        web.setWebChromeClient(new WebChromeClient());
        web.addJavascriptInterface(new Bridge(), "KJTApp");
        try {
            final android.content.Context app = getApplicationContext();
            android.webkit.ServiceWorkerController.getInstance().setServiceWorkerClient(new android.webkit.ServiceWorkerClient() {
                @Override public android.webkit.WebResourceResponse shouldInterceptRequest(WebResourceRequest r) { return toolsFile(app, r); }
            });
        } catch (Throwable t) {}   // 4.8: the Church's days for the Daily Helps
        web.setWebViewClient(new WebViewClient() {
            @Override public boolean shouldOverrideUrlLoading(WebView v, WebResourceRequest r) {
                Uri u = r.getUrl(); String h = u.getHost() == null ? "" : u.getHost(), p = u.getPath() == null ? "" : u.getPath();
                if ((h.endsWith("biblecorner.com") || h.endsWith("knowingjesus.today")) && p.startsWith("/fun-and-games")) return false;
                String sc = u.getScheme() == null ? "" : u.getScheme();
                if (sc.startsWith("http")) { if (h.endsWith("biblecorner.com") || h.endsWith("knowingjesus.today")) { Intent i = new Intent(GameActivity.this, Main.class); i.setAction(Intent.ACTION_VIEW); i.setData(u); startActivity(i); } else PageActivity.open(GameActivity.this, u.toString()); return true; }   // 4.4: inside the app
                try { startActivity(new Intent(Intent.ACTION_VIEW, u)); } catch (Throwable t) {}
                return true;
            }
            /** 4.7: without the internet the games come from the pack inside the app */
            @Override public android.webkit.WebResourceResponse shouldInterceptRequest(WebView v, WebResourceRequest r) {
                android.webkit.WebResourceResponse tr = toolsFile(GameActivity.this, r); if (tr != null) return tr;   // 4.8
                if (Net.online()) return null;
                try {
                    Uri u = r.getUrl(); String h = u.getHost() == null ? "" : u.getHost(), p = u.getPath() == null ? "" : u.getPath();
                    if (!h.endsWith("biblecorner.com") && !h.endsWith("knowingjesus.today")) return null;
                    String file = null, mime = "text/html";
                    if (r.isForMainFrame() && p.startsWith("/fun-and-games")) file = "games/page.html";
                    else {
                        org.json.JSONObject f = Pack.games().optJSONObject("files");
                        String key = u.toString(); if (f != null && !f.has(key)) { String noQ = key.split("\\?")[0]; java.util.Iterator<String> it = f.keys(); while (it.hasNext()) { String k = it.next(); if (k.split("\\?")[0].equals(noQ)) { key = k; break; } } }
                        if (f != null && f.has(key)) file = "games/f/" + f.getString(key);
                        String ext = p.contains(".") ? p.substring(p.lastIndexOf('.') + 1).toLowerCase(java.util.Locale.ROOT) : "";
                        String mm = android.webkit.MimeTypeMap.getSingleton().getMimeTypeFromExtension(ext);
                        mime = ext.equals("js") ? "application/javascript" : ext.equals("css") ? "text/css" : ext.equals("svg") ? "image/svg+xml" : ext.equals("json") ? "application/json" : mm != null ? mm : "application/octet-stream";
                    }
                    if (file == null) return null;
                    java.io.InputStream in = getAssets().open(Pack.DIR + file);
                    return new android.webkit.WebResourceResponse(mime, mime.startsWith("text") || mime.contains("javascript") || mime.contains("json") ? "UTF-8" : null, in);
                } catch (Throwable t) { return null; }
            }
            @Override public void onPageStarted(WebView v, String url, android.graphics.Bitmap f) { ours = url != null && ourUrl(url); }
            @Override public void doUpdateVisitedHistory(WebView v, String url, boolean re) { ours = url != null && ourUrl(url); }
            @Override public void onPageFinished(WebView v, String url) {
                v.evaluateJavascript(K.crossJs(GameActivity.this), null);   // 4.29: every ☦ on the page drawn right
                if (url != null && url.contains(TOOLS)) return;   // 4.8: the Daily Helps need no offline helper
                // the website's offline helper, so the games are kept on the phone
                v.evaluateJavascript("try{if('serviceWorker' in navigator)navigator.serviceWorker.register('/read/?kjtb_sw=1',{scope:'/',updateViaCache:'none'}).catch(function(){})}catch(e){}", null);
            }
        });
        setContentView(web); cur = this;
        // 4.66: the keyboard still pushes the page up when the game has the whole screen; the camera's cut-out stays free
        web.setOnApplyWindowInsetsListener(new View.OnApplyWindowInsetsListener() { public android.view.WindowInsets onApplyWindowInsets(View v, android.view.WindowInsets i) {
            if (whole && android.os.Build.VERSION.SDK_INT >= 30) { android.graphics.Insets k = i.getInsets(android.view.WindowInsets.Type.ime()), c = i.getInsets(android.view.WindowInsets.Type.displayCutout());
                ((android.view.ViewGroup.MarginLayoutParams) v.getLayoutParams()).setMargins(c.left, c.top, c.right, Math.max(k.bottom, c.bottom)); v.requestLayout(); }
            return v.onApplyWindowInsets(i); } });
        Uri u = getIntent().getData(); kind(u);
        web.loadUrl(u != null && ourUrl(u.toString()) ? u.toString() : game(""));   // 4.26: only our own pages here
    }

    @Override protected void onNewIntent(Intent i) { super.onNewIntent(i); if (i.getData() != null && ourUrl(i.getData().toString())) { kind(i.getData()); web.loadUrl(i.getData().toString()); } }

    @Override public void onBackPressed() { if (web.canGoBack()) web.goBack(); else finish(); }

    @Override protected void onPause() { super.onPause(); web.onPause(); }
    @Override protected void onResume() { super.onResume(); web.onResume(); cur = this; full(); }
    @Override protected void onDestroy() { if (cur == this) cur = null; if (web != null) { web.stopLoading(); web.destroy(); } super.onDestroy(); }
}
