/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.graphics.Typeface;
import android.text.SpannableStringBuilder;
import android.text.style.ForegroundColorSpan;
import android.text.style.RelativeSizeSpan;
import android.text.style.StyleSpan;
import android.text.style.SuperscriptSpan;
import android.view.Gravity;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.TextView;

import org.json.JSONArray;
import org.json.JSONObject;

import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.List;
import java.util.Locale;

/** Today with God: the verse of the day, the day in the Church and its readings, read from the Bibles on the phone. */
final class TodayPage implements Main.Page {
    final Main m;
    final LinearLayout root, box;
    final TextView title;
    final Calendar day = Calendar.getInstance();

    TodayPage(Main m) {
        this.m = m;
        title = m.barTitle(T.t("Today with God"));
        box = new LinearLayout(m); box.setOrientation(LinearLayout.VERTICAL); box.setPaddingRelative(K.dp(12), K.dp(12), K.dp(12), K.dp(30));
        root = m.scrollPage(m.bar(title,
            m.barButton("ic_prev", T.t("The day before"), new View.OnClickListener() { public void onClick(View v) { day.add(Calendar.DAY_OF_MONTH, -1); show(); } }),
            m.barButton("ic_today", T.t("Today"), new View.OnClickListener() { public void onClick(View v) { day.setTimeInMillis(System.currentTimeMillis()); show(); } }),
            m.barButton("ic_list", T.t("The Church calendar"), new View.OnClickListener() { public void onClick(View v) { calendar(); } }),
            m.barButton("ic_next", T.t("The day after"), new View.OnClickListener() { public void onClick(View v) { day.add(Calendar.DAY_OF_MONTH, 1); show(); } })), box);
    }

    public View view() { return root; }
    public boolean back() { return false; }

    String bibleFor(String book) {
        for (String t : new String[]{K.get("tr", ""), K.defaultBible(K.lang()), "eng-kjv"}) if (t.length() > 0 && Db.get().findBook(t, book) != null) return t;
        for (String t : Db.get().bibles()) if (Db.get().findBook(t, book) != null) return t;
        return null;
    }

    LinearLayout card(String head, String icon) {
        LinearLayout c = new LinearLayout(m); c.setOrientation(LinearLayout.VERTICAL);
        c.setBackground(K.round(K.dark() ? 0xff241c28 : 0xfffffbf0, 14)); c.setElevation(K.dp(1.5f));
        c.setPaddingRelative(K.dp(16), K.dp(14), K.dp(16), K.dp(14));
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(-1, -2); K.margins(lp, 0, 0, 0, K.dp(12));
        box.addView(c, lp);
        if (head != null) {
            LinearLayout h = new LinearLayout(m); h.setGravity(Gravity.CENTER_VERTICAL);
            if (icon != null) { android.widget.ImageView im = new android.widget.ImageView(m); im.setImageResource(m.icon(icon)); im.setImageTintList(android.content.res.ColorStateList.valueOf(0xff7a1f6b)); LinearLayout.LayoutParams ip = new LinearLayout.LayoutParams(K.dp(20), K.dp(20)); K.margins(ip, 0, 0, K.dp(10), 0); h.addView(im, ip); }
            TextView t = K.text(m, head, 18, K.brand(), true); t.setTypeface(K.read(T.rtl(), true)); h.addView(t);
            c.addView(h);
        }
        return c;
    }

    TextView line(LinearLayout c, CharSequence s, float sp, int color) {
        TextView t = new TextView(m); t.setText(s instanceof String ? T.t((String) s) : s); t.setTextSize(sp); t.setTextColor(color); t.setPaddingRelative(0, K.dp(6), 0, 0); t.setTextIsSelectable(true);
        c.addView(t); return t;
    }

    public void show() {
        box.removeAllViews();
        String iso = new SimpleDateFormat("yyyy-MM-dd", Locale.US).format(day.getTime());
        title.setText(new SimpleDateFormat("EEE d MMM yyyy", T.locale()).format(day.getTime()));
        final JSONObject hy = Hymns.of(day);   // 4.62: the hymn of Christmas or Pascha, in its season
        if (hy != null) {
            LinearLayout c = card(Hymns.say(hy, "title"), "ic_cross");
            final String ht = Hymns.say(hy, "text"), hn = Hymns.say(hy, "title");
            TextView by = new TextView(m); by.setText(Hymns.say(hy, "by")); by.setTextSize(13); by.setTextColor(K.dim()); by.setPaddingRelative(0, K.dp(4), 0, K.dp(4)); c.addView(by);
            TextView t = new TextView(m); t.setText(ht); t.setTextColor(K.fg()); t.setTextIsSelectable(true); K.reading(t, ht, 19, true); c.addView(t);
            c.addView(K.pill(m, T.t("↗ Share"), false, new View.OnClickListener() { public void onClick(View x) { Share.text(m, hn + "\n\n" + ht + "\n\nbiblecorner.com"); } }), new LinearLayout.LayoutParams(-2, -2));
        }
        JSONObject d = dayData(iso);
        if (d == null && Net.online() && !iso.equals(asked)) { asked = iso; fetchFrom(day, new Runnable() { public void run() { if (root.isAttachedToWindow()) show(); } }); }
        if (d == null) {
            LinearLayout c = card(T.t("Today with God"), "ic_cross");
            line(c, "This day is not on this phone yet. It comes with the internet: the app keeps the next two months each time it can reach the website.", 15, K.dim());
            if (Net.online()) K.bg(new K.Work<Boolean>() { public Boolean run() { List<String> l = new java.util.ArrayList<>(); l.add(K.lang()); Dl.today(l); return true; } },
                new K.Done<Boolean>() { public void done(Boolean r, Throwable e) { if (Db.get().kvJson("today_" + K.lang()).optJSONArray("days") != null && root.isAttachedToWindow()) showOnce(); } });
            return;
        }
        LinearLayout head = card(d.optString("title", d.optString("feast", "")), "ic_cross");
        if (d.optString("feast").length() > 0) { TextView t = line(head, d.optString("feast"), 16, K.dark() ? 0xffff9a9a : 0xff8a1f2b); t.setTypeface(Typeface.DEFAULT_BOLD); }
        if (d.optString("fast").length() > 0) line(head, "🍃 " + d.optString("fast"), 15, K.dark() ? 0xffb5d68a : 0xff4f6b2a);
        if (d.optString("saints").length() > 0) line(head, d.optString("saints"), 14, K.dim());
        final JSONObject v = d.optJSONObject("votd");
        if (v != null) {
            LinearLayout c = card(T.t("Verse of the day"), "ic_heart");
            String book = v.optString("book"); String tr = bibleFor(book);
            if (tr != null && !tr.equals(K.get("tr", "")) && !tr.equals(K.defaultBible(K.lang())) && !tr.equals("eng-kjv") && v.optString("text").length() > 0) tr = null;   // 4.76: a book the reader's Bible lacks: the English words that came with the day
            int[] n1 = Commentary.map(Commentary.scheme(tr), book, v.optInt("c"), v.optInt("v1")), n2 = Commentary.map(Commentary.scheme(tr), book, v.optInt("c"), Math.max(v.optInt("v2"), v.optInt("v1")));   // 4.67: in this Bible's own numbers
            int c1 = n1[0], v1 = n1[1], v2 = n2[0] == c1 ? Math.max(n2[1], v1) : v1;
            StringBuilder s = new StringBuilder();
            if (tr != null) for (Object[] r : Db.get().passage(tr, book, c1, v1, c1, v2)) { if (s.length() > 0) s.append(' '); s.append(K.bare(K.strip((String) r[2]))); }
            if (s.length() == 0 && (tr == null || K.lang().equals("en"))) s.append(K.strip(v.optString("text")));
            if (s.length() > 0) { TextView t = line(c, T.q(s.toString()), 19, K.fg()); K.reading(t, s, 21, true); }
            final String ref = K.ltr(K.bookName(book, tr) + " " + c1 + K.cv() + v1 + (v2 > v1 ? "–" + v2 : "")), words = s.toString();
            refButton(c, ref, book, c1, v1);
            if (words.length() > 0) {   // 4.5: share the verse of the day
                LinearLayout row = new LinearLayout(m);
                row.addView(K.pill(m, T.t("↗ Share"), false, new View.OnClickListener() { public void onClick(View x) { Share.text(m, "“" + words + "”\n— " + ref + "\n\nbiblecorner.com"); } }));
                row.addView(K.pill(m, T.t("🖼 As a picture"), false, new View.OnClickListener() { public void onClick(View x) { Share.picture(m, words, ref); } }));
                c.addView(row);
            }
        }
        JSONArray rd = d.optJSONArray("readings");
        if (rd != null && rd.length() > 0) {
            LinearLayout c = card(T.t("The readings of the day"), "ic_bible");
            for (int i = 0; i < rd.length(); i++) {
                JSONObject r = rd.optJSONObject(i); JSONArray refs = r.optJSONArray("refs");
                if (refs != null) for (int k = 0; k < refs.length(); k++) reading(c, r, refs.optJSONArray(k));
            }
        }
        JSONArray news = d.optJSONArray("news");
        if (news != null && news.length() > 0) {
            LinearLayout c = card("Coming soon", "ic_today");
            for (int i = 0; i < news.length(); i++) { JSONArray n = news.optJSONArray(i); line(c, ("fast".equals(n.optString(0)) ? "🍃 " : "✦ ") + n.optString(1) + (n.optString(2).length() > 0 ? " — " + T.t("until") + " " + n.optString(2) : ""), 15, K.fg()); }
        }
    }

    boolean once;
    void showOnce() { if (once) return; once = true; show(); }

    void refButton(LinearLayout c, String label, final String book, final int ch, final int v) {
        TextView b = K.text(m, label + "  →", 15, K.accent(), true); b.setPaddingRelative(0, K.dp(10), 0, K.dp(2));
        b.setOnClickListener(new View.OnClickListener() { public void onClick(View x) { m.openPassage(book, ch, v, null); } });
        c.addView(b);
    }

    void reading(LinearLayout c, JSONObject r, JSONArray ref) {
        if (ref == null) return;
        final String book = ref.optString(0), tr = bibleFor(book);
        final int[] n1 = Commentary.map(Commentary.scheme(tr), book, ref.optInt(1), ref.optInt(2)), n2 = Commentary.map(Commentary.scheme(tr), book, ref.optInt(3), ref.optInt(4));   // 4.67
        final int c1 = n1[0], v1 = n1[1], c2 = n2[0], v2 = n2[1];
        String label = K.ltr(r.optString("src") + (r.optString("desc").length() > 0 ? " (" + r.optString("desc") + ")" : "") + " — " + K.bookName(book, tr) + " " + c1 + K.cv() + v1
                + (c2 == c1 ? (v2 != v1 ? "–" + v2 : "") : "–" + c2 + K.cv() + v2));
        final TextView head = K.text(m, "▸ " + label, 15.5f, K.brand(), true); head.setPaddingRelative(0, K.dp(12), 0, K.dp(2));
        final TextView body = new TextView(m); body.setTextColor(K.fg()); body.setTextIsSelectable(true);
        SpannableStringBuilder s = new SpannableStringBuilder();
        List<Object[]> rows = tr != null ? Db.get().passage(tr, book, c1, v1, c2, v2) : new java.util.ArrayList<Object[]>();
        for (Object[] x : rows) {
            int a = s.length(); s.append(c2 != c1 ? x[0] + K.cv() + x[1] : "" + x[1]).append(" ");
            s.setSpan(new SuperscriptSpan(), a, s.length(), 0); s.setSpan(new RelativeSizeSpan(0.62f), a, s.length(), 0); s.setSpan(new ForegroundColorSpan(0xff2b8a7e), a, s.length(), 0); s.setSpan(new StyleSpan(Typeface.BOLD), a, s.length(), 0);
            s.append(K.bare(K.strip((String) x[2]))).append(" ");
        }
        if (rows.isEmpty()) s.append(T.t("This book is not in the Bibles on this phone. Open the menu, then Downloads."));
        body.setText(s); K.reading(body, s, 19, false);
        final boolean open = r.optBoolean("main") || r.optInt("main") == 1;
        body.setVisibility(open ? View.VISIBLE : View.GONE);
        head.setText(T.arrows((open ? "▾ " : "▸ ") + label));
        final String lab = label;
        head.setOnClickListener(new View.OnClickListener() { public void onClick(View x) { boolean o = body.getVisibility() != View.VISIBLE; body.setVisibility(o ? View.VISIBLE : View.GONE); head.setText(T.arrows((o ? "▾ " : "▸ ") + lab)); } });
        c.addView(head); c.addView(body);
        TextView go = K.text(m, T.t("Read in the Holy Bible  →"), 14, K.accent(), true); go.setPaddingRelative(0, K.dp(6), 0, K.dp(4));
        go.setOnClickListener(new View.OnClickListener() { public void onClick(View x) { m.openPassage(book, c1, v1, tr); } });
        c.addView(go);
    }

    // ---------- 4.2: the Church calendar: any month, its great feasts marked; a day opens Today with God ----------
    String asked = "";

    /** a day: from the coming days kept on the phone, or from the months fetched for the calendar */
    JSONObject dayData(String iso) {
        for (String k : new String[]{"today_" + K.lang(), "today_en"}) {
            JSONArray days = Db.get().kvJson(k).optJSONArray("days");
            if (days != null) for (int i = 0; i < days.length(); i++) if (iso.equals(days.optJSONObject(i).optString("date"))) return days.optJSONObject(i);
            if (Db.get().kvJson(k).length() > 0) break;
        }
        JSONObject more = Db.get().kvJson("today_more_" + K.lang());
        JSONObject x = more.optJSONObject(iso);
        if (x == null) x = Pack.day(K.lang(), iso);   // 4.7: about two years inside the app
        if (x == null) x = Pack.day("en", iso);
        return x;
    }

    void fetchFrom(Calendar from, final Runnable then) {
        final String lg = K.lang(), f = new SimpleDateFormat("yyyy-MM-dd", Locale.US).format(from.getTime());
        K.bg(new K.Work<Boolean>() { public Boolean run() throws Exception {
            JSONObject r = Net.ajax("kjtb_desk", Net.map("op", "today", "lang", lg, "days", "42", "from", f), null);
            if (!r.optBoolean("success")) return false;
            JSONObject more = new JSONObject(Db.get().kvJson("today_more_" + lg).toString());
            JSONArray days = r.getJSONObject("data").optJSONArray("days");
            for (int i = 0; days != null && i < days.length(); i++) more.put(days.getJSONObject(i).optString("date"), days.getJSONObject(i));
            if (more.length() > 800) {   // keep it small: the newest months
                List<String> ks = new java.util.ArrayList<>(); java.util.Iterator<String> it = more.keys(); while (it.hasNext()) ks.add(it.next());
                java.util.Collections.sort(ks); for (int i = 0; i < ks.size() - 800; i++) more.remove(ks.get(i));
            }
            Db.get().setKv("today_more_" + lg, more.toString());
            return true;
        } }, new K.Done<Boolean>() { public void done(Boolean ok, Throwable e) { if (Boolean.TRUE.equals(ok) && then != null) then.run(); } });
    }

    static final String[] MONTHS = {"January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"};

    void calendar() {
        final Calendar mon = (Calendar) day.clone(); mon.set(Calendar.DAY_OF_MONTH, 1);
        final LinearLayout box2 = new LinearLayout(m); box2.setOrientation(LinearLayout.VERTICAL); box2.setPaddingRelative(K.dp(12), K.dp(8), K.dp(12), K.dp(8));
        final android.app.AlertDialog[] dlg = new android.app.AlertDialog[1];
        final Runnable[] draw = new Runnable[1];
        draw[0] = new Runnable() { public void run() {
            box2.removeAllViews();
            LinearLayout hd = new LinearLayout(m); hd.setGravity(Gravity.CENTER_VERTICAL);
            TextView pv = K.text(m, "‹", 28, K.brand(), true), nx = K.text(m, "›", 28, K.brand(), true);
            pv.setPaddingRelative(K.dp(14), 0, K.dp(14), 0); nx.setPaddingRelative(K.dp(14), 0, K.dp(14), 0);
            TextView t = K.text(m, T.t(MONTHS[mon.get(Calendar.MONTH)]) + " " + mon.get(Calendar.YEAR), 18, K.fg(), true); t.setGravity(Gravity.CENTER);
            pv.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { mon.add(Calendar.MONTH, -1); draw[0].run(); } });
            nx.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { mon.add(Calendar.MONTH, 1); draw[0].run(); } });
            hd.addView(pv); hd.addView(t, new LinearLayout.LayoutParams(0, -2, 1)); hd.addView(nx); box2.addView(hd);
            android.widget.GridLayout g = new android.widget.GridLayout(m); g.setColumnCount(7);
            String[] wd = {T.t("Mon"), T.t("Tue"), T.t("Wed"), T.t("Thu"), T.t("Fri"), T.t("Sat"), T.t("Sun")};
            for (String w : wd) { TextView x = K.text(m, w, 12, K.dim(), false); x.setGravity(Gravity.CENTER); g.addView(x, cell()); }
            int first = (mon.get(Calendar.DAY_OF_WEEK) + 5) % 7, n = mon.getActualMaximum(Calendar.DAY_OF_MONTH);
            for (int i = 0; i < first; i++) g.addView(new View(m), cell());
            String prefix = new SimpleDateFormat("yyyy-MM-", Locale.US).format(mon.getTime()), todayIso = new SimpleDateFormat("yyyy-MM-dd", Locale.US).format(new java.util.Date());
            int have = 0;
            for (int dd = 1; dd <= n; dd++) {
                final int dn = dd; String iso = prefix + (dd < 10 ? "0" : "") + dd;
                JSONObject x = dayData(iso); if (x != null) have++;
                boolean feast = x != null && (x.optString("icon").length() > 0 || x.optInt("level") >= 7);
                boolean fast = x != null && x.optString("fast").length() > 0;
                TextView c = K.text(m, "" + dd + (feast ? "\n✦" : fast ? "\n·" : "\n "), 15, feast ? (K.dark() ? 0xffff9a9a : 0xff8a1f2b) : K.fg(), feast);
                c.setGravity(Gravity.CENTER); c.setPaddingRelative(0, K.dp(6), 0, K.dp(4));
                if (iso.equals(todayIso)) c.setBackground(K.round(K.sel(), 10));
                c.setOnClickListener(new View.OnClickListener() { public void onClick(View v) {
                    day.setTime(mon.getTime()); day.set(Calendar.DAY_OF_MONTH, dn); if (dlg[0] != null) dlg[0].dismiss(); show();
                } });
                g.addView(c, cell());
            }
            box2.addView(g);
            TextView key = K.text(m, T.t("✦ great feast   · fast day"), 12.5f, K.dim(), false); key.setPaddingRelative(K.dp(4), K.dp(8), 0, 0); box2.addView(key);
            if (have < 28 && Net.online() && !prefix.equals(asked)) { asked = prefix; fetchFrom(mon, draw[0]); }
        } };
        draw[0].run();
        dlg[0] = new Ask(m).setTitle(T.t("The Church calendar")).setView(box2).setNegativeButton(T.t("Close"), null).show();
    }

    android.widget.GridLayout.LayoutParams cell() {
        android.widget.GridLayout.LayoutParams lp = new android.widget.GridLayout.LayoutParams(android.widget.GridLayout.spec(android.widget.GridLayout.UNDEFINED), android.widget.GridLayout.spec(android.widget.GridLayout.UNDEFINED, 1f));
        lp.width = 0; return lp;
    }
}
