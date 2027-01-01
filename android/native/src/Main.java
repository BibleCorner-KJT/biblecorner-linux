/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.Intent;
import android.content.res.ColorStateList;
import android.graphics.Typeface;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.text.TextUtils;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.view.Window;
import android.widget.CheckBox;
import android.widget.FrameLayout;
import android.widget.ImageButton;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;

import org.json.JSONObject;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/** Bible Corner – KJT: a whole app of its own, that works without the internet. */
public class Main extends Activity {
    static final String VER = "4.84";
    static Main live;

    interface Page { View view(); void show(); boolean back(); }

    final Map<String, Page> pages = new HashMap<>();
    final List<String> history = new ArrayList<>();
    FrameLayout content;
    Player player;
    static boolean kjvaTried, helpsTried;   // once each time the app starts, until the books are here
    LinearLayout nav, upd;
    String current;
    static String reopen;

    @Override protected void attachBaseContext(android.content.Context c) { super.attachBaseContext(c); T.screen(this, c); }   // 4.48

    @Override protected void onCreate(Bundle b) {
        Updater.watchApp(getApplication());   // 4.34: a new version is installed when the app is left
        K.init(this);
        Pack.start();   // 4.7: the offline pack: everything works with no internet, even the first time
        setTheme(K.dark() ? android.R.style.Theme_Material_NoActionBar : android.R.style.Theme_Material_Light_NoActionBar);   // 4.0: after the splash
        super.onCreate(b);
        K.act = this; live = this;
        Window w = getWindow();
        w.setStatusBarColor(0xff3e093f); w.setNavigationBarColor(K.dark() ? 0xff17121a : 0xfffbf8fc);
        if (Build.VERSION.SDK_INT >= 26 && !K.dark()) w.getDecorView().setSystemUiVisibility(View.SYSTEM_UI_FLAG_LIGHT_NAVIGATION_BAR);
        LinearLayout root = new LinearLayout(this); root.setOrientation(LinearLayout.VERTICAL); root.setBackgroundColor(K.bg());
        upd = new LinearLayout(this); upd.setOrientation(LinearLayout.HORIZONTAL); upd.setGravity(android.view.Gravity.CENTER_VERTICAL);
        upd.setPaddingRelative(K.dp(14), K.dp(8), K.dp(10), K.dp(8)); upd.setBackgroundColor(K.dark() ? 0xff2a1f2d : 0xfff3e8f1); upd.setVisibility(View.GONE);
        root.addView(upd, new LinearLayout.LayoutParams(-1, -2));   // 4.41: the update bar, as in KJT Finance
        content = new FrameLayout(this);
        root.addView(content, new LinearLayout.LayoutParams(-1, 0, 1));
        player = new Player(this); root.addView(player.view);   // 4.1: the app's own player
        nav = navBar(); root.addView(nav);
        setContentView(root);
        T.direction(getWindow().getDecorView());   // 4.8: Arabic reads from right to left
        show("bible", false);   // the app always opens on the Holy Bible
        Trans.first(this);   // 4.84: about the translation, once for each language
        if (reopen != null) { String r = reopen; reopen = null; show(r, true); return; }   // 4.48: the language was changed
        handle(getIntent());   // 4.3: also the website's addresses (links, notifications, the widget)
        K.ui.postDelayed(new Runnable() { public void run() { firstRun(); } }, 300);
    }

    @Override protected void onNewIntent(Intent i) { super.onNewIntent(i); handle(i); }

    @Override protected void onDestroy() { if (live == this) live = null; super.onDestroy(); }

    void handle(Intent i) {
        if (i == null) return;
        String p = i.getStringExtra("page");
        if ("listen".equals(p)) { show("bible", true); BiblePage bp = (BiblePage) page("bible"); listen(bp.tr, bp.book, bp.ch); }
        else if (p != null) show(p, true);
        else if (i.getData() != null) openUrl(i.getData());
    }

    /** 4.3: an address of the website (from a notification, the verse widget, a shortcut or a link): the app's own page for it */
    void openUrl(Uri u) {
        try {
            String host = u.getHost() == null ? "" : u.getHost(), frag = u.getFragment() == null ? "" : u.getFragment(), path = u.getPath() == null ? "" : u.getPath();
            /* 4.36: a verse sent from the website when you chose "In the Bible Corner app" (the website asks first; the app no longer takes over its links) */
            String kp = u.getQueryParameter("kjt_p"); if (kp != null && !kp.isEmpty()) frag = kp;
            if (!host.endsWith("biblecorner.com") && !host.endsWith("knowingjesus.today")) return;
            java.util.regex.Matcher mm = java.util.regex.Pattern.compile("^/(?:p|read)/([^/]+)/([^/]+)/(\\d+)(?:/(\\d+))?").matcher(frag);
            if (mm.find()) { openPassage(Uri.decode(mm.group(2)), Integer.parseInt(mm.group(3)), mm.group(4) != null ? Integer.parseInt(mm.group(4)) : 0, Uri.decode(mm.group(1))); return; }
            if (path.contains("fun-and-games") || u.getQueryParameter("kg_join") != null || u.getQueryParameter("kg_resume") != null) { PlayActivity.link(this, u); return; }
            String go = u.getQueryParameter("kjt_go"); if (go == null) go = "";
            if (u.getQueryParameter("votd") != null) go = "today";
            switch (go) {
                case "read": case "": if (path.startsWith("/read")) { show("bible", true); return; } break;
                case "listen": { show("bible", true); BiblePage bp = (BiblePage) page("bible"); listen(bp.tr, bp.book, bp.ch); return; }
                case "today": case "study": case "dict": case "pray": case "you": case "church": case "calendar": case "plan": case "fun": case "settings": show(go, true); return;
                case "fathers": show("fathers", true); return;
                case "post": show("post", true); return;
            }
            if ("post".equals(go)) { show("post", true); return; }   // 4.4: the daily verse post
            PageActivity.open(this, u.toString());   // 4.4: any other page of the website, read inside the app
        } catch (Throwable t) {}
    }

    // ---------- the bottom bar: four buttons of your choice around the menu (the logo in the middle) ----------
    final Map<String, View> navItems = new HashMap<>();
    /** 4.28: what can go in the bottom bar: key, label, icon */
    static final String[][] NAV_CHOICES = {{"bible", "Read", "ic_bible"}, {"listen", "Listen", "ic_listen"}, {"today", "Today", "ic_today"}, {"study", "Study", "ic_study"},
        {"dict", "Dictionary", "ic_dict"}, {"maps", "Maps", "ic_map"}, {"fathers", "Church Fathers", "ic_cross"}, {"pray", "Prayer", "ic_heart"},
        {"downloads", "Library", "ic_download"}, {"atlas", "Living Atlas", "ic_map"}, {"alphabet", "The alphabet", "ic_dict"}, {"measures", "Measures and money", "ic_ruler"}, {"fun", "Good Fun", "ic_route"}, {"you", "You Today", "ic_today"}, {"church", "Churches", "ic_pin"}};
    static final String NAV_DEFAULT = "bible,listen,today,study";
    static String[] navChoice(String key) { for (String[] c : NAV_CHOICES) if (c[0].equals(key)) return c; return null; }
    static String[] navOrder() {
        String[] o = K.get("nav", NAV_DEFAULT).split(",");
        if (o.length != 4) o = NAV_DEFAULT.split(",");
        for (int i = 0; i < 4; i++) if (navChoice(o[i]) == null) o[i] = NAV_DEFAULT.split(",")[i];
        return o;
    }
    String moreFrom = "bible";   // the page the menu was opened from (its tools come first in the menu)

    LinearLayout navBar() {
        LinearLayout n = new LinearLayout(this); n.setOrientation(LinearLayout.HORIZONTAL); n.setGravity(Gravity.CENTER_VERTICAL);
        n.setBackgroundColor(K.card()); n.setElevation(K.dp(8));
        n.setPaddingRelative(0, K.dp(4), 0, K.dp(4));
        String[] o = navOrder(); String[][] items = new String[5][];
        for (int i = 0, j = 0; i < 5; i++) {
            if (i == 2) { items[i] = new String[]{"more", "", ""}; continue; }
            String[] c = navChoice(o[j++]); items[i] = new String[]{c[0], T.t(c[1]), c[2]};
        }
        for (final String[] it : items) {
            LinearLayout b = new LinearLayout(this); b.setOrientation(LinearLayout.VERTICAL); b.setGravity(Gravity.CENTER);
            if (it[0].equals("more")) {
                ImageView im = new ImageView(this); im.setImageResource(getResources().getIdentifier("ic_purple", "mipmap", getPackageName()));
                im.setBackground(K.round(0xff3e093f, 30)); im.setPaddingRelative(K.dp(2), K.dp(2), K.dp(2), K.dp(2)); im.setElevation(K.dp(4));
                im.setContentDescription(T.t("Menu"));
                // 4.26: the logo sits whole inside the bar (it was lifted above it and its top was cut off)
                b.addView(im, new LinearLayout.LayoutParams(K.dp(50), K.dp(50)));
            } else {
                ImageView im = new ImageView(this); im.setImageResource(icon(it[2]));
                b.addView(im, new LinearLayout.LayoutParams(K.dp(24), K.dp(24)));
                TextView t = K.text(this, it[1], 11.5f, K.dim(), false); t.setGravity(Gravity.CENTER); b.addView(t);
            }
            b.setOnClickListener(new View.OnClickListener() { public void onClick(View v) {
                if (it[0].equals("listen")) { BiblePage bp = (BiblePage) page("bible"); listen(bp.tr, bp.book, bp.ch); return; }
                if (it[0].equals("atlas")) { PlayActivity.open(Main.this, "atlas", ""); return; }
                if (it[0].equals("alphabet")) { PlayActivity.open(Main.this, "alphabet", ""); return; }
                if (it[0].equals("measures")) { PlayActivity.open(Main.this, "measures", ""); return; }
                show(it[0], true);
            } });
            // 4.28: press and hold the bar to choose its buttons
            b.setOnLongClickListener(new View.OnLongClickListener() { public boolean onLongClick(View v) { arrangeNav(); return true; } });
            if (!it[0].equals("more")) b.setBackgroundResource(android.R.drawable.list_selector_background);
            n.addView(b, new LinearLayout.LayoutParams(0, K.dp(56), 1));
            navItems.put(it[0], b);
        }
        return n;
    }

    /** 4.28: choose the four buttons of the bottom bar (the menu in the middle always stays) */
    void arrangeNav() {
        final String[] o = navOrder();
        String[] rows = new String[5];
        String[] names = {T.t("First button"), T.t("Second button"), T.t("Fourth button"), T.t("Fifth button")};
        for (int i = 0; i < 4; i++) rows[i] = names[i] + ": " + T.t(navChoice(o[i])[1]);
        rows[4] = T.t("As at first");
        new Ask(this).setTitle(T.t("Bottom bar")).setItems(T.all(rows), new android.content.DialogInterface.OnClickListener() { public void onClick(android.content.DialogInterface d, final int slot) {
            if (slot == 4) { K.put("nav", NAV_DEFAULT); rebuildNav(); return; }
            String[] labels = new String[NAV_CHOICES.length]; int cur = 0;
            for (int i = 0; i < NAV_CHOICES.length; i++) { labels[i] = T.t(NAV_CHOICES[i][1]); if (NAV_CHOICES[i][0].equals(o[slot])) cur = i; }
            new Ask(Main.this).setTitle(names[slot]).setSingleChoiceItems(labels, cur, new android.content.DialogInterface.OnClickListener() { public void onClick(android.content.DialogInterface d2, int w) {
                String pick = NAV_CHOICES[w][0];
                for (int i = 0; i < 4; i++) if (o[i].equals(pick)) o[i] = o[slot];   // already in the bar: the two swap places
                o[slot] = pick; K.put("nav", android.text.TextUtils.join(",", o)); d2.dismiss(); rebuildNav(); arrangeNav();
            } }).show();
        } }).setNegativeButton(T.t("Done"), null).show();
    }
    void rebuildNav() {
        ViewGroup parent = (ViewGroup) nav.getParent(); int at = parent.indexOfChild(nav);
        parent.removeView(nav); navItems.clear(); nav = navBar(); parent.addView(nav, at); markNav();
    }

    void markNav() {
        for (Map.Entry<String, View> e : navItems.entrySet()) {
            if (e.getKey().equals("more")) continue;
            LinearLayout b = (LinearLayout) e.getValue();
            int c = e.getKey().equals(current) ? K.brand() : K.dim();
            ((ImageView) b.getChildAt(0)).setImageTintList(ColorStateList.valueOf(c));
            ((TextView) b.getChildAt(1)).setTextColor(c);
        }
    }

    int icon(String name) { return getResources().getIdentifier(name, "drawable", getPackageName()); }

    // ---------- the pages (each made the first time it is opened) ----------
    Page page(String key) {
        Page p = pages.get(key);
        if (p != null) return p;
        switch (key) {
            case "today": p = new TodayPage(this); break;
            case "study": p = new StudyHub(this); break;   // 4.11: My Study and the Bible Study Journey, as two tabs
            case "more": p = new MorePage(this); break;
            case "fathers": p = new LibPage(this); break;
            case "dict": p = new DictPage(this); break;
            case "downloads": p = new DlPage(this); break;
            case "maps": p = new MapPage(this); break;
            case "you": p = new YouPage(this); break;     // 4.2
            case "pray": p = new PrayPage(this); break;   // 4.2
            case "church": p = new ChurchPage(this); break;   // 4.2
            case "fun": p = new FunPage(this); break;   // 4.3
            case "settings": p = new SettingsPage(this); break;   // 4.3
            case "post": p = new PostPage(this); break;   // 4.4
            default: p = new BiblePage(this); key = "bible";
        }
        pages.put(key, p);
        return p;
    }

    void show(String key, boolean remember) {
        if (key.equals("calendar")) { show("today", remember); ((TodayPage) page("today")).calendar(); return; }   // 4.2
        if (key.equals("plan") || key.equals("journey")) { ((StudyHub) page("study")).tab = "journey"; K.put("study_tab", "journey"); key = "study"; }   // 4.11
        T.direction(getWindow().getDecorView());   // 4.8 (the language can change in Downloads)
        Page p = page(key);
        if (key.equals("more") && current != null && !current.equals("more")) moreFrom = current;   // 4.28
        if (current != null && remember && !current.equals(key)) { history.remove(key); history.add(current); }
        current = pages.containsKey(key) ? key : "bible";
        content.removeAllViews();
        View v = p.view();
        if (v.getParent() != null) ((ViewGroup) v.getParent()).removeView(v);
        content.addView(v, new FrameLayout.LayoutParams(-1, -1));
        p.show();
        if (!key.equals("downloads")) K.put("page", key);
        markNav();
    }

    @Override public void onBackPressed() {
        Page p = pages.get(current);
        if (p != null && p.back()) return;
        if (!history.isEmpty()) { String k = history.remove(history.size() - 1); show(k, false); return; }
        moveTaskToBack(true);   // 4.0: the app stays ready (and the website window keeps playing, if it plays)
    }

    /** a small bubble: back to the very verse where you stopped reading */
    void offerContinue() {
        final JSONObject p; try { p = new JSONObject(K.get("place", "{}")); } catch (Throwable t) { return; }
        if (!p.has("book") || !Db.get().bibles().contains(p.optString("tr"))) return;
        final BiblePage b = (BiblePage) page("bible");
        if (p.optString("book").equals(b.book) && p.optInt("ch") == b.ch && p.optInt("v") <= 2) return;
        final LinearLayout card = new LinearLayout(this); card.setGravity(Gravity.CENTER_VERTICAL);
        card.setBackground(K.round(0xf03e093f, 14)); card.setElevation(K.dp(8)); card.setPaddingRelative(K.dp(16), K.dp(6), K.dp(6), K.dp(6));
        TextView t = K.text(this, "Continue reading where you left off: " + K.bookName(p.optString("book"), p.optString("tr")) + " " + p.optInt("ch") + K.cv() + p.optInt("v"), 14, 0xffffffff, false);
        card.addView(t, new LinearLayout.LayoutParams(0, -2, 1));
        android.widget.Button go = new android.widget.Button(this); go.setText(T.t("Continue")); go.setAllCaps(false); go.setTextColor(0xfff3c548); go.setBackgroundResource(android.R.drawable.list_selector_background);
        card.addView(go);
        final FrameLayout.LayoutParams lp = new FrameLayout.LayoutParams(-1, -2, Gravity.BOTTOM); K.margins(lp, K.dp(12), 0, K.dp(12), K.dp(16));
        content.addView(card, lp);
        go.setOnClickListener(new View.OnClickListener() { public void onClick(View v) {
            content.removeView(card);
            b.tr = p.optString("tr"); K.put("tr", b.tr);
            show("bible", true); b.go(p.optString("book"), p.optInt("ch"), 0); b.scrollToVerse(p.optInt("v"));
        } });
        K.ui.postDelayed(new Runnable() { public void run() { content.removeView(card); } }, 10000);
    }

    // ---------- helpers the pages use ----------
    /** a page's top bar: a title (or a widget) and buttons */
    LinearLayout bar(View title, View... buttons) {
        LinearLayout b = new LinearLayout(this); b.setOrientation(LinearLayout.HORIZONTAL); b.setGravity(Gravity.CENTER_VERTICAL);
        b.setBackgroundColor(0xff3e093f); b.setPaddingRelative(K.dp(6), 0, K.dp(4), 0);
        b.addView(title, new LinearLayout.LayoutParams(0, K.dp(56), 1));
        for (View x : buttons) b.addView(x, new LinearLayout.LayoutParams(K.dp(46), K.dp(56)));
        return b;
    }

    TextView barTitle(String s) {
        TextView t = K.text(this, s, 19, 0xffffffff, true); t.setGravity(Gravity.CENTER_VERTICAL); t.setPaddingRelative(K.dp(10), 0, 0, 0);
        t.setSingleLine(true); t.setEllipsize(TextUtils.TruncateAt.END);
        return t;
    }

    ImageButton barButton(String ic, String desc, View.OnClickListener l) {
        ImageButton b = new ImageButton(this); b.setImageResource(icon(ic)); b.setImageTintList(ColorStateList.valueOf(0xffffffff));
        b.setBackgroundResource(android.R.drawable.list_selector_background); b.setContentDescription(desc); b.setOnClickListener(l);
        b.setScaleType(ImageView.ScaleType.CENTER);
        return b;
    }

    /** a page with a bar and something that scrolls under it */
    LinearLayout scrollPage(LinearLayout bar, View inner) {
        LinearLayout p = new LinearLayout(this); p.setOrientation(LinearLayout.VERTICAL); p.setBackgroundColor(K.bg());
        p.addView(bar);
        ScrollView sv = new ScrollView(this); sv.setFillViewport(true); sv.addView(inner);
        p.addView(sv, new LinearLayout.LayoutParams(-1, 0, 1));
        return p;
    }

    void openPassage(String book, int ch, int v, String tr) {
        BiblePage b = (BiblePage) page("bible");
        show("bible", true);
        b.open(book, ch, v, tr);
    }

    void mapChapter(String book, int ch) { show("maps", true); ((MapPage) page("maps")).chapter(book, ch); }
    void mapPlace(String id) { show("maps", true); ((MapPage) page("maps")).place(id); }

    void openDict(String id) { show("dict", true); ((DictPage) page("dict")).open(id); }

    /** the parts that live on the website's pages (Prayer, You Today, Good Fun, Find a Church …), in the app's own website window.
        go: one of the website's places (pray, you, fun, church, calendar, plan, post, settings, listen, read …), or a path starting with / */
    void openWeb(String go) { openWeb(go, ""); }

    void openWeb(String go, String hash) {   // 4.4: no more website window: the app's own screens, or the page inside the app
        String url = go.startsWith("/") ? Net.site() + go : Net.site() + "/read/?kjt_app=1" + (go.length() > 0 ? "&kjt_go=" + go : "");
        openUrl(Uri.parse(url + (hash == null ? "" : hash)));
    }

    /** Listen: the app's own player, at this chapter (4.1) */
    void listen(String tr, String book, int ch) { listen(tr, book, ch, 0); }
    void listen(String tr, String book, int ch, int verse) {
        if (player.active && tr.equals(player.tr) && book.equals(player.book) && ch == player.ch && verse == 0) { player.toggle(); return; }
        player.chapter(tr, book, ch, verse);
    }

    BiblePage bible() { Page p = pages.get("bible"); return p instanceof BiblePage ? (BiblePage) p : null; }

    void link(String href) {
        if (href == null) return;
        java.util.regex.Matcher m = java.util.regex.Pattern.compile("#/(?:p|read)/[^/]+/([^/]+)/(\\d+)(?:/(\\d+))?").matcher(href);
        if (m.find()) { openPassage(Uri.decode(m.group(1)), Integer.parseInt(m.group(2)), m.group(3) != null ? Integer.parseInt(m.group(3)) : 0, "kjva"); return; }
        m = java.util.regex.Pattern.compile("#kd:([\\w-]+)").matcher(href);
        if (m.find()) { openDict(m.group(1)); return; }
        if (href.startsWith("#")) return;
        String url = href.startsWith("http") ? href : Net.site() + (href.startsWith("/") ? "" : "/") + href;
        Uri lu = Uri.parse(url); String lh = lu.getHost() == null ? "" : lu.getHost();
        if (lh.endsWith("biblecorner.com") || lh.endsWith("knowingjesus.today")) { openUrl(lu); return; }   // 4.3: our own pages in the app's own screens
        if (url.startsWith("http")) { PageActivity.open(this, url); return; }
        try { startActivity(new Intent(Intent.ACTION_VIEW, Uri.parse(url))); } catch (Throwable t) {}
    }

    // ---------- the first time: what to keep on the phone ----------
    void firstRun() {
        // 4.0: English and Arabic come inside the app; once, the app offers the rest (other languages, the Church Fathers, the dictionary and maps)
        if (K.get("welcomed", "").length() > 0) { Dl.resume(); background(); try { if (AgendaAlarm.prefs(this).getString(AgendaAlarm.KEY, "[]").length() > 2) AgendaAlarm.set(this, "[]"); } catch (Throwable t) {}   /* 4.60: the agenda is on the website now: no more reminders of it */ return; }
        K.put("welcomed", "1");
        final LinearLayout box = new LinearLayout(this); box.setOrientation(LinearLayout.VERTICAL); box.setPaddingRelative(K.dp(20), K.dp(8), K.dp(20), 0);
        TextView t = K.text(this, T.t("The app keeps the Holy Bible, the Church Fathers, the Bible Dictionary and the Bible Maps on this phone, so you can read them without the internet. Choose your languages:"), 15, K.fg(), false);
        box.addView(t);
        final List<CheckBox> checks = new ArrayList<>();
        String sys = K.lang();
        LinearLayout two = null; String[] all0 = Flags.byName();   // 4.75: two beside each other, with the flags
        for (int i = 0; i < all0.length; i++) {
            if (i % 2 == 0) { two = new LinearLayout(this); box.addView(two, new LinearLayout.LayoutParams(-1, -2)); }
            CheckBox c = new CheckBox(this); Flags.with(c, all0[i]); c.setText(Flags.name(all0[i])); c.setTag(all0[i]); c.setChecked(all0[i].equals("en") || all0[i].equals(Hant.pick()));
            two.addView(c, new LinearLayout.LayoutParams(0, -2, 1f)); checks.add(c);
        }
        if (all0.length % 2 == 1) two.addView(new View(this), new LinearLayout.LayoutParams(0, 1, 1f));
        final CheckBox all = new CheckBox(this); all.setText(T.t("Also the Church Fathers' writings and commentary (about 60 MB)")); all.setChecked(true); box.addView(all);
        ScrollView sv = new ScrollView(this); sv.addView(box);
        new Ask(this).setTitle(K.tm(T.t("Welcome to KJT Bible Corner"))).setView(sv)
            .setPositiveButton(T.t("Download"), new android.content.DialogInterface.OnClickListener() { public void onClick(android.content.DialogInterface d, int w) {
                List<String> langs = new ArrayList<>();
                for (CheckBox c : checks) if (c.isChecked()) { String l = Hant.chosen((String) c.getTag()); if (!langs.contains(l)) langs.add(l); }
                if (langs.isEmpty()) langs.add("en");
                String first = "en"; for (String l : langs) if (!l.equals("en")) { first = l; break; }
                final boolean again = !first.equals(K.lang()); if (again) K.follow(K.lang(), first); K.put("lang", first);
                if (!Net.online()) { K.toast("Downloading needs the internet. Open Downloads in the menu when you are online."); return; }
                final List<String> bibles = new ArrayList<>();
                final List<String> ls = langs; final boolean fathers = all.isChecked();
                K.bg(new K.Work<Boolean>() { public Boolean run() { Net.info(true); for (String l : ls) bibles.add(K.defaultBible(l)); return true; } },
                     new K.Done<Boolean>() { public void done(Boolean r, Throwable e) { Dl.start(bibles, ls, true, fathers); if (again) { reopen = "downloads"; try { player.stop(); } catch (Throwable t) {} recreate(); } else show("downloads", true); } });
            } })
            .setNegativeButton(T.t("Later"), null).show();
    }

    /** now and then: what the website offers, Today with God, your study, and the app's own update */
    void background() {
        lastLook = System.currentTimeMillis();
        if (!Net.online()) return;
        K.bg(new K.Work<JSONObject>() { public JSONObject run() { return Net.info(true); } }, new K.Done<JSONObject>() { public void done(JSONObject i, Throwable e) {
            if (i == null) return;
            if (i.optJSONObject("user") != null) { Study.sync(null); Journey.sync(null); }   // 4.2: the reading journey too
            String d = Db.get().kv("today_" + K.lang());
            long fetched = 0; try { fetched = Long.parseLong(Db.get().kv("today_at_" + K.lang())); } catch (Throwable t) {}
            if (d == null || System.currentTimeMillis() - fetched > 3L * 86400000L) {
                K.bg.execute(new Runnable() { public void run() { List<String> l = new ArrayList<>(); l.add(K.lang()); Dl.today(l); Db.get().setKv("today_at_" + K.lang(), "" + System.currentTimeMillis()); } });
            }
            // 4.5: the King James Version inside the app has 66 books: the deuterocanonical books (the Maccabees and the others) come once from the website

            // 4.6: the Bible Dictionary and the maps (the people and places under each chapter), once, when they are missing
            // (one download for both)
            boolean kj = !Db.get().hasBook("eng-kjv", "1MA") && !kjvaTried, hp = !helpsTried && (!Db.get().file("maps/places.json").exists() || !Db.get().file("dictionary/people.json").exists());
            // 4.38: the meanings of the names (and the people added): once, for a dictionary kept before
            boolean nm = !helpsTried && !hp && Db.get().file("dictionary/people.json").exists() && !Db.get().file("dictionary/names.json").exists();
            if (!Dl.busy && (kj || hp || nm)) {
                kjvaTried = true; helpsTried = true;
                List<String> b = new ArrayList<>(); if (kj) b.add("eng-kjv");
                List<String> l = null; if (hp || nm) { l = new ArrayList<>(); l.add(K.lang()); }
                Dl.start(b, l, hp, false);
            }
            JSONObject a = i.optJSONObject("android");
            if (a != null && newer(a.optString("ver"), VER)) {
                // 4.40: as KJT Finance: no question while you read. The new version is downloaded quietly and installed
                // when you leave the app (when Android still wants a tap, a notification asks for it then);
                // with "Update the app by itself" off, Settings › Updates says it is there, with "Install now"
                Updater.offer(a.optString("ver"), a.optString("url"), a.optString("sha256"));
                if (K.get("auto_update", "1").equals("1")) Updater.start(Main.this, a.optString("url"), true, a.optString("ver"));
                updBar();
            }
        } });
    }

    /** 4.41: as KJT Finance: a slim bar at the top while a new version is there: downloading; ready (it installs
        when you leave the app) with "Install now"; or available with "Update". Nothing pops up over the reading. */
    void updBar() {
        if (android.os.Looper.myLooper() != android.os.Looper.getMainLooper()) { K.ui.post(new Runnable() { public void run() { updBar(); } }); return; }
        if (upd == null) return;
        upd.removeAllViews();
        boolean there = Updater.waiting >= 0 || (Updater.availVer.length() > 0 && newer(Updater.availVer, VER));
        if (!there) { upd.setVisibility(View.GONE); return; }
        String v = Updater.waiting >= 0 ? Updater.waitingVer : Updater.availVer, msg, btn = null;
        if (Updater.waiting >= 0) { msg = String.format(T.t("KJT Bible Corner %s is ready. It installs by itself when you leave the app."), v); btn = T.t("Install now"); }
        else if (Updater.busy) msg = String.format(T.t("Downloading KJT Bible Corner %s…"), v);
        else { msg = String.format(T.t("KJT Bible Corner %s is ready"), v); btn = T.t("Update"); }
        TextView t = K.text(this, msg, 13.5f, K.fg(), false); upd.addView(t, new LinearLayout.LayoutParams(0, -2, 1f));
        if (btn != null) {
            TextView b = K.pill(this, btn, true, new View.OnClickListener() { public void onClick(View x) {
                if (Updater.waiting >= 0) Updater.commitWaiting(Main.this); else if (Updater.availUrl.length() > 0) download(Updater.availVer, Updater.availUrl);
            } });
            LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(-2, -2); K.margins(lp, K.dp(10), 0, 0, 0); upd.addView(b, lp);
        }
        upd.setVisibility(View.VISIBLE);
    }

    static boolean newer(String a, String b) {
        String[] x = a.split("\\."), y = b.split("\\.");
        for (int i = 0; i < Math.max(x.length, y.length); i++) {
            int p = 0, q = 0;
            try { p = i < x.length ? Integer.parseInt(x[i]) : 0; } catch (Throwable t) {}
            try { q = i < y.length ? Integer.parseInt(y[i]) : 0; } catch (Throwable t) {}
            if (p != q) return p > q;
        }
        return false;
    }

    void offerUpdate(final String ver, final String url) {
        new Ask(this).setTitle("KJT Bible Corner " + ver).setMessage(T.t("A new version of the app is ready. Install it now?"))
            .setPositiveButton(T.t("Install"), new android.content.DialogInterface.OnClickListener() { public void onClick(android.content.DialogInterface d, int w) {
                download(ver, url);
            } })
            .setNegativeButton(T.t("Not now"), new android.content.DialogInterface.OnClickListener() { public void onClick(android.content.DialogInterface d, int w) { K.put("skip_update", ver); K.put("skip_at", "" + System.currentTimeMillis()); } })   // 4.34: asked again two days later (before: never again for that version)
            .show();
    }

    /** 4.14: the download of a new version, with a bar: how far it has come, in megabytes; it can be hidden
        (it goes on, and the notifications show it too) */
    void download(String ver, String url) {
        LinearLayout box = new LinearLayout(this); box.setOrientation(LinearLayout.VERTICAL); box.setPaddingRelative(K.dp(22), K.dp(16), K.dp(22), K.dp(6));
        final android.widget.ProgressBar bar = new android.widget.ProgressBar(this, null, android.R.attr.progressBarStyleHorizontal);
        bar.setMax(100); bar.setIndeterminate(true);
        final TextView line = K.text(this, T.t("Starting…"), 14, K.fg(), false); line.setPaddingRelative(0, K.dp(10), 0, 0);
        box.addView(bar, new LinearLayout.LayoutParams(-1, -2)); box.addView(line);
        final AlertDialog d = new Ask(this).setTitle(T.t("Downloading the new version…") + " " + ver).setView(box)
            .setNegativeButton(T.t("Hide"), null).create();
        d.setCanceledOnTouchOutside(false);
        Updater.watch = new Updater.Watch() {
            public void progress(int pct, long got, long len) {
                if (pct < 0) { bar.setIndeterminate(true); line.setText(got > 0 ? Updater.mb(got) : T.t("Starting…")); }
                else { bar.setIndeterminate(false); bar.setProgress(pct); line.setText(pct + "%  ·  " + Updater.mb(got) + (len > 0 ? " / " + Updater.mb(len) : "")); }
            }
            public void end(String how) {
                Updater.watch = null;
                try { d.dismiss(); } catch (Throwable t) {}
                if ("fail".equals(how)) K.toast(T.t("The new version could not be downloaded. Please try again later."));
                else K.toast(T.t("Downloaded. Android now asks you to install it."));
            }
        };
        d.show();
        Updater.start(this, url);
    }

    @Override public void onRequestPermissionsResult(int code, String[] perms, int[] res) {
        super.onRequestPermissionsResult(code, perms, res);
        if (code == SettingsPage.NOTE_ASK && pages.get("settings") != null) { ((SettingsPage) pages.get("settings")).schedule(); ((SettingsPage) pages.get("settings")).show(); }
        if (code == ChurchPage.LOC_ASK && pages.get("church") != null) { boolean ok = false; for (int r : res) if (r == android.content.pm.PackageManager.PERMISSION_GRANTED) ok = true; ((ChurchPage) pages.get("church")).permission(ok); }
    }

    @Override protected void onResume() {
        super.onResume(); K.act = this; T.direction(getWindow().getDecorView()); updBar(); if ("fun".equals(current) && pages.get("fun") != null) pages.get("fun").show();
        // 4.34: back in the app: it looks for a new version again (at most every half hour)
        if (System.currentTimeMillis() - lastLook > 30 * 60000L && lastLook > 0) background();
        lastLook = Math.max(lastLook, 1);
    }
    long lastLook = 0;
}
