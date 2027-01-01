/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.annotation.SuppressLint;
import android.app.Activity;
import android.content.SharedPreferences;
import android.webkit.JavascriptInterface;
import android.webkit.WebView;

/** 4.81 · only once after the update, and never shown: the trophies, the best scores, the saved games and what was written
    in the Daily Helps were kept by the phone's web storage before; they are moved into the app, so that nothing is lost.
    Nothing is fetched from the internet for it. On a phone that never had an older version this does nothing. */
final class Old {
    static boolean busy;
    @SuppressLint({"SetJavaScriptEnabled", "AddJavascriptInterface"})
    static void move(final Activity a) {
        final SharedPreferences p = Play.kept(a); if (busy || p.getBoolean("moved", false)) return;
        java.io.File f = new java.io.File(a.getApplicationInfo().dataDir, "app_webview"); if (!f.exists()) { p.edit().putBoolean("moved", true).apply(); return; }
        busy = true;
        try {
            final WebView w = new WebView(a.getApplicationContext()); w.getSettings().setJavaScriptEnabled(true); w.getSettings().setDomStorageEnabled(true); w.getSettings().setBlockNetworkLoads(true);
            w.addJavascriptInterface(new Object() { @JavascriptInterface public void take(final String s) { K.ui.post(new Runnable() { public void run() {
                try { kg.Old.take(s, "", new kg.Keep() { public String get(String k) { return p.getString(k, ""); } public void set(String k, String v) { p.edit().putString(k, v).apply(); } }); p.edit().putBoolean("moved", true).commit(); } catch (Throwable t) {}
                busy = false; try { w.destroy(); } catch (Throwable t) {}
                if (a instanceof PlayActivity && !a.isFinishing() && ((PlayActivity) a).play.app != null) { PlayActivity q = (PlayActivity) a; if (q.play.app.game != null) q.play.app.start(); }
            } }); } }, "KJTOld");
            w.loadDataWithBaseURL(Net.site() + "/kjt-old", "<script>var o={};try{for(var i=0;i<localStorage.length;i++){var k=localStorage.key(i);if(/^kjt_(games_|daily_helps_v1)/.test(k))o[k]=localStorage.getItem(k)}}catch(e){}KJTOld.take(JSON.stringify(o))</script>", "text/html", "UTF-8", null);
        } catch (Throwable t) { busy = false; }
    }
}
