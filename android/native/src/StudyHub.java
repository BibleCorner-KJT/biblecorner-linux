/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.TextView;

/** 4.11 · Study: one place with two tabs, like on the website: My Study (pads, bookmarks, notes) and the Bible Study
    Journey (reading plans). The Study button and the menu's Bible Study Journey both open it, on the right tab. */
final class StudyHub implements Main.Page {
    final Main m; final FrameLayout root; StudyPage study; JourneyPage journey; String tab;

    StudyHub(Main m) {
        this.m = m; tab = K.get("study_tab", "study");
        root = new FrameLayout(m); root.setBackgroundColor(K.bg());
    }

    Main.Page child() {
        if (tab.equals("journey")) { if (journey == null) { journey = new JourneyPage(m); addTabs(journey.view()); } return journey; }
        if (study == null) { study = new StudyPage(m); addTabs(study.view()); }
        return study;
    }

    /** the two tabs, just under the page's own title bar */
    void addTabs(View page) {
        if (!(page instanceof LinearLayout)) return;
        LinearLayout row = new LinearLayout(m); row.setPaddingRelative(K.dp(14), K.dp(8), K.dp(14), K.dp(4));
        LinearLayout seg = new LinearLayout(m); seg.setBackground(K.round(K.card(), 22)); seg.setPaddingRelative(K.dp(3), K.dp(3), K.dp(3), K.dp(3));
        String[][] tabs = {{"study", T.t("My Study")}, {"journey", T.t("Bible Study Journey")}};
        for (final String[] t : tabs) {
            TextView b = K.text(m, t[1], 14, 0, true); b.setGravity(Gravity.CENTER); b.setPaddingRelative(K.dp(10), K.dp(9), K.dp(10), K.dp(9));
            b.setTag("tab:" + t[0]);
            b.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { open(t[0]); } });
            seg.addView(b, new LinearLayout.LayoutParams(0, -2, 1));
        }
        row.addView(seg, new LinearLayout.LayoutParams(-1, -2));
        ((LinearLayout) page).addView(row, 1);
    }

    void paintTabs(View page) {
        View row = page instanceof LinearLayout && ((LinearLayout) page).getChildCount() > 1 ? ((LinearLayout) page).getChildAt(1) : null;
        if (!(row instanceof LinearLayout)) return;
        ViewGroup seg = (ViewGroup) ((LinearLayout) row).getChildAt(0);
        for (int i = 0; i < seg.getChildCount(); i++) {
            TextView b = (TextView) seg.getChildAt(i); boolean on = ("tab:" + tab).equals(b.getTag());
            b.setBackground(on ? K.round(K.brand(), 20) : null);
            b.setTextColor(on ? (K.dark() ? 0xff221a26 : 0xffffffff) : K.fg());
        }
    }

    void open(String which) {
        if (which.equals(tab)) return;
        tab = which; K.put("study_tab", which);
        show();
    }

    public View view() { return root; }

    public void show() {
        Main.Page p = child(); View v = p.view();
        root.removeAllViews();
        if (v.getParent() != null) ((ViewGroup) v.getParent()).removeView(v);
        root.addView(v, new FrameLayout.LayoutParams(-1, -1));
        paintTabs(v);
        p.show();
    }

    public boolean back() { return child().back(); }
}
