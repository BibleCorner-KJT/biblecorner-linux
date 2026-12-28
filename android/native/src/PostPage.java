/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.graphics.Bitmap;
import android.util.Base64;
import android.view.View;
import android.widget.Button;
import android.widget.CheckBox;
import android.widget.EditText;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.TextView;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.ByteArrayOutputStream;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.Locale;

/** 4.4 · the daily Verse of the day post, for the website's administrators: the picture in each chosen language and its
    words, sent with one touch to the SimpleX groups, then Telegram (both set on the website), or shared by hand. */
final class PostPage implements Main.Page {
    final Main m;
    final LinearLayout root, box;
    static final String[][] LANGS = {{"en", "English", "eng-kjv", "VERSE OF THE DAY"}, {"ar", "العربية", "arb-vd", "آية اليوم"}, {"el", "Ελληνικά", "grcorth", "ΕΔΑΦΙΟ ΤΗΣ ΗΜΕΡΑΣ"},
        {"ru", "Русский", "russyn", "СТИХ ДНЯ"}, {"zh", "中文", "cmn-cu89s", "每日经文"}, {"fr", "Français", "fraLSG", "VERSET DU JOUR"},
        {"hi", "हिन्दी", "hin2017", "आज का वचन"}, {"es", "Español", "spaRV1909", "VERSÍCULO DEL DÍA"}, {"tl", "Tagalog", "tglulb", "TALATA NG ARAW"}, {"de", "Deutsch", "deu1912", "VERS DES TAGES"}, {"pt", "Português", "porbrbsl", "VERSÍCULO DO DIA"}, {"nl", "Nederlands", "nldsv", "VERS VAN DE DAG"}, {"pl", "Polski", "polgdanska", "WERSET DNIA"}, {"id", "Bahasa Indonesia", "indayt", "AYAT HARI INI"}, {"sv", "Svenska", "swe1917", "DAGENS VERS"}, {"bn", "বাংলা", "benirv", "আজকের পদ"}, {"ur", "اردو", "urdgvu", "آج کی آیت"}, {"fa", "فارسی", "pesOPV", "آیهٔ روز"}, {"sw", "Kiswahili", "swhonen", "MSTARI WA SIKU"}, {"ro", "Română", "ronbtf", "VERSETUL ZILEI"}, {"uk", "Українська", "ukroh1988", "ВІРШ ДНЯ"}, {"ml", "മലയാളം", "malirv", "ഇന്നത്തെ വാക്യം"}, {"sr", "Српски", "srpdke", "СТИХ ДАНА"}, {"tr", "Türkçe", "eng-kjv", "GÜNÜN AYETİ"}};

    PostPage(Main m) {
        this.m = m;
        box = new LinearLayout(m); box.setOrientation(LinearLayout.VERTICAL); box.setPaddingRelative(K.dp(14), K.dp(8), K.dp(14), K.dp(40));
        root = m.scrollPage(m.bar(m.barTitle(T.t("Daily verse post"))), box);
    }

    public View view() { return root; }
    public boolean back() { return false; }

    public void show() {
        box.removeAllViews();
        final TextView wait = K.text(m, T.t("Loading…"), 15, K.dim(), false); box.addView(wait);
        K.bg(new K.Work<JSONObject>() { public JSONObject run() throws Exception { return Net.ajax("kjtb_dpost_info", Net.map("_", "" + System.currentTimeMillis()), null); } },
            new K.Done<JSONObject>() { public void done(JSONObject r, Throwable e) {
                box.removeView(wait);
                if (r == null || !r.optBoolean("success") || r.optJSONObject("data") == null) { box.addView(K.para(m, "This is for the website's administrators. Sign in with your admin account (Study › Sign in), then open it again.", 15, K.fg())); return; }
                draw(r.optJSONObject("data"));
            } });
    }

    List<String> picked(String key, JSONArray items) {
        List<String> out = new ArrayList<>(); String saved = K.get(key, "");
        for (int i = 0; items != null && i < items.length(); i++) { String id = items.optJSONObject(i).optString("i"); if (saved.isEmpty() || ("," + saved + ",").contains("," + id + ",")) out.add(id); }
        return out;
    }

    List<CheckBox> checks(String title, JSONArray items, final String key) {
        final List<CheckBox> cbs = new ArrayList<>();
        box.addView(K.text(m, title, 15.5f, K.brand(), true));
        List<String> on = picked(key, items);
        for (int i = 0; items != null && i < items.length(); i++) {
            JSONObject it = items.optJSONObject(i);
            CheckBox c = new CheckBox(m); c.setText(it.optString("l")); c.setTag(it.optString("i")); c.setTextColor(K.fg()); c.setChecked(on.contains(it.optString("i")));
            c.setOnCheckedChangeListener(new android.widget.CompoundButton.OnCheckedChangeListener() { public void onCheckedChanged(android.widget.CompoundButton b, boolean v) {
                StringBuilder s = new StringBuilder(); for (CheckBox x : cbs) if (x.isChecked()) { if (s.length() > 0) s.append(','); s.append(x.getTag()); } K.put(key, s.length() == 0 ? "-" : s.toString());
            } });
            cbs.add(c); box.addView(c);
        }
        return cbs;
    }

    static String ids(List<CheckBox> cbs) { StringBuilder s = new StringBuilder(); for (CheckBox x : cbs) if (x.isChecked()) { if (s.length() > 0) s.append(','); s.append(x.getTag()); } return s.toString(); }

    final List<Card> cards = new ArrayList<>();

    void draw(final JSONObject info) {
        box.addView(K.para(m, "The Verse of the day as a picture and words in each language you tick. Look at them, then send with one touch.", 14, K.dim()));
        if (!info.optBoolean("simplex")) box.addView(K.para(m, "The SimpleX bot is not set up on the website yet (Tools › App notifications › Daily posts (SimpleX)). Until then: share the picture and the words by hand.", 13.5f, 0xffb3261e));
        final List<CheckBox> groups = info.optBoolean("simplex") ? checks("SimpleX", info.optJSONArray("groups"), "dp_groups") : new ArrayList<CheckBox>();
        final List<CheckBox> chats = info.optBoolean("telegram") ? checks("Telegram", info.optJSONArray("chats"), "dp_chats") : new ArrayList<CheckBox>();
        box.addView(K.text(m, T.t("Languages"), 15.5f, K.brand(), true));
        String langs = K.get("dp_langs", ""); JSONArray dl = info.optJSONArray("langs");
        if (langs.isEmpty()) { StringBuilder s = new StringBuilder(); for (int i = 0; dl != null && i < dl.length(); i++) { if (s.length() > 0) s.append(','); s.append(dl.optString(i)); } langs = s.length() > 0 ? s.toString() : "en"; }
        final LinearLayout cardBox = new LinearLayout(m); cardBox.setOrientation(LinearLayout.VERTICAL);
        final List<CheckBox> lchecks = new ArrayList<>();
        for (final String[] L : LANGS) {
            CheckBox c = new CheckBox(m); c.setText(T.t(L[1])); c.setTextColor(K.fg()); c.setChecked(("," + langs + ",").contains("," + L[0] + ",")); lchecks.add(c); box.addView(c);
        }
        final Runnable sync = new Runnable() { public void run() {
            StringBuilder s = new StringBuilder();
            for (int i = 0; i < LANGS.length; i++) {
                boolean on = lchecks.get(i).isChecked(); if (on) { if (s.length() > 0) s.append(','); s.append(LANGS[i][0]); }
                Card have = null; for (Card cd : cards) if (cd.L == LANGS[i]) have = cd;
                if (on && have == null) { have = new Card(LANGS[i], info, groups, chats); cards.add(have); cardBox.addView(have.view); }
                if (have != null) have.view.setVisibility(on ? View.VISIBLE : View.GONE);
            }
            K.put("dp_langs", s.toString());
        } };
        for (CheckBox c : lchecks) c.setOnCheckedChangeListener(new android.widget.CompoundButton.OnCheckedChangeListener() { public void onCheckedChanged(android.widget.CompoundButton b, boolean v) { sync.run(); } });
        if (info.optBoolean("simplex") || info.optBoolean("telegram")) {
            box.addView(K.pill(m, "📤 Send all" + (info.optBoolean("simplex") ? " to SimpleX" + (info.optBoolean("telegram") ? " and Telegram" : "") : " to Telegram"), true, new View.OnClickListener() { public void onClick(View v) {
                final List<Card> todo = new ArrayList<>(); for (Card c : cards) if (c.view.getVisibility() == View.VISIBLE && c.png != null) todo.add(c);
                step(todo, 0, info);
            } }));
        }
        box.addView(cardBox);
        sync.run();
    }

    void step(final List<Card> todo, final int i, final JSONObject info) {
        if (i >= todo.size()) return;
        final Card c = todo.get(i);
        final Runnable after = new Runnable() { public void run() { step(todo, i + 1, info); } };
        if (info.optBoolean("simplex")) c.send("sx", new Runnable() { public void run() { if (info.optBoolean("telegram")) c.send("tg", after); else after.run(); } });
        else c.send("tg", after);
    }

    final class Card {
        final String[] L; final JSONObject info; final List<CheckBox> groups, chats;
        final LinearLayout view; final TextView st; final ImageView pic; final EditText cap; final Button sx, tg, sh;
        byte[] png; Bitmap bmp;

        Card(String[] L, JSONObject info, List<CheckBox> groups, List<CheckBox> chats) {
            this.L = L; this.info = info; this.groups = groups; this.chats = chats;
            view = new LinearLayout(m); view.setOrientation(LinearLayout.VERTICAL); view.setBackground(K.round(K.card(), 14)); view.setPaddingRelative(K.dp(12), K.dp(12), K.dp(12), K.dp(12));
            LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(-1, -2); K.margins(lp, 0, K.dp(12), 0, 0); view.setLayoutParams(lp);
            view.addView(K.text(m, L[1], 19, K.fg(), true));
            st = K.text(m, "", 13, K.dim(), false); view.addView(st);
            pic = new ImageView(m); pic.setAdjustViewBounds(true); view.addView(pic, new LinearLayout.LayoutParams(-1, -2));
            cap = new EditText(m); cap.setTextColor(K.fg()); cap.setTextSize(14); view.addView(cap);
            LinearLayout row = new LinearLayout(m); row.setOrientation(LinearLayout.VERTICAL); view.addView(row);
            sx = K.pill(m, "📤 SimpleX", true, new View.OnClickListener() { public void onClick(View v) { send("sx", null); } }); sx.setVisibility(info.optBoolean("simplex") ? View.VISIBLE : View.GONE); row.addView(sx);
            tg = K.pill(m, "📤 Telegram", false, new View.OnClickListener() { public void onClick(View v) { send("tg", null); } }); tg.setVisibility(info.optBoolean("telegram") ? View.VISIBLE : View.GONE); row.addView(tg);
            sh = K.pill(m, T.t("Share the picture and words"), false, new View.OnClickListener() { public void onClick(View v) { if (bmp != null) VersePic.share(m, bmp, "verse-of-the-day-" + Card.this.L[0] + ".png", cap.getText().toString()); } }); row.addView(sh);
            row.addView(K.pill(m, T.t("Copy the words"), false, new View.OnClickListener() { public void onClick(View v) { K.copy(cap.getText().toString()); } }));
            JSONObject lg = info.optJSONObject("log") != null ? info.optJSONObject("log").optJSONObject(L[0]) : null;
            if (lg != null && lg.optString("d").equals(info.optString("today"))) st.setText(T.t("✓ Sent at ") + lg.optString("t"));
            load();
        }

        void load() {
            st.setText(st.getText().length() > 0 ? st.getText() : T.t("Loading…"));
            K.bg(new K.Work<JSONObject>() { public JSONObject run() throws Exception { return Net.ajax("kjtb_app_notices", Net.map("since", "0", "votd", "1", "lang", L[0], "tr", L[2]), null); } },
                new K.Done<JSONObject>() { public void done(JSONObject r, Throwable e) {
                    JSONObject v = r != null && r.optBoolean("success") && r.optJSONObject("data") != null ? r.optJSONObject("data").optJSONObject("votd") : null;
                    if (v == null || v.optString("text").isEmpty()) { st.setText(T.t("The Verse of the day could not be loaded (internet?).")); return; }
                    if (st.getText().toString().equals(T.t("Loading…"))) st.setText("");
                    bmp = VersePic.render(v.optString("text"), v.optString("ref")); pic.setImageBitmap(bmp);
                    ByteArrayOutputStream o = new ByteArrayOutputStream(); bmp.compress(Bitmap.CompressFormat.PNG, 100, o); png = o.toByteArray();
                    boolean rtl = v.optString("text").matches("(?s).*[\\u0590-\\u08ff].*");
                    String date = new SimpleDateFormat("d MMMM yyyy", Locale.ENGLISH).format(new Date());
                    cap.setText(K.cx("☦ " + L[3] + " · " + date + "\n\n" + (rtl ? "«" + v.optString("text") + "»" : "“" + v.optString("text") + "”") + "\n— " + v.optString("ref") + "\n\nhttps://biblecorner.com/"));
                    if (v.optString("tr").length() > 0 && !v.optString("tr").equals(L[2])) st.setText("⚠ " + T.f("%s is not on the website: the verse is in another Bible (%s).", L[2], v.optString("tr")));
                } });
        }

        void send(final String kind, final Runnable then) {
            if (png == null) { if (then != null) then.run(); return; }
            String id = ids(kind.equals("sx") ? groups : chats);
            if (id.isEmpty()) { st.setText(T.f("Tick at least one %s above.", kind.equals("sx") ? "SimpleX" : "Telegram")); if (then != null) then.run(); return; }
            final Button b = kind.equals("sx") ? sx : tg; b.setEnabled(false);
            st.setText(T.f("Sending to %s…", kind.equals("sx") ? "SimpleX" : "Telegram"));
            final java.util.Map<String, String> post = Net.map("nonce", info.optString("nonce"), "img", Base64.encodeToString(png, Base64.NO_WRAP), "caption", cap.getText().toString(), "lang", L[0], kind.equals("sx") ? "groups" : "chats", id);
            K.bg(new K.Work<JSONObject>() { public JSONObject run() throws Exception { return Net.ajax(kind.equals("sx") ? "kjtb_dpost_sx" : "kjtb_dpost_send", null, post); } },
                new K.Done<JSONObject>() { public void done(JSONObject r, Throwable e) {
                    b.setEnabled(true);
                    JSONArray sent = r != null && r.optBoolean("success") && r.optJSONObject("data") != null ? r.optJSONObject("data").optJSONArray("sent") : null;
                    StringBuilder good = new StringBuilder(), bad = new StringBuilder();
                    for (int i = 0; sent != null && i < sent.length(); i++) { JSONObject x = sent.optJSONObject(i); if (x.optBoolean("ok")) { if (good.length() > 0) good.append(", "); good.append(x.optString("l")); } else { if (bad.length() > 0) bad.append(" · "); bad.append(x.optString("l")).append(": ").append(x.optString("err")); } }
                    if (good.length() > 0 && bad.length() == 0) st.setText(T.t("✓ Sent at ") + new SimpleDateFormat("HH:mm", Locale.US).format(new Date()) + " · " + good);
                    else st.setText((good.length() > 0 ? "✓ " + good + " · " : "") + "✗ " + (bad.length() > 0 ? bad : "Not sent (" + (r != null && r.optJSONObject("data") != null ? r.optJSONObject("data").optString("why", "error") : "internet?") + ")"));
                    if (then != null) then.run();
                } });
        }
    }
}
