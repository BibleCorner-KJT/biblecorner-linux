/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.Manifest;
import android.app.TimePickerDialog;
import android.content.SharedPreferences;
import android.content.pm.PackageManager;
import android.os.Build;
import android.view.Gravity;
import android.view.View;
import android.widget.CheckBox;
import android.widget.CompoundButton;
import android.widget.LinearLayout;
import android.widget.TextView;
import android.widget.TimePicker;

import org.json.JSONObject;

import java.util.Locale;

/** 4.3 · Settings, in the app itself: your account, the language, reading, listening, and the notifications
    (prayer requests and news, the verse of the day, a daily reminder to read).
    4.40: as KJT Finance: a short list of groups; each opens on its own page, and Back returns to the list. */
final class SettingsPage implements Main.Page {
    final Main m;
    final LinearLayout root, box;
    static final int NOTE_ASK = 4208;

    SettingsPage(Main m) {
        this.m = m;
        box = new LinearLayout(m); box.setOrientation(LinearLayout.VERTICAL); box.setPaddingRelative(K.dp(14), K.dp(6), K.dp(14), K.dp(40));
        root = m.scrollPage(m.bar(m.barTitle(T.t("Settings"))), box);
    }

    public View view() { return root; }
    /** 4.40: the group shown (null: the list of groups) */
    String sec = null;
    public boolean back() { if (sec == null) return false; sec = null; show(); top(); return true; }
    void open(String g) { sec = g; show(); top(); }
    void top() { try { View v = root; while (v != null && !(v instanceof android.widget.ScrollView) && v instanceof android.view.ViewGroup && ((android.view.ViewGroup) v).getChildCount() > 0) v = ((android.view.ViewGroup) v).getChildAt(((android.view.ViewGroup) v).getChildCount() - 1); if (v instanceof android.widget.ScrollView) ((android.widget.ScrollView) v).scrollTo(0, 0); } catch (Throwable t) {} }

    /* the groups: key, icon, title, what is inside */
    static final String[][] GROUPS = {
        {"account", "☁️", "Account and sync", "Sign in, your study on all your devices"},
        {"language", "🌐", "Language", "The language of the app; Bibles in any language"},
        {"reading", "📖", "Reading", "Text size, Study Pad colours, bottom bar"},
        {"listening", "🎧", "Listening", "Keep listening, follow along"},
        {"notifications", "🔔", "Notifications", "Prayer requests, verse of the day, a reminder"},
        {"downloads", "💾", "Downloads and storage", "Bibles, audio and books kept on this phone"},
        {"updates", "⬆️", "Updates", "Version and updates"},
        {"about", "ℹ️", "About", "About the app"}};

    void list() {
        LinearLayout c = K.cardIn(m, box); c.setPaddingRelative(0, K.dp(4), 0, K.dp(4));
        for (int i = 0; i < GROUPS.length; i++) {
            final String[] g = GROUPS[i];
            LinearLayout row = new LinearLayout(m); row.setGravity(Gravity.CENTER_VERTICAL); row.setPaddingRelative(K.dp(16), K.dp(11), K.dp(12), K.dp(11));
            TextView ic = K.text(m, g[1], 20, K.fg(), false); ic.setGravity(Gravity.CENTER); row.addView(ic, new LinearLayout.LayoutParams(K.dp(34), -2));
            LinearLayout col = new LinearLayout(m); col.setOrientation(LinearLayout.VERTICAL); col.setPaddingRelative(K.dp(10), 0, K.dp(6), 0);
            col.addView(K.text(m, T.t(g[2]), 15.5f, K.fg(), true));
            String sub = g[0].equals("updates") ? Main.VER + "  ·  " + status() : T.t(g[3]);
            col.addView(K.text(m, sub, 12.5f, K.dim(), false));
            row.addView(col, new LinearLayout.LayoutParams(0, -2, 1));
            row.addView(K.text(m, "›", 22, K.dim(), false));
            android.util.TypedValue tv = new android.util.TypedValue(); m.getTheme().resolveAttribute(android.R.attr.selectableItemBackground, tv, true); row.setBackgroundResource(tv.resourceId);
            row.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { if (g[0].equals("downloads")) m.show("downloads", true); else open(g[0]); } });
            c.addView(row);
            if (i < GROUPS.length - 1) { View ln = new View(m); ln.setBackgroundColor(K.dark() ? 0x22ffffff : 0x14000000); LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(-1, 1); K.margins(lp, K.dp(60), 0, 0, 0); c.addView(ln, lp); }
        }
    }

    /** where the updates are, in one short line */
    static String status() {
        if (Updater.waiting >= 0) return String.format(T.t("Version %s is ready: it installs when you leave the app"), Updater.waitingVer);
        if (Updater.busy && Updater.availVer.length() > 0) return String.format(T.t("Version %s is being downloaded…"), Updater.availVer);
        if (Updater.availVer.length() > 0 && Main.newer(Updater.availVer, Main.VER)) return String.format(T.t("Version %s is available"), Updater.availVer);
        return T.t("Up to date");
    }

    SharedPreferences app() { return m.getSharedPreferences("app", 0); }

    void head(String s) { TextView t = K.text(m, s, 15, K.brand(), true); t.setPaddingRelative(K.dp(2), K.dp(18), 0, K.dp(4)); box.addView(t); }

    CheckBox check(LinearLayout into, String text, String note, boolean on, CompoundButton.OnCheckedChangeListener l) {
        CheckBox c = new CheckBox(m); c.setText(T.t(text)); c.setTextColor(K.fg()); c.setTextSize(15.5f); c.setChecked(on); c.setOnCheckedChangeListener(l); into.addView(c);
        if (note != null) { TextView n = K.para(m, note, 13, K.dim()); n.setPaddingRelative(K.dp(32), 0, 0, K.dp(6)); into.addView(n); }
        return c;
    }

    static String hm(int h, int mi) { return String.format(Locale.US, "%02d:%02d", h, mi); }

    void schedule() { try { NoticeJob.schedule(m); } catch (Throwable t) {} try { Remind.schedule(m); } catch (Throwable t) {} }

    public void show() {
        box.removeAllViews();
        if (sec == null) { list(); return; }
        String title = sec; for (String[] g : GROUPS) if (g[0].equals(sec)) title = T.t(g[2]);
        LinearLayout bk = new LinearLayout(m); bk.setGravity(Gravity.CENTER_VERTICAL); bk.setPaddingRelative(0, K.dp(4), 0, K.dp(2));
        TextView bkt = K.text(m, "‹ " + T.t("Settings"), 15, K.accent(), true); bkt.setPaddingRelative(K.dp(2), K.dp(8), K.dp(12), K.dp(8));
        bkt.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { back(); } });
        bk.addView(bkt); box.addView(bk);
        TextView h = K.text(m, title, 22, K.brand(), true); h.setPaddingRelative(K.dp(2), 0, 0, K.dp(4)); box.addView(h);
        LinearLayout c;
        switch (sec) {
        case "account": {
        c = K.cardIn(m, box);
        JSONObject u = Study.user();
        c.addView(K.text(m, u != null ? "☁ " + T.f("Signed in as %s", u.optString("name", "")) : "Not signed in. Your study and reading journey are kept on this phone.", 15, K.fg(), u != null));
        c.addView(K.pill(m, u != null ? T.t("My study and account") : T.t("Sign in"), u == null, new View.OnClickListener() { public void onClick(View v) { m.show("study", true); } }));
        break; }
        case "language": {
        c = K.cardIn(m, box);
        String cur = K.lang(), name = cur; for (int i = 0; i < K.LANGS.length; i++) if (K.LANGS[i].equals(cur)) name = Flags.name(Hant.pick());
        android.widget.TextView ln = Flags.with(K.text(m, name + "  ›", 16, K.fg(), true), Hant.pick()); ln.setTag("nozh"); ln.setMinHeight(K.dp(48)); ln.setGravity(android.view.Gravity.CENTER_VERTICAL | android.view.Gravity.START); ln.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { DlPage.chooseLang(m); } }); c.addView(ln);
        if (cur.equals("zh")) {   // 4.80: one tap between the two kinds of letters
            LinearLayout zz = new LinearLayout(m);
            for (final String l : new String[]{"zh", "zh-hant"}) { View zp = K.pill(m, Flags.name(l), l.equals(Hant.pick()), new View.OnClickListener() { public void onClick(View v) { if (l.equals(Hant.pick())) return; Hant.chosen(l); Main.reopen = "settings"; m.recreate(); } }); zp.setTag("nozh"); zz.addView(zp); }
            c.addView(zz);
        }
        c.addView(K.para(m, "The language of Today with God, the Bible Dictionary and the prayers. Your Bibles can be in any language.", 13, K.dim()));
        c.addView(K.pill(m, T.t("Change the language, or keep more on the phone"), false, new View.OnClickListener() { public void onClick(View v) { m.show("downloads", true); } }));
        if (Trans.on()) c.addView(K.pill(m, "ℹ️ " + T.t("About this translation"), false, new View.OnClickListener() { public void onClick(View v) { Trans.about(m); } }));
        break; }
        case "reading": {
        c = K.cardIn(m, box);
        LinearLayout sz = new LinearLayout(m); sz.setGravity(Gravity.CENTER_VERTICAL);
        final TextView szl = K.text(m, "", 15, K.fg(), false);
        final Runnable showSize = new Runnable() { public void run() { szl.setText(T.t("Text size: ") + Math.round(K.getf("size", 1f) * 100) + "%"); } };
        showSize.run();
        sz.addView(szl, new LinearLayout.LayoutParams(0, -2, 1));
        for (final float d : new float[]{-0.1f, 0.1f}) sz.addView(K.pill(m, d < 0 ? "A−" : "A+", false, new View.OnClickListener() { public void onClick(View v) {
            float s = Math.max(0.7f, Math.min(2.2f, Math.round((K.getf("size", 1f) + d) * 10) / 10f)); K.putf("size", s); showSize.run();
            BiblePage bp = m.bible(); if (bp != null) { bp.size = s; bp.drawn = false; }
        } }));
        c.addView(sz);
        check(c, "Vowel marks in Arabic", "Show the vowel marks (tashkeel) in the Arabic Bible. Without them the text is lighter.", K.marks(), new CompoundButton.OnCheckedChangeListener() { public void onCheckedChanged(CompoundButton b, boolean v) { K.put("ar_marks", v ? "1" : "0"); BiblePage bp = m.bible(); if (bp != null) bp.drawn = false; m.pages.remove("today"); } });   // 4.48
        check(c, "Study Pads colour their verses", "The verses in a Study Pad take its colour in the Bible.", K.get("pad_colours", "1").equals("1"), new CompoundButton.OnCheckedChangeListener() { public void onCheckedChanged(CompoundButton b, boolean v) { K.put("pad_colours", v ? "1" : "0"); Study.changed(); } });
        c.addView(K.pill(m, T.t("Bottom bar") + ": " + T.t("Choose its four buttons"), false, new View.OnClickListener() { public void onClick(View v) { m.arrangeNav(); } }));   // 4.28
        c.addView(K.pill(m, "Bible Study Journey settings", false, new View.OnClickListener() { public void onClick(View v) { K.put("journey_tab", "settings"); m.show("plan", true); } }));
        break; }
        case "listening": {
        c = K.cardIn(m, box);
        check(c, "Keep listening", "When a chapter ends, the next one follows.", K.get("audio_keep", "1").equals("1"), new CompoundButton.OnCheckedChangeListener() { public void onCheckedChanged(CompoundButton b, boolean v) { K.put("audio_keep", v ? "1" : "0"); } });
        check(c, "Follow along in the Bible", "The verse being read glows, and the page follows it.", K.get("audio_follow", "1").equals("1"), new CompoundButton.OnCheckedChangeListener() { public void onCheckedChanged(CompoundButton b, boolean v) { K.put("audio_follow", v ? "1" : "0"); } });
        c.addView(K.pill(m, "⬇ " + T.t("Download audio Bibles"), true, new View.OnClickListener() { public void onClick(View v) { DlPage.audio(m); } }));   // 4.48
        break; }
        case "notifications": {
        c = K.cardIn(m, box);
        boolean allowed = true;
        if (Build.VERSION.SDK_INT >= 33 && m.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) allowed = false;
        if (!allowed) {
            c.addView(K.para(m, "Notifications are switched off for KJT Bible Corner on this phone.", 14, 0xffb3261e));
            c.addView(K.pill(m, T.t("Allow notifications"), true, new View.OnClickListener() { public void onClick(View v) { if (Build.VERSION.SDK_INT >= 33) m.requestPermissions(new String[]{Manifest.permission.POST_NOTIFICATIONS}, NOTE_ASK); } }));
        }
        final SharedPreferences p = app();
        check(c, "Prayer requests and news", "🙏 When someone asks for prayer, and now and then news from KJT Bible Corner.", p.getBoolean("n_news", true), new CompoundButton.OnCheckedChangeListener() { public void onCheckedChanged(CompoundButton b, boolean v) { p.edit().putBoolean("n_news", v).apply(); schedule(); } });
        check(c, "The verse of the day", null, p.getBoolean("n_verse", true), new CompoundButton.OnCheckedChangeListener() { public void onCheckedChanged(CompoundButton b, boolean v) { p.edit().putBoolean("n_verse", v).apply(); schedule(); } });
        timeRow(c, "At", "v_h", "v_m", 7, 0);
        check(c, "A daily reminder to read the Bible", null, p.getBoolean("r_on", false), new CompoundButton.OnCheckedChangeListener() { public void onCheckedChanged(CompoundButton b, boolean v) {
            p.edit().putBoolean("r_on", v).putString("r_t", T.t("Time to read the Holy Bible")).putString("r_x", T.t("Thy word is a lamp unto my feet, and a light unto my path.")).apply(); schedule();
        } });
        timeRow(c, "At", "r_h", "r_m", 7, 30);
        break; }
        case "updates": {
        c = K.cardIn(m, box);
        c.addView(K.text(m, T.t("This version") + ": " + Main.VER, 15, K.fg(), true));
        c.addView(K.para(m, status(), 14, Updater.waiting >= 0 || (Updater.availVer.length() > 0 && Main.newer(Updater.availVer, Main.VER)) ? K.accent() : K.dim()));
        if (Updater.waiting >= 0 || (!Updater.busy && Updater.availVer.length() > 0 && Main.newer(Updater.availVer, Main.VER)))
            c.addView(K.pill(m, T.t("Install now"), true, new View.OnClickListener() { public void onClick(View v) { installNow(); } }));
        check(c, T.t("Update the app by itself"), T.t("A new version is downloaded quietly and installed when you leave the app."), K.get("auto_update", "1").equals("1"), new CompoundButton.OnCheckedChangeListener() { public void onCheckedChanged(CompoundButton b, boolean v) { K.put("auto_update", v ? "1" : "0"); } });
        c.addView(K.pill(m, T.t("Look for an update"), false, new View.OnClickListener() { public void onClick(View v) { look(true); } }));
        break; }
        case "about": {
        c = K.cardIn(m, box);
        // 4.61: the icon with a small ™ beside it (never inside the icon), the name, and whether this copy is signed by us
        LinearLayout top = new LinearLayout(m); top.setGravity(android.view.Gravity.CENTER_VERTICAL);
        android.widget.ImageView ic = new android.widget.ImageView(m); ic.setImageResource(m.getResources().getIdentifier("ic_purple", "mipmap", m.getPackageName()));
        ic.setContentDescription(K.NAME); top.addView(ic, new LinearLayout.LayoutParams(K.dp(64), K.dp(64)));
        TextView mark = K.text(m, "\u2122", 12, K.dim(), false); LinearLayout.LayoutParams ml = new LinearLayout.LayoutParams(-2, K.dp(64)); ml.setMarginStart(K.dp(3)); ml.setMarginEnd(K.dp(12)); top.addView(mark, ml);
        LinearLayout nm = new LinearLayout(m); nm.setOrientation(LinearLayout.VERTICAL);
        nm.addView(K.text(m, K.NAME_TM, 18, K.fg(), true)); nm.addView(K.text(m, "\u2066" + Main.VER + "\u2069", 14, K.dim(), false)); nm.addView(K.text(m, T.t("by Knowing Jesus Today"), 14, K.dim(), false));
        top.addView(nm, new LinearLayout.LayoutParams(0, -2, 1)); c.addView(top);
        if (Trans.on()) c.addView(K.pill(m, "ℹ️ " + T.t("About this translation"), false, new View.OnClickListener() { public void onClick(View v) { Trans.about(m); } }));
        int g = Genuine.check(m);
        TextView gt = K.text(m, g == Genuine.YES ? "✓ " + T.t("Genuine: signed by the KJT team") : g == Genuine.NO ? "⚠ " + T.t("Warning: this copy is not signed by the KJT team. Get the real app from knowingjesus.today.")
            : T.t("The signature could not be read on this phone. This does not mean that the app is false."), 15, g == Genuine.YES ? (K.dark() ? 0xff7fd19b : 0xff1b7a3d) : g == Genuine.NO ? (K.dark() ? 0xffff9d94 : 0xffb3261e) : K.dim(), g != Genuine.UNKNOWN);
        gt.setPaddingRelative(0, K.dp(12), 0, K.dp(4)); c.addView(gt);
        c.addView(K.para(m, T.t("The real app comes only from knowingjesus.today and github.com/BibleCorner-KJT."), 14, K.fg()));
        c.addView(K.para(m, T.t("The code is free for everybody (GNU GPL). The KJT names, the name of the app and its icon belong to us: a changed copy must use its own name and icon."), 14, K.dim()));
        c.addView(K.pill(m, T.t("Website") + ": knowingjesus.today", false, new View.OnClickListener() { public void onClick(View v) { m.openUrl(android.net.Uri.parse("https://knowingjesus.today/")); } }), gap());
        c.addView(K.pill(m, T.t("Free and open source"), false, new View.OnClickListener() { public void onClick(View v) { m.openUrl(android.net.Uri.parse("https://github.com/BibleCorner-KJT/biblecorner-linux")); } }), gap());
        c.addView(K.pill(m, T.t("Licence and credits"), false, new View.OnClickListener() { public void onClick(View v) { notice(); } }), gap());
        break; }
        }
    }

    static LinearLayout.LayoutParams gap() { LinearLayout.LayoutParams l = new LinearLayout.LayoutParams(-1, -2); l.topMargin = K.dp(10); return l; }

    /** 4.61: the copyright notice, everyone whose work is in the app, and the licence itself (assets/legal) */
    void notice() {
        StringBuilder s = new StringBuilder();
        for (String f : new String[]{"NOTICE", "TRADEMARK.md", "LICENSE"}) try {
            java.io.InputStream i = m.getAssets().open("legal/" + f); java.io.ByteArrayOutputStream o = new java.io.ByteArrayOutputStream(); byte[] b = new byte[16384]; int n;
            while ((n = i.read(b)) > 0) o.write(b, 0, n); i.close(); s.append(o.toString("UTF-8")).append("\n\n\n");
        } catch (Throwable t) {}
        TextView t = new TextView(m); t.setText(s); t.setTextSize(13); t.setTextColor(K.fg()); t.setTextIsSelectable(true); t.setTextDirection(View.TEXT_DIRECTION_LTR); t.setPadding(K.dp(18), K.dp(12), K.dp(18), K.dp(12));
        android.widget.ScrollView sv = new android.widget.ScrollView(m); sv.addView(t);
        new Ask(m).setTitle(T.t("Licence and credits")).setView(sv).setPositiveButton(T.t("Close"), null).show();
    }

    /** 4.40: asks the website for the newest version; with "Update the app by itself" it is downloaded quietly */
    void look(final boolean say) {
        if (!Net.online()) { if (say) K.toast("Looking for an update needs the internet"); return; }
        if (say) K.toast(T.t("Looking for an update…"));
        K.bg(new K.Work<JSONObject>() { public JSONObject run() { return Net.info(true); } }, new K.Done<JSONObject>() { public void done(JSONObject i, Throwable e) {
            JSONObject a = i == null ? null : i.optJSONObject("android");
            if (a != null && Main.newer(a.optString("ver"), Main.VER)) {
                Updater.offer(a.optString("ver"), a.optString("url"), a.optString("sha256"));
                if (K.get("auto_update", "1").equals("1")) Updater.start(m, Updater.availUrl, true, Updater.availVer);
            } else if (say) K.toast(T.t("This is the newest KJT Bible Corner") + " (" + Main.VER + ")");
            show();
        } });
    }

    /** 4.40: "Install now": the version that is ready installs at once; otherwise it is downloaded first (with its bar) */
    void installNow() {
        if (Updater.waiting >= 0) { Updater.commitWaiting(m); return; }
        if (Updater.availUrl.length() > 0) m.download(Updater.availVer, Updater.availUrl);
    }

    void timeRow(LinearLayout into, String label, final String kh, final String km, int dh, int dm) {
        final SharedPreferences p = app();
        final TextView t = K.text(m, "", 15, K.accent(), true); t.setPaddingRelative(K.dp(32), 0, 0, K.dp(10));
        t.setText(label + " " + hm(p.getInt(kh, dh), p.getInt(km, dm)) + T.t("  (change)"));
        final int h0 = p.getInt(kh, dh), m0 = p.getInt(km, dm);
        t.setOnClickListener(new View.OnClickListener() { public void onClick(View v) {
            new TimePickerDialog(m, new TimePickerDialog.OnTimeSetListener() { public void onTimeSet(TimePicker tp, int h, int mi) {
                p.edit().putInt(kh, h).putInt(km, mi).apply(); schedule(); show();
            } }, h0, m0, true).show();
        } });
        into.addView(t);
    }
}
