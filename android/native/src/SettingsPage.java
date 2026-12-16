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
    (prayer requests and news, the verse of the day, a daily reminder to read). */
final class SettingsPage implements Main.Page {
    final Main m;
    final LinearLayout root, box;
    static final int NOTE_ASK = 4208;

    SettingsPage(Main m) {
        this.m = m;
        box = new LinearLayout(m); box.setOrientation(LinearLayout.VERTICAL); box.setPadding(K.dp(14), K.dp(6), K.dp(14), K.dp(40));
        root = m.scrollPage(m.bar(m.barTitle(T.t("Settings"))), box);
    }

    public View view() { return root; }
    public boolean back() { return false; }

    SharedPreferences app() { return m.getSharedPreferences("app", 0); }

    void head(String s) { TextView t = K.text(m, s, 15, K.brand(), true); t.setPadding(K.dp(2), K.dp(18), 0, K.dp(4)); box.addView(t); }

    CheckBox check(LinearLayout into, String text, String note, boolean on, CompoundButton.OnCheckedChangeListener l) {
        CheckBox c = new CheckBox(m); c.setText(text); c.setTextColor(K.fg()); c.setTextSize(15.5f); c.setChecked(on); c.setOnCheckedChangeListener(l); into.addView(c);
        if (note != null) { TextView n = K.para(m, note, 13, K.dim()); n.setPadding(K.dp(32), 0, 0, K.dp(6)); into.addView(n); }
        return c;
    }

    static String hm(int h, int mi) { return String.format(Locale.US, "%02d:%02d", h, mi); }

    void schedule() { try { NoticeJob.schedule(m); } catch (Throwable t) {} try { Remind.schedule(m); } catch (Throwable t) {} }

    public void show() {
        box.removeAllViews();
        // the account
        head("Your account");
        LinearLayout c = K.cardIn(m, box);
        JSONObject u = Study.user();
        c.addView(K.text(m, u != null ? "☁ Signed in as " + u.optString("name", "you") : "Not signed in. Your study and reading journey are kept on this phone.", 15, K.fg(), u != null));
        c.addView(K.pill(m, u != null ? T.t("My study and account") : T.t("Sign in"), u == null, new View.OnClickListener() { public void onClick(View v) { m.show("study", true); } }));
        // language
        head(T.t("Language"));
        c = K.cardIn(m, box);
        String cur = K.lang(), name = cur; for (int i = 0; i < K.LANGS.length; i++) if (K.LANGS[i].equals(cur)) name = K.LANG_NAMES[i];
        c.addView(K.text(m, name, 16, K.fg(), true));
        c.addView(K.para(m, "The language of Today with God, the Bible Dictionary and the prayers. Your Bibles can be in any language.", 13, K.dim()));
        c.addView(K.pill(m, T.t("Change the language, or keep more on the phone"), false, new View.OnClickListener() { public void onClick(View v) { m.show("downloads", true); } }));
        // reading
        head(T.t("Reading"));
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
        check(c, "Study Pads colour their verses", "The verses in a Study Pad take its colour in the Bible.", K.get("pad_colours", "1").equals("1"), new CompoundButton.OnCheckedChangeListener() { public void onCheckedChanged(CompoundButton b, boolean v) { K.put("pad_colours", v ? "1" : "0"); Study.changed(); } });
        c.addView(K.pill(m, T.t("Bottom bar") + ": " + T.t("Choose its four buttons"), false, new View.OnClickListener() { public void onClick(View v) { m.arrangeNav(); } }));   // 4.28
        c.addView(K.pill(m, "Bible Study Journey settings", false, new View.OnClickListener() { public void onClick(View v) { K.put("journey_tab", "settings"); m.show("plan", true); } }));
        // listening
        head(T.t("Listening"));
        c = K.cardIn(m, box);
        check(c, "Keep listening", "When a chapter ends, the next one follows.", K.get("audio_keep", "1").equals("1"), new CompoundButton.OnCheckedChangeListener() { public void onCheckedChanged(CompoundButton b, boolean v) { K.put("audio_keep", v ? "1" : "0"); } });
        check(c, "Follow along in the Bible", "The verse being read glows, and the page follows it.", K.get("audio_follow", "1").equals("1"), new CompoundButton.OnCheckedChangeListener() { public void onCheckedChanged(CompoundButton b, boolean v) { K.put("audio_follow", v ? "1" : "0"); } });
        // notifications
        head(T.t("Notifications"));
        c = K.cardIn(m, box);
        boolean allowed = true;
        if (Build.VERSION.SDK_INT >= 33 && m.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) allowed = false;
        if (!allowed) {
            c.addView(K.para(m, "Notifications are switched off for Bible Corner on this phone.", 14, 0xffb3261e));
            c.addView(K.pill(m, T.t("Allow notifications"), true, new View.OnClickListener() { public void onClick(View v) { if (Build.VERSION.SDK_INT >= 33) m.requestPermissions(new String[]{Manifest.permission.POST_NOTIFICATIONS}, NOTE_ASK); } }));
        }
        final SharedPreferences p = app();
        check(c, "Prayer requests and news", "🙏 When someone asks for prayer, and now and then news from Bible Corner.", p.getBoolean("n_news", true), new CompoundButton.OnCheckedChangeListener() { public void onCheckedChanged(CompoundButton b, boolean v) { p.edit().putBoolean("n_news", v).apply(); schedule(); } });
        check(c, "The verse of the day", null, p.getBoolean("n_verse", true), new CompoundButton.OnCheckedChangeListener() { public void onCheckedChanged(CompoundButton b, boolean v) { p.edit().putBoolean("n_verse", v).apply(); schedule(); } });
        timeRow(c, "At", "v_h", "v_m", 7, 0);
        check(c, "A daily reminder to read the Bible", null, p.getBoolean("r_on", false), new CompoundButton.OnCheckedChangeListener() { public void onCheckedChanged(CompoundButton b, boolean v) {
            p.edit().putBoolean("r_on", v).putString("r_t", "Time to read the Holy Bible").putString("r_x", "Thy word is a lamp unto my feet, and a light unto my path.").apply(); schedule();
        } });
        timeRow(c, "At", "r_h", "r_m", 7, 30);
        // about
        head("About");
        c = K.cardIn(m, box);
        c.addView(K.text(m, "Bible Corner – KJT " + Main.VER, 15, K.fg(), true));
        check(c, "Update the app by itself", "A new version is downloaded quietly and installed when you leave the app. The first time, Android asks you once.", K.get("auto_update", "1").equals("1"), new CompoundButton.OnCheckedChangeListener() { public void onCheckedChanged(CompoundButton b, boolean v) { K.put("auto_update", v ? "1" : "0"); } });
        c.addView(K.pill(m, "Look for an update", false, new View.OnClickListener() { public void onClick(View v) { new MorePage(m).update(); } }));
    }

    void timeRow(LinearLayout into, String label, final String kh, final String km, int dh, int dm) {
        final SharedPreferences p = app();
        final TextView t = K.text(m, "", 15, K.accent(), true); t.setPadding(K.dp(32), 0, 0, K.dp(10));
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
