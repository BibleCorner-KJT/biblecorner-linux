/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.app.Activity;
import android.content.DialogInterface;
import android.text.InputType;
import android.widget.EditText;
import android.widget.LinearLayout;

import org.json.JSONObject;

import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/** 4.84 · honest about our translations: not yet reviewed by native speakers who know the Orthodox words. Said once for each
    language, and always in Settings (Language, About), with a way to send a correction: no name, email or account. */
final class Trans {
    static final String EN = "This translation has not yet been reviewed by a native speaker who knows Orthodox terms. It may contain mistakes. Please help us improve it.";
    /** the languages that a native speaker who knows the Orthodox words has reviewed: nothing is shown in them */
    static final List<String> REVIEWED = Arrays.asList();
    static boolean on() { return !K.lang().equals("en") && !REVIEWED.contains(K.lang()); }

    static void first(final Main m) {
        if (!on() || !K.get("trnote_" + K.lang(), "").isEmpty()) return;
        K.ui.postDelayed(new Runnable() { public void run() { if (m.isFinishing() || m.isDestroyed() || !on() || !K.get("trnote_" + K.lang(), "").isEmpty()) return; K.put("trnote_" + K.lang(), "1"); about(m); } }, 1500);
    }
    static void about(final Activity a) {
        new Ask(a).setTitle(T.t("About this translation")).setMessage(T.t(EN) + "\n\n\u2066" + EN + "\u2069\n\n" + T.t("This is about our own texts, not the published Bible translations."))
            .setNegativeButton(T.t("Tell us"), new DialogInterface.OnClickListener() { public void onClick(DialogInterface d, int w) { tell(a); } }).setPositiveButton(T.t("OK"), null).show();
    }
    static void tell(final Activity a) {
        final EditText e = new EditText(a); e.setMinLines(4); e.setGravity(android.view.Gravity.TOP | android.view.Gravity.START); e.setInputType(InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_FLAG_CAP_SENTENCES | InputType.TYPE_TEXT_FLAG_MULTI_LINE); e.setFilters(new android.text.InputFilter[]{new android.text.InputFilter.LengthFilter(1900)}); e.setTag("nozh");
        LinearLayout f = new LinearLayout(a); f.setPaddingRelative(K.dp(20), K.dp(8), K.dp(20), 0); f.addView(e, new LinearLayout.LayoutParams(-1, -2));
        new Ask(a).setTitle(T.t("What is wrong, and how should it be?")).setView(f).setNegativeButton(T.t("Cancel"), null).setPositiveButton(T.t("Send"), new DialogInterface.OnClickListener() { public void onClick(DialogInterface d, int w) {
            final String s = e.getText().toString().trim(); if (s.isEmpty()) { K.toast("Please write a few words first."); return; }
            final String info = "Translation · language: " + K.lang() + " · Android app " + Main.VER;
            K.bg(new K.Work<Boolean>() { public Boolean run() throws Exception { Map<String, String> p = new HashMap<>(); p.put("msg", s); p.put("info", info); JSONObject r = Net.ajax("kjtb_app_report", null, p); return r.optBoolean("success"); } },
                 new K.Done<Boolean>() { public void done(Boolean ok, Throwable t) { K.toast(ok != null && ok ? "Thank you! Your report was sent." : "Could not send. Please try again later."); } });
        } }).show();
    }
}
