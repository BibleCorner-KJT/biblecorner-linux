/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.app.AlertDialog;
import android.content.DialogInterface;
import android.graphics.Typeface;
import android.view.Gravity;
import android.view.View;
import android.widget.Button;
import android.widget.CheckBox;
import android.widget.CompoundButton;
import android.widget.GridLayout;
import android.widget.HorizontalScrollView;
import android.widget.LinearLayout;
import android.widget.ProgressBar;
import android.widget.TextView;

import org.json.JSONObject;

import java.util.List;

/** 4.2 · Bible Study Journey: today and your plan, the books, the milestones, the reading plans and the settings. */
final class JourneyPage implements Main.Page {
    final Main m;
    final LinearLayout root, box;
    String tab;
    static final String[][] TABS = {{"today", "Today"}, {"books", "Books"}, {"milestones", "Milestones"}, {"plans", "Reading plans"}, {"settings", "Settings"}};
    static final int WINE = 0xff6d1530;

    JourneyPage(Main m) {
        this.m = m; Journey.init();
        tab = K.get("journey_tab", "today");
        box = new LinearLayout(m); box.setOrientation(LinearLayout.VERTICAL); box.setPaddingRelative(K.dp(14), K.dp(12), K.dp(14), K.dp(40));
        root = m.scrollPage(m.bar(m.barTitle(T.t("Bible Study Journey"))), box);
        Journey.listeners.add(new Journey.Listener() { public void changed() { if (root.isAttachedToWindow()) fill(); } });
    }

    public View view() { return root; }
    public boolean back() { if (!tab.equals("today")) { go("today"); return true; } return false; }
    public void show() { fill(); Journey.sync(null); }

    void go(String t) { tab = t; K.put("journey_tab", t); fill(); View p = (View) box.getParent(); if (p instanceof android.widget.ScrollView) ((android.widget.ScrollView) p).scrollTo(0, 0); }

    TextView lab(CharSequence s, float sp, int color, boolean bold) { TextView t = K.text(m, "", sp, color, bold); t.setText(K.cx(T.t(s))); return t; }

    LinearLayout card() { LinearLayout c = K.cardIn(m, box); return c; }

    Button btn(String s, boolean main, View.OnClickListener l) {
        Button b = K.pill(m, s, main, l); if (main) { b.setBackground(K.round(WINE, 22)); b.setTextColor(0xffffffff); }
        return b;
    }

    void openChapter(String k) { String[] p = k.split("\\."); m.openPassage(p[0], Integer.parseInt(p[1]), 0, null); }

    void fill() {
        box.removeAllViews();
        Journey.Stats st = Journey.stats(); JSONObject S = Journey.S;
        LinearLayout hero = new LinearLayout(m); hero.setGravity(Gravity.CENTER_VERTICAL); hero.setPaddingRelative(K.dp(16), K.dp(14), K.dp(16), K.dp(14));
        android.graphics.drawable.GradientDrawable g = new android.graphics.drawable.GradientDrawable(android.graphics.drawable.GradientDrawable.Orientation.TL_BR, new int[]{0xff6d1530, 0xff8f1d3a, 0xff1f5e63});
        g.setCornerRadius(K.dp(18)); hero.setBackground(g);
        TextView cross = lab("☦", 30, 0xfff3c548, true); cross.setGravity(Gravity.CENTER); cross.setBackground(K.round(0x2effffff, 26));
        hero.addView(cross, new LinearLayout.LayoutParams(K.dp(52), K.dp(52)));
        LinearLayout tx = new LinearLayout(m); tx.setOrientation(LinearLayout.VERTICAL); tx.setPaddingRelative(K.dp(14), 0, 0, 0);
        TextView h = lab(T.t("Bible Study Journey"), 20, 0xffffffff, true); h.setTypeface(K.read(T.rtl(), true)); tx.addView(h);
        String line = Journey.pct(st.read, st.total) + "% of the Holy Bible · " + st.read + " / " + st.total;
        if (Journey.settings().optBoolean("streaks", true) && st.streak > 0) line += " · 🔥 " + st.streak + " days in a row";
        tx.addView(lab(line, 14, 0xffffffff, false));
        tx.addView(lab(Study.user() != null ? "☁ Kept in step with your account" : "Saved on this phone only. Sign in (Study) to keep it on all your devices.", 12, 0xddffffff, false));
        hero.addView(tx, new LinearLayout.LayoutParams(0, -2, 1));
        box.addView(hero);
        HorizontalScrollView hs = new HorizontalScrollView(m); hs.setHorizontalScrollBarEnabled(false);
        LinearLayout tabs = new LinearLayout(m); tabs.setPaddingRelative(0, K.dp(10), 0, K.dp(4));
        for (final String[] t : TABS) {
            boolean on = t[0].equals(tab);
            TextView b = lab(t[1], 14, on ? 0xffffffff : K.fg(), on); b.setPaddingRelative(K.dp(14), K.dp(7), K.dp(14), K.dp(7));
            b.setBackground(K.round(on ? WINE : K.card(), 18));
            b.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { go(t[0]); } });
            LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(-2, -2); K.margins(lp, 0, 0, K.dp(6), 0); tabs.addView(b, lp);
        }
        hs.addView(tabs); box.addView(hs);
        if (tab.equals("books")) books(st); else if (tab.equals("milestones")) milestones(); else if (tab.equals("plans")) plans(); else if (tab.equals("settings")) settings(); else today(st);
    }

    View stat(String n, String t) {
        LinearLayout b = new LinearLayout(m); b.setOrientation(LinearLayout.VERTICAL); b.setGravity(Gravity.CENTER); b.setPaddingRelative(K.dp(4), K.dp(10), K.dp(4), K.dp(10));
        b.setBackground(K.round(K.dark() ? 0xff2a2018 : 0xfffffaf0, 14));
        TextView a = lab(n, 21, K.dark() ? 0xffffb3c4 : WINE, true); a.setTypeface(Typeface.create(Typeface.SERIF, Typeface.BOLD)); a.setGravity(Gravity.CENTER); b.addView(a);
        TextView c = lab(t, 12, K.dim(), false); c.setGravity(Gravity.CENTER); b.addView(c);
        return b;
    }

    GridLayout.LayoutParams cell() {
        GridLayout.LayoutParams lp = new GridLayout.LayoutParams(GridLayout.spec(GridLayout.UNDEFINED), GridLayout.spec(GridLayout.UNDEFINED, 1f));
        lp.width = 0; K.margins(lp, K.dp(4), K.dp(4), K.dp(4), K.dp(4)); return lp;
    }

    void today(Journey.Stats st) {
        JSONObject S = Journey.S; final String[] sn = Journey.season();
        if (sn != null) {
            LinearLayout c = card(); c.addView(lab(sn[0], 17, K.brand(), true)); c.addView(K.para(m, sn[1], 15, K.fg()));
            JSONObject p = S.optJSONObject("plan");
            if (p == null || !p.optString("id").equals(sn[2])) c.addView(btn(T.t("Begin") + ": " + T.t(Journey.plan(sn[2])[2]), true, new View.OnClickListener() { public void onClick(View v) { begin(sn[2]); } }));
        }
        GridLayout g = new GridLayout(m); g.setColumnCount(3);
        g.addView(stat(Journey.pct(st.read, st.total) + "%", "of the Holy Bible"), cell());
        g.addView(stat(Journey.pct(st.ot[0], st.ot[1]) + "%", T.t("Old Testament")), cell());
        g.addView(stat(Journey.pct(st.nt[0], st.nt[1]) + "%", T.t("New Testament")), cell());
        if (Journey.settings().optBoolean("streaks", true)) g.addView(stat("" + st.streak, st.streak == 1 ? "day in a row" : "days in a row"), cell());
        else g.addView(stat("" + st.chapters, "chapters read"), cell());
        g.addView(stat("" + st.days, st.days == 1 ? "reading day" : "reading days"), cell());
        g.addView(stat("" + st.chapters, "chapters read"), cell());
        box.addView(g);
        Journey.PlanStatus ps = Journey.planStatus();
        LinearLayout c = card();
        if (ps != null) {
            String[] P = Journey.plan(ps.id);
            c.addView(lab(P[1] + " " + T.t(P[2]) + " · day " + (ps.day + 1) + " / " + P[3], 16, K.dark() ? 0xffffb3c4 : WINE, true));
            ProgressBar pb = new ProgressBar(m, null, android.R.attr.progressBarStyleHorizontal); pb.setMax(Math.max(1, ps.total)); pb.setProgress(ps.done); c.addView(pb);
            c.addView(lab(ps.complete ? "Plan complete. Glory to God!" : "Today's reading:", 13, K.dim(), false));
            if (!ps.complete) {
                LinearLayout chips = new LinearLayout(m); chips.setOrientation(LinearLayout.VERTICAL);
                for (final String k : ps.today) {
                    boolean done = Journey.isRead(k);
                    TextView t = lab((done ? "✓ " : "○ ") + Journey.label(k), 15.5f, done ? (K.dark() ? 0xff9fd59a : 0xff2e7d32) : K.accent(), true); t.setPaddingRelative(0, K.dp(6), 0, K.dp(6));
                    t.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { openChapter(k); } });
                    chips.addView(t);
                }
                c.addView(chips);
            }
            if (ps.behind > 0) c.addView(K.para(m, ps.behind + " earlier chapters still to read. No worries: take them at your own pace. God is patient with us.", 13, K.dim()));
            List<String> all = new java.util.ArrayList<>(); for (List<String> x : ps.parts) all.addAll(x);
            final String nx = Journey.nextUnread(all);
            if (nx != null) c.addView(btn(T.f("Continue with %s", Journey.label(nx)) + " →", true, new View.OnClickListener() { public void onClick(View v) { openChapter(nx); } }));
        } else {
            c.addView(lab("Read the whole Bible, one chapter at a time", 16, K.dark() ? 0xffffb3c4 : WINE, true));
            c.addView(K.para(m, "Choose a reading plan, or simply continue from where you are. Tap “Mark as read” under each chapter.", 14, K.dim()));
            final String nu = Journey.nextUnread(null);
            if (nu != null) c.addView(btn(T.f("Continue with %s", Journey.label(nu)) + " →", true, new View.OnClickListener() { public void onClick(View v) { openChapter(nu); } }));
            c.addView(btn("Choose a reading plan", false, new View.OnClickListener() { public void onClick(View v) { go("plans"); } }));
        }
        final LinearLayout pc = card();
        final boolean open = Journey.settings().optBoolean("prayer", false);
        final TextView ph = lab((open ? "▾ " : "▸ ") + T.t("🕯️ Prayer before reading"), 15.5f, K.brand(), true);
        final TextView pt = K.para(m, T.t(Journey.PRAYER) + "\n\n" + T.t("From the Divine Liturgy, before the reading of the Holy Gospel."), 15, K.fg()); pt.setVisibility(open ? View.VISIBLE : View.GONE);
        ph.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { boolean o = pt.getVisibility() != View.VISIBLE; pt.setVisibility(o ? View.VISIBLE : View.GONE); ph.setText(T.arrows((o ? "▾ " : "▸ ") + T.t("🕯️ Prayer before reading"))); } });
        pc.addView(ph); pc.addView(pt);
        String[] q = Journey.FATHERS[Journey.today() % Journey.FATHERS.length];
        LinearLayout fc = card(); TextView qt = K.para(m, T.q(T.t(q[0])), 18, K.fg()); K.reading(qt, qt.getText(), 18, true); fc.addView(qt); fc.addView(lab("— " + T.t(q[1]), 13, K.dim(), false));
        if (Journey.settings().optBoolean("streaks", true)) {
            box.addView(lab("Your reading days, last ten weeks", 13, K.dim(), false));
            GridLayout cal = new GridLayout(m); cal.setRowCount(7); cal.setOrientation(GridLayout.VERTICAL);
            int t = Journey.today(), start = t - 69, first = start - ((Journey.dateOf(start).get(java.util.Calendar.DAY_OF_WEEK) + 5) % 7);
            JSONObject days = S.optJSONObject("days");
            for (int d = first; d <= t; d++) {
                View cellV = new View(m); int n = days.optInt("" + d, 0);
                int col = d < start ? 0x00000000 : n > 0 ? (K.dark() ? 0xffd16a86 : WINE) : (K.dark() ? 0x22ffffff : 0x14000000);
                cellV.setBackground(K.round(col, 3));
                if (d == t) cellV.setBackground(K.round(n > 0 ? 0xffc99a1d : 0x55c99a1d, 3));
                GridLayout.LayoutParams lp = new GridLayout.LayoutParams(); lp.width = K.dp(14); lp.height = K.dp(14); K.margins(lp, K.dp(2), K.dp(2), K.dp(2), K.dp(2));
                cal.addView(cellV, lp);
            }
            box.addView(cal);
        }
    }

    void begin(final String pid) {
        JSONObject p = Journey.S.optJSONObject("plan");
        if (p != null && !p.optString("id").equals(pid)) {
            new Ask(m).setTitle(T.t("Begin this plan instead of your current one?")).setMessage(T.t("Chapters you have read stay read."))
                .setPositiveButton(T.t("Begin"), new DialogInterface.OnClickListener() { public void onClick(DialogInterface d, int w) { tab = "today"; K.put("journey_tab", "today"); Journey.startPlan(pid); } })
                .setNegativeButton(T.t("Cancel"), null).show();
        } else { tab = "today"; K.put("journey_tab", "today"); Journey.startPlan(pid); }
    }

    void books(Journey.Stats st) {
        BiblePage bp = m.bible(); String cur = bp != null ? Db.canon(bp.book) : "";
        for (String[] gr : Journey.GROUPS) {
            List<String[]> bs = new java.util.ArrayList<>(); for (String[] b : Journey.BOOKS) if (b[2].equals(gr[0])) bs.add(b);
            if (bs.isEmpty()) continue;
            if (gr[0].equals("anag") && !Journey.settings().optBoolean("anag", true)) { box.addView(K.para(m, "The Anagignoskomena are hidden. Turn them on in Settings to count and track them.", 13, K.dim())); continue; }
            int[] x = st.groups.containsKey(gr[0]) ? st.groups.get(gr[0]) : new int[2];
            TextView h = lab(T.t(gr[1]) + " · " + Journey.pct(x[0], x[1]) + "%", 15.5f, K.brand(), true); h.setPaddingRelative(0, K.dp(14), 0, K.dp(4)); box.addView(h);
            GridLayout g = new GridLayout(m); g.setColumnCount(m.getResources().getDisplayMetrics().widthPixels > K.dp(560) ? 4 : 2);
            for (final String[] b : bs) {
                int n = st.books.containsKey(b[0]) ? st.books.get(b[0]) : 0, nc = Integer.parseInt(b[1]); boolean done = n >= nc;
                LinearLayout c = new LinearLayout(m); c.setOrientation(LinearLayout.VERTICAL); c.setPaddingRelative(K.dp(10), K.dp(8), K.dp(10), K.dp(8));
                c.setBackground(K.round(done ? (K.dark() ? 0xff1f3322 : 0xffe9f6ea) : b[0].equals(cur) ? (K.dark() ? 0xff33262f : 0xfffbeef2) : K.card(), 12));
                if (b[0].equals(cur)) c.addView(lab("📖 Reading now", 11.5f, K.dim(), false));
                TextView nm = lab((done ? "✓ " : "") + Journey.bname(b[0]), 14, K.fg(), true); nm.setSingleLine(true); nm.setEllipsize(android.text.TextUtils.TruncateAt.END); c.addView(nm);
                ProgressBar pb = new ProgressBar(m, null, android.R.attr.progressBarStyleHorizontal); pb.setMax(nc); pb.setProgress(n); c.addView(pb);
                int part = st.partN.containsKey(b[0]) ? st.partN.get(b[0]) : 0;
                c.addView(lab(n + " / " + nc + (part > 0 ? "  +" + T.f("%s in part", part) : ""), 12, K.dim(), false));
                c.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { String k = Journey.nextUnread(Journey.chapters(b[0])); openChapter(k != null ? k : b[0] + ".1"); } });
                g.addView(c, cell());
            }
            box.addView(g);
        }
    }

    void milestones() {
        JSONObject earned = Journey.S.optJSONObject("earned");
        GridLayout g = new GridLayout(m); g.setColumnCount(2);
        for (String[] mi : Journey.MILESTONES) {
            if (mi[0].equals("anag") && !Journey.settings().optBoolean("anag", true)) continue;
            boolean got = earned.has(mi[0]);
            LinearLayout c = new LinearLayout(m); c.setOrientation(LinearLayout.VERTICAL); c.setGravity(Gravity.CENTER_HORIZONTAL); c.setPaddingRelative(K.dp(10), K.dp(12), K.dp(10), K.dp(12));
            c.setBackground(K.round(got ? (K.dark() ? 0xff33291a : 0xfffff4d6) : K.card(), 14));
            TextView ic = lab(got ? mi[1] : "🔒", 30, K.fg(), false); ic.setGravity(Gravity.CENTER); c.addView(ic);
            TextView t = lab(mi[2], 14.5f, K.fg(), true); t.setGravity(Gravity.CENTER); c.addView(t);
            TextView s = lab(got ? T.f("Reached on %s", Journey.fmt(earned.optInt(mi[0]))) : mi[3], 12, K.dim(), false); s.setGravity(Gravity.CENTER); c.addView(s);
            if (got) { TextView v = lab(T.q(T.t(mi[4])) + " " + T.t(mi[5]), 12, K.dim(), false); v.setGravity(Gravity.CENTER); K.reading(v, T.t(mi[4]), 15, true); c.addView(v); }
            g.addView(c, cell());
        }
        box.addView(g);
    }

    void plans() {
        TextView h = K.para(m, "One plan at a time. Chapters you have already read count towards any plan.", 14, K.dim()); box.addView(h);
        JSONObject cur = Journey.S.optJSONObject("plan");
        for (final String[] p : Journey.PLANS) {
            boolean on = cur != null && cur.optString("id").equals(p[0]);
            int all = 0, done = 0; for (List<String> d : Journey.portions(p[0])) for (String k : d) { all++; if (Journey.isRead(k)) done++; }
            LinearLayout c = card();
            if (on) c.setBackground(K.round(K.dark() ? 0xff33262f : 0xfffbeef2, 14));
            c.addView(lab(p[1] + "  " + T.t(p[2]), 16, K.dark() ? 0xffffb3c4 : WINE, true));
            c.addView(K.para(m, p[4], 14.5f, K.fg()));
            c.addView(lab(p[3] + " days · " + all + " chapters" + (done > 0 ? " · " + done + " already read" : ""), 12.5f, K.dim(), false));
            LinearLayout row = new LinearLayout(m); row.setPaddingRelative(0, K.dp(6), 0, 0);
            if (on) {
                row.addView(btn("Start again today", false, new View.OnClickListener() { public void onClick(View v) { Journey.startPlan(p[0]); } }));
                row.addView(btn("Stop this plan", false, new View.OnClickListener() { public void onClick(View v) { Journey.stopPlan(); } }));
            } else row.addView(btn(T.t("Begin"), true, new View.OnClickListener() { public void onClick(View v) { begin(p[0]); } }));
            c.addView(row);
        }
    }

    void settings() {
        String[][] items = {{"anag", T.t("Include the Anagignoskomena"), "Tobit, Judith, Wisdom, Sirach, Baruch, the Maccabees and more, read in the Orthodox Church. 2 Esdras is never counted."},
            {"auto", "Mark chapters automatically", "After you reach the end of a chapter and have spent at least 40 seconds on it."},
            {"streaks", "Show reading streaks and the calendar", "Turn off if you prefer to read without counting days."},
            {"prayer", "Show the prayer before reading open", ""}};
        LinearLayout c = card();
        for (final String[] it : items) {
            CheckBox cb = new CheckBox(m); cb.setText(T.t(it[1])); cb.setTextColor(K.fg()); cb.setTextSize(15.5f);
            cb.setChecked(Journey.settings().optBoolean(it[0], it[0].equals("anag") || it[0].equals("streaks")));
            cb.setOnCheckedChangeListener(new CompoundButton.OnCheckedChangeListener() { public void onCheckedChanged(CompoundButton b, boolean v) { Journey.setSetting(it[0], v); } });
            c.addView(cb);
            if (it[2].length() > 0) { TextView n = K.para(m, it[2], 13, K.dim()); n.setPaddingRelative(K.dp(32), 0, 0, K.dp(8)); c.addView(n); }
        }
        box.addView(K.para(m, Study.user() != null ? "Your reading journey is saved privately to your account and follows you to any device where you sign in. It is never shown publicly."
            : "Your reading journey is saved privately on this phone. To keep it on all your devices, sign in (Study): your progress will be moved into it.", 14, K.dim()));
    }
}
