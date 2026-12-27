/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.content.Intent;
import android.content.res.ColorStateList;
import android.graphics.Typeface;
import android.net.Uri;
import android.view.Gravity;
import android.view.View;
import android.widget.GridLayout;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.TextView;

/** The menu: everything else in the app. */
final class MorePage implements Main.Page {
    final Main m;
    final LinearLayout root, box;

    MorePage(Main m) {
        this.m = m;
        box = new LinearLayout(m); box.setOrientation(LinearLayout.VERTICAL); box.setPaddingRelative(K.dp(12), K.dp(12), K.dp(12), K.dp(30));
        TextView brand = m.barTitle("\u2066☦  KJT Bible Corner\u2122\u2069"); brand.setTextColor(0xfff3c548); brand.setTypeface(Typeface.create(Typeface.SERIF, Typeface.BOLD));
        root = m.scrollPage(m.bar(brand), box);
    }

    public View view() { return root; }
    public boolean back() { return false; }

    public void show() {
        box.removeAllViews();
        // 4.28: opened from the Bible, the menu starts with the tools of the chapter you are reading
        final BiblePage bp = "bible".equals(m.moreFrom) ? m.bible() : null;
        if (bp != null) {
            section(T.t("This chapter") + " · " + K.bookName(bp.book, bp.tr) + " " + bp.ch);
            // 4.41: the chapter's tools as small icons in one card, not boxes
            LinearLayout cc = new LinearLayout(m); cc.setOrientation(LinearLayout.VERTICAL); cc.setBackground(K.round(K.card(), 14)); cc.setPaddingRelative(K.dp(4), K.dp(4), K.dp(4), K.dp(4));
            GridLayout g = new GridLayout(m); g.setColumnCount(4);
            for (final Object[] it : bp.chapterTools()) {
                LinearLayout c = new LinearLayout(m); c.setOrientation(LinearLayout.VERTICAL); c.setGravity(Gravity.CENTER); c.setPaddingRelative(K.dp(2), K.dp(10), K.dp(2), K.dp(10));
                c.addView(badge((String) it[0], 34), new LinearLayout.LayoutParams(K.dp(34), K.dp(34)));
                TextView a = K.text(m, (String) it[1], 11.5f, K.fg(), false); a.setGravity(Gravity.CENTER); a.setPaddingRelative(0, K.dp(4), 0, 0); a.setMaxLines(2); c.addView(a);
                c.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { ((Runnable) it[2]).run(); } });
                c.setForeground(m.getDrawable(android.R.drawable.list_selector_background));
                GridLayout.LayoutParams lp = new GridLayout.LayoutParams(GridLayout.spec(GridLayout.UNDEFINED), GridLayout.spec(GridLayout.UNDEFINED, 1f));
                lp.width = 0; g.addView(c, lp);
            }
            cc.addView(g); box.addView(cc);
            LinearLayout sw = K.cardIn(m, box);
            toggle(sw, T.t("Continuous reading"), bp.contOn(), new android.widget.CompoundButton.OnCheckedChangeListener() { public void onCheckedChanged(android.widget.CompoundButton b, boolean on) { bp.setCont(on); } });
            toggle(sw, T.t("Pictures beside the text"), bp.picsOn(), new android.widget.CompoundButton.OnCheckedChangeListener() { public void onCheckedChanged(android.widget.CompoundButton b, boolean on) { bp.setPics(on); } });
            toggle(sw, T.t("Mark verses with commentary"), Commentary.on(), new android.widget.CompoundButton.OnCheckedChangeListener() { public void onCheckedChanged(android.widget.CompoundButton b, boolean on) { bp.setFathersMarks(on); } });
        }
        section(T.t("Read and learn"));
        grid(new Object[][]{
            {"ic_cross", T.t("The Church Fathers"), "Their writings, like books", "m.show(\"fathers\", true)"},
            {"ic_dict", T.t("Bible Dictionary"), "Names, places, people", "m.show(\"dict\", true)"},
            {"ic_map", T.t("Bible Maps"), "Places and journeys", "m.show(\"maps\", true)"},
            {"ic_map", T.t("Living Atlas"), "Five thousand years of the land", "atlas()"},
            {"ic_dict", T.t("The alphabet"), "22 letters, and your name in them", "alphabet()"},
            {"ic_ruler", T.t("Measures and money"), "Cubits, shekels, talents, with a converter", "measures()"},
            {"ic_today", T.t("You Today"), "God's word for your day", "m.show(\"you\", true)"},
        });
        section(T.t("Daily Helps"));   // 4.8
        grid(new Object[][]{
            {"ic_heart", T.t("Prayer rope"), "Count the Jesus Prayer quietly", "tools(rope)"},
            {"ic_note", T.t("My rule of prayer"), "A small daily rule, ticked off each day", "tools(rule)"},
            {"ic_study", T.t("Names to remember"), "The living and the departed, for my prayers", "tools(names)"},
            {"ic_heart", T.t("Thanksgiving journal"), "One line of thanks each day", "tools(thanks)"},
            {"ic_today", T.t("Fasting helper"), "Today’s fast and simple meals", "tools(fast)"},
        });
        section(T.t("Pray and rest"));
        grid(new Object[][]{
            {"ic_heart", T.t("Prayer"), "Pray, and ask for prayer", "m.show(\"pray\", true)"},
            {"ic_route", T.t("Good Fun"), "Games for all ages", "m.show(\"fun\", true)"},
            {"ic_pin", T.t("Churches near me"), "Orthodox churches near you", "m.show(\"church\", true)"},
            {"ic_today", T.t("The Church calendar"), "Feasts, fasts and saints", "m.show(\"calendar\", true)"},
            {"ic_route", T.t("Bible Study Journey"), "Reading plans", "m.show(\"plan\", true)"},
        });
        section(T.t("This app"));
        grid(new Object[][]{
            {"ic_listen", T.t("Download audio Bibles"), "Listen without the internet", "audio()"},
            {"ic_download", T.t("Downloads and language"), "What the phone keeps", "m.show(\"downloads\", true)"},
            {"ic_more", T.t("Settings"), "Notifications, reading, account", "m.show(\"settings\", true)"},
            {"ic_more", T.t("Bottom bar"), "Choose its four buttons", "nav()"},
            {"ic_refresh", T.t("Look for an update"), "KJT Bible Corner " + Main.VER, "update()"},
            {"ic_heart", T.t("Daily verse post"), "For the website's administrators", "m.show(\"post\", true)"},
        });
        TextView t = K.text(m, "\u2066KJT Bible Corner\u2122 " + Main.VER + "\u2069\n" + T.t("by Knowing Jesus Today") + "\nPlaces: OpenBible.info (CC BY 4.0) · People: Theographic Bible Metadata (CC BY-SA 4.0) · Alkitab Yang Terbuka: © YLSA-AYT (CC BY-NC-SA 4.0) · Maps: Natural Earth", 12, K.dim(), false);
        t.setGravity(Gravity.CENTER); t.setPaddingRelative(0, K.dp(18), 0, 0); box.addView(t);
    }

    void toggle(LinearLayout c, String label, boolean on, android.widget.CompoundButton.OnCheckedChangeListener l) {
        android.widget.Switch s = new android.widget.Switch(m); s.setText(T.t(label)); s.setTextSize(15); s.setTextColor(K.fg()); s.setChecked(on);
        s.setPaddingRelative(0, K.dp(8), 0, K.dp(8)); s.setOnCheckedChangeListener(l); c.addView(s);
    }

    void section(String s) { TextView t = K.text(m, s, 13, K.brand(), true); t.setPaddingRelative(K.dp(6), K.dp(18), 0, K.dp(8)); box.addView(t); }

    /** 4.41: a small round tinted badge holding the icon */
    View badge(String icon, int size) {
        android.widget.FrameLayout f = new android.widget.FrameLayout(m);
        android.graphics.drawable.GradientDrawable o = new android.graphics.drawable.GradientDrawable(); o.setShape(android.graphics.drawable.GradientDrawable.OVAL);
        o.setColor(K.dark() ? 0x33e0a8d8 : 0x1a7a1f6b); f.setBackground(o);
        ImageView im = new ImageView(m); im.setImageResource(m.icon(icon)); im.setImageTintList(ColorStateList.valueOf(K.dark() ? 0xffe0a8d8 : 0xff7a1f6b));
        int s = K.dp(size * 0.55f); f.addView(im, new android.widget.FrameLayout.LayoutParams(s, s, Gravity.CENTER));
        return f;
    }

    /** 4.41: a section is one card of compact rows (icon, title, one line, ›), as in Settings, not a grid of boxes */
    void grid(Object[][] items) {
        LinearLayout card = new LinearLayout(m); card.setOrientation(LinearLayout.VERTICAL); card.setBackground(K.round(K.card(), 14));
        int i = 0;
        for (final Object[] it : items) {
            if (i++ > 0) { View d = new View(m); d.setBackgroundColor(K.dark() ? 0x22ffffff : 0x14000000); LinearLayout.LayoutParams dl = new LinearLayout.LayoutParams(-1, 1); K.margins(dl, K.dp(64), 0, 0, 0); card.addView(d, dl); }
            LinearLayout r = new LinearLayout(m); r.setOrientation(LinearLayout.HORIZONTAL); r.setGravity(Gravity.CENTER_VERTICAL); r.setPaddingRelative(K.dp(14), K.dp(12), K.dp(14), K.dp(12));
            r.addView(badge((String) it[0], 36), new LinearLayout.LayoutParams(K.dp(36), K.dp(36)));
            LinearLayout col = new LinearLayout(m); col.setOrientation(LinearLayout.VERTICAL); col.setPaddingRelative(K.dp(12), 0, K.dp(6), 0);
            col.addView(K.text(m, (String) it[1], 15.5f, K.fg(), true));
            TextView sub = K.text(m, T.t((String) it[2]), 12.5f, K.dim(), false); sub.setSingleLine(true); sub.setEllipsize(android.text.TextUtils.TruncateAt.END); col.addView(sub);
            r.addView(col, new LinearLayout.LayoutParams(0, -2, 1f));
            r.addView(K.text(m, "›", 22, K.dim(), false));
            r.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { act((String) it[3]); } });
            r.setForeground(m.getDrawable(android.R.drawable.list_selector_background));
            card.addView(r);
        }
        box.addView(card);
    }

    void act(String a) {
        if (a.startsWith("m.show(\"fathers")) m.show("fathers", true);
        else if (a.startsWith("m.show(\"dict")) m.show("dict", true);
        else if (a.startsWith("m.show(\"downloads")) m.show("downloads", true);
        else if (a.startsWith("m.show(\"maps")) m.show("maps", true);
        else if (a.startsWith("m.show(\"")) m.show(a.replaceAll("^m.show\\(\"|\".*$", ""), true);
        else if (a.startsWith("m.openWeb(")) m.openWeb(a.replaceAll("^m.openWeb\\(\"|\"\\)$", ""));
        else if (a.startsWith("update")) update();
        else if (a.equals("audio()")) DlPage.audio(m);   // 4.48
        else if (a.equals("atlas()")) PageActivity.open(m, PageActivity.ATLAS);
        else if (a.equals("alphabet()")) PageActivity.open(m, PageActivity.ALPHABET);
        else if (a.equals("measures()")) PageActivity.open(m, PageActivity.MEASURES);
        else if (a.equals("nav()")) m.arrangeNav();   // 4.27: the Living Atlas, kept in the app
        else if (a.startsWith("tools(")) GameActivity.tools(m, a.substring(6, a.length() - 1));
        else PageActivity.open(m, Net.site());
    }

    /** 4.40: Settings › Updates, which looks at once */
    void update() {
        m.show("settings", true);
        Main.Page p = m.pages.get("settings");
        if (p instanceof SettingsPage) { ((SettingsPage) p).open("updates"); ((SettingsPage) p).look(true); }
    }
}
