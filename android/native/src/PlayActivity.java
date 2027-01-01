/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.app.Activity;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.view.Gravity;
import android.view.View;
import android.view.Window;
import android.view.WindowInsets;
import android.view.WindowInsetsController;
import android.view.WindowManager;
import android.widget.LinearLayout;
import android.widget.TextView;

/** 4.81 · a game (on the whole screen), or a page drawn by the app: the Daily Helps, the Living Atlas, the alphabet, the measures */
public class PlayActivity extends Activity implements Play.Host {
    Play play; String id; boolean game;
    static final String[][] PAGES = {{"helps", "Daily Helps"}, {"atlas", "Living Atlas"}, {"alphabet", "The alphabet of the Bible lands"}, {"measures", "Measures and money in the Bible"}, {"measures-kids", "How big? How long? How heavy?"}};

    static void open(Activity from, String id, String arg) { from.startActivity(new Intent(from, PlayActivity.class).setData(Uri.parse("kjt-play://" + id + "/" + Uri.encode(arg == null ? "" : arg)))); }
    /** an address of the website's games (a friend's invitation): the same game here */
    static void link(Activity from, Uri u) {
        String f = u.getFragment() == null ? "" : u.getFragment(), g = f.startsWith("play-") ? f.substring(5) : "", j = u.getQueryParameter("kg_join"); if (!g.matches("[a-z0-9]+")) { if (from instanceof Main) ((Main) from).show("fun", true); return; }
        if (g.equals("measures")) { open(from, "measures-kids", ""); return; }
        Intent i = new Intent(from, PlayActivity.class).setData(Uri.parse("kjt-play://" + g + "/")); if (j != null && j.matches("[A-Za-z0-9]{6,8}")) i.putExtra("join", j); from.startActivity(i);
    }
    static String title(String id) { for (String[] p : PAGES) if (p[0].equals(id)) return p[1]; return null; }

    @Override protected void attachBaseContext(android.content.Context c) { super.attachBaseContext(c); T.screen(this, c); }

    @Override protected void onCreate(Bundle s) {
        K.init(this); setTheme(K.dark() ? android.R.style.Theme_Material_NoActionBar : android.R.style.Theme_Material_Light_NoActionBar); super.onCreate(s); getWindow().setStatusBarColor(0xff3e093f);
        Uri u = getIntent().getData(); id = u == null || u.getHost() == null ? "helps" : u.getHost(); String arg = u == null || u.getLastPathSegment() == null ? "" : u.getLastPathSegment(), t = title(id); game = t == null;
        Old.move(this); play = new Play(this, this); if (getIntent().getStringExtra("join") != null) play.join = getIntent().getStringExtra("join");
        if (game) { setContentView(play); setVolumeControlStream(android.media.AudioManager.STREAM_MUSIC); getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON); full(); }
        else {
            LinearLayout root = new LinearLayout(this); root.setOrientation(LinearLayout.VERTICAL); root.setBackgroundColor(K.bg()); T.direction(root);
            LinearLayout bar = new LinearLayout(this); bar.setGravity(Gravity.CENTER_VERTICAL); bar.setBackgroundColor(0xff3e093f); bar.setPaddingRelative(K.dp(4), 0, K.dp(12), 0);
            TextView close = K.text(this, T.rtl() ? "→" : "←", 22, 0xffffffff, true); close.setPaddingRelative(K.dp(14), 0, K.dp(14), 0); close.setGravity(Gravity.CENTER); close.setContentDescription(T.t("Back")); close.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { onBackPressed(); } });
            bar.addView(close, new LinearLayout.LayoutParams(-2, K.dp(56))); TextView h = K.text(this, T.t(t), 17, 0xffffffff, true); h.setSingleLine(true); h.setEllipsize(android.text.TextUtils.TruncateAt.END); bar.addView(h, new LinearLayout.LayoutParams(0, -2, 1));
            root.addView(bar); root.addView(play, new LinearLayout.LayoutParams(-1, 0, 1)); setContentView(root);
        }
        play.setOnApplyWindowInsetsListener(new View.OnApplyWindowInsetsListener() { public WindowInsets onApplyWindowInsets(View v, WindowInsets i) {
            if (game && android.os.Build.VERSION.SDK_INT >= 28) { android.view.DisplayCutout c = i.getDisplayCutout(); play.it = c == null ? 0 : c.getSafeInsetTop(); play.ib = c == null ? 0 : c.getSafeInsetBottom(); play.setPadding(0, 0, 0, 0); play.fit(); } return i; } });
        boolean ok = false; try { ok = play.open(id, arg); } catch (Throwable e) { android.util.Log.e("KJT", "open " + id, e); android.widget.Toast.makeText(this, Play.word("Something went wrong loading this game. Press New game to try again."), android.widget.Toast.LENGTH_LONG).show(); }
        if (!ok) { play.app = null; finish(); }
    }

    void full() {
        if (!game) return;
        try {
            Window w = getWindow(); if (android.os.Build.VERSION.SDK_INT >= 28) { WindowManager.LayoutParams p = w.getAttributes(); p.layoutInDisplayCutoutMode = WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES; w.setAttributes(p); }
            if (android.os.Build.VERSION.SDK_INT >= 30) { w.setDecorFitsSystemWindows(false); WindowInsetsController c = w.getInsetsController(); if (c != null) { c.setSystemBarsBehavior(WindowInsetsController.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE); c.hide(WindowInsets.Type.systemBars()); } }
            else w.getDecorView().setSystemUiVisibility(View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY | View.SYSTEM_UI_FLAG_FULLSCREEN | View.SYSTEM_UI_FLAG_HIDE_NAVIGATION | View.SYSTEM_UI_FLAG_LAYOUT_STABLE | View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN | View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION);
        } catch (Throwable t) {}
    }
    @Override public void onWindowFocusChanged(boolean f) { super.onWindowFocusChanged(f); if (f) full(); }
    @Override public void onBackPressed() { if (play.app == null || !play.app.back()) finish(); else play.invalidate(); }
    @Override protected void onPause() { super.onPause(); play.pause(); }
    @Override protected void onResume() { super.onResume(); play.resume(); full(); }
    @Override protected void onDestroy() { play.end(); super.onDestroy(); }
    public void over() { if (!isFinishing()) finish(); }
    public void playing(boolean on) {}
    public void page(String id) { open(this, id, ""); }
}
