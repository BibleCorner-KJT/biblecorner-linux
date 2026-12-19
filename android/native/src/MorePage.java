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
        box = new LinearLayout(m); box.setOrientation(LinearLayout.VERTICAL); box.setPadding(K.dp(12), K.dp(12), K.dp(12), K.dp(30));
        TextView brand = m.barTitle("KJT ☦  Bible Corner"); brand.setTextColor(0xfff3c548); brand.setTypeface(Typeface.create(Typeface.SERIF, Typeface.BOLD));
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
            GridLayout g = new GridLayout(m); g.setColumnCount(3);
            for (final Object[] it : bp.chapterTools()) {
                LinearLayout c = new LinearLayout(m); c.setOrientation(LinearLayout.VERTICAL); c.setGravity(Gravity.CENTER); c.setPadding(K.dp(6), K.dp(12), K.dp(6), K.dp(12));
                c.setBackground(K.round(K.card(), 14)); c.setElevation(K.dp(1.5f));
                ImageView im = new ImageView(m); im.setImageResource(m.icon((String) it[0])); im.setImageTintList(ColorStateList.valueOf(K.dark() ? 0xffe0a8d8 : 0xff7a1f6b));
                c.addView(im, new LinearLayout.LayoutParams(K.dp(24), K.dp(24)));
                TextView a = K.text(m, (String) it[1], 13.5f, K.fg(), true); a.setGravity(Gravity.CENTER); a.setPadding(0, K.dp(6), 0, 0); c.addView(a);
                c.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { ((Runnable) it[2]).run(); } });
                c.setForeground(m.getDrawable(android.R.drawable.list_selector_background));
                GridLayout.LayoutParams lp = new GridLayout.LayoutParams(GridLayout.spec(GridLayout.UNDEFINED), GridLayout.spec(GridLayout.UNDEFINED, 1f));
                lp.width = 0; lp.setMargins(K.dp(4), K.dp(4), K.dp(4), K.dp(4));
                g.addView(c, lp);
            }
            box.addView(g);
            LinearLayout sw = K.cardIn(m, box);
            toggle(sw, T.t("Continuous reading"), bp.contOn(), new android.widget.CompoundButton.OnCheckedChangeListener() { public void onCheckedChanged(android.widget.CompoundButton b, boolean on) { bp.setCont(on); } });
            toggle(sw, T.t("Pictures beside the text"), bp.picsOn(), new android.widget.CompoundButton.OnCheckedChangeListener() { public void onCheckedChanged(android.widget.CompoundButton b, boolean on) { bp.setPics(on); } });
        }
        section(T.t("Read and learn"));
        grid(new Object[][]{
            {"ic_cross", T.t("The Church Fathers"), "Their writings, like books", "m.show(\"fathers\", true)"},
            {"ic_dict", T.t("Bible Dictionary"), "Names, places, people", "m.show(\"dict\", true)"},
            {"ic_map", T.t("Bible Maps"), "Places and journeys", "m.show(\"maps\", true)"},
            {"ic_map", T.t("Living Atlas"), "Five thousand years of the land", "atlas()"},
            {"ic_dict", T.t("The alphabet"), "22 letters, and your name in them", "alphabet()"},
            {"ic_today", T.t("You Today"), "God's word for your day", "m.show(\"you\", true)"},
        });
        section(T.t("Daily Helps"));   // 4.8
        grid(new Object[][]{
            {"ic_today", T.t("My Agenda"), "For children: my day, homework, stars", "agenda()"},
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
            {"ic_download", T.t("Downloads and language"), "What the phone keeps", "m.show(\"downloads\", true)"},
            {"ic_more", T.t("Settings"), "Notifications, reading, account", "m.show(\"settings\", true)"},
            {"ic_more", T.t("Bottom bar"), "Choose its four buttons", "nav()"},
            {"ic_refresh", T.t("Look for an update"), "Bible Corner " + Main.VER, "update()"},
            {"ic_heart", T.t("Daily verse post"), "For the website's administrators", "m.show(\"post\", true)"},
        });
        TextView t = K.text(m, "Bible Corner – KJT " + Main.VER + " · biblecorner.com\nPlaces: OpenBible.info (CC BY 4.0) · People: Theographic Bible Metadata (CC BY-SA 4.0) · Maps: Natural Earth", 12, K.dim(), false);
        t.setGravity(Gravity.CENTER); t.setPadding(0, K.dp(18), 0, 0); box.addView(t);
    }

    void toggle(LinearLayout c, String label, boolean on, android.widget.CompoundButton.OnCheckedChangeListener l) {
        android.widget.Switch s = new android.widget.Switch(m); s.setText(label); s.setTextSize(15); s.setTextColor(K.fg()); s.setChecked(on);
        s.setPadding(0, K.dp(8), 0, K.dp(8)); s.setOnCheckedChangeListener(l); c.addView(s);
    }

    void section(String s) { TextView t = K.text(m, s, 14, K.brand(), true); t.setPadding(K.dp(4), K.dp(14), 0, K.dp(6)); box.addView(t); }

    void grid(Object[][] items) {
        GridLayout g = new GridLayout(m); g.setColumnCount(2);
        for (final Object[] it : items) {
            LinearLayout c = new LinearLayout(m); c.setOrientation(LinearLayout.VERTICAL); c.setPadding(K.dp(14), K.dp(14), K.dp(14), K.dp(14));
            c.setBackground(K.round(K.card(), 14)); c.setElevation(K.dp(1.5f));
            ImageView im = new ImageView(m); im.setImageResource(m.icon((String) it[0])); im.setImageTintList(ColorStateList.valueOf(K.dark() ? 0xffe0a8d8 : 0xff7a1f6b));
            c.addView(im, new LinearLayout.LayoutParams(K.dp(26), K.dp(26)));
            TextView a = K.text(m, (String) it[1], 15.5f, K.fg(), true); a.setPadding(0, K.dp(8), 0, 0); c.addView(a);
            c.addView(K.text(m, T.t((String) it[2]), 12.5f, K.dim(), false));
            c.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { act((String) it[3]); } });
            c.setForeground(m.getDrawable(android.R.drawable.list_selector_background));
            GridLayout.LayoutParams lp = new GridLayout.LayoutParams(GridLayout.spec(GridLayout.UNDEFINED), GridLayout.spec(GridLayout.UNDEFINED, 1f));
            lp.width = 0; lp.setMargins(K.dp(5), K.dp(5), K.dp(5), K.dp(5));
            g.addView(c, lp);
        }
        box.addView(g);
    }

    void act(String a) {
        if (a.startsWith("m.show(\"fathers")) m.show("fathers", true);
        else if (a.startsWith("m.show(\"dict")) m.show("dict", true);
        else if (a.startsWith("m.show(\"downloads")) m.show("downloads", true);
        else if (a.startsWith("m.show(\"maps")) m.show("maps", true);
        else if (a.startsWith("m.show(\"")) m.show(a.replaceAll("^m.show\\(\"|\".*$", ""), true);
        else if (a.startsWith("m.openWeb(")) m.openWeb(a.replaceAll("^m.openWeb\\(\"|\"\\)$", ""));
        else if (a.startsWith("update")) update();
        else if (a.equals("agenda()")) GameActivity.tools(m, "agenda");
        else if (a.equals("atlas()")) PageActivity.open(m, PageActivity.ATLAS);
        else if (a.equals("alphabet()")) PageActivity.open(m, PageActivity.ALPHABET);
        else if (a.equals("nav()")) m.arrangeNav();   // 4.27: the Living Atlas, kept in the app
        else if (a.startsWith("tools(")) GameActivity.tools(m, a.substring(6, a.length() - 1));
        else PageActivity.open(m, Net.site());
    }

    void update() {
        if (!Net.online()) { K.toast("Looking for an update needs the internet"); return; }
        K.bg(new K.Work<org.json.JSONObject>() { public org.json.JSONObject run() { return Net.info(true); } }, new K.Done<org.json.JSONObject>() { public void done(org.json.JSONObject i, Throwable e) {
            org.json.JSONObject a = i == null ? null : i.optJSONObject("android");
            if (a != null && Main.newer(a.optString("ver"), Main.VER)) m.offerUpdate(a.optString("ver"), a.optString("url"));
            else K.toast("This is the newest Bible Corner (" + Main.VER + ")");
        } });
    }
}
