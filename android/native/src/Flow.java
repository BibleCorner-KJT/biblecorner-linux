/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.content.Context;
import android.view.View;
import android.view.ViewGroup;

/** 4.7 · children side by side, onto the next line when the line is full (the names under a chapter) */
final class Flow extends ViewGroup {
    final int gap;
    Flow(Context c) { super(c); gap = K.dp(6); }

    @Override protected void onMeasure(int ws, int hs) {
        int max = MeasureSpec.getSize(ws) - getPaddingLeft() - getPaddingRight(), x = 0, y = 0, line = 0;
        for (int i = 0; i < getChildCount(); i++) {
            View c = getChildAt(i); if (c.getVisibility() == GONE) continue;
            c.measure(MeasureSpec.makeMeasureSpec(max, MeasureSpec.AT_MOST), MeasureSpec.makeMeasureSpec(0, MeasureSpec.UNSPECIFIED));
            if (x > 0 && x + c.getMeasuredWidth() > max) { x = 0; y += line + gap; line = 0; }
            x += c.getMeasuredWidth() + gap; line = Math.max(line, c.getMeasuredHeight());
        }
        setMeasuredDimension(MeasureSpec.getSize(ws), y + line + getPaddingTop() + getPaddingBottom());
    }

    @Override protected void onLayout(boolean ch, int l, int t, int r, int b) {
        int max = r - l - getPaddingLeft() - getPaddingRight(), x = 0, y = 0, line = 0;
        boolean rtl = getLayoutDirection() == LAYOUT_DIRECTION_RTL;   // 4.49: Arabic begins on the right
        for (int i = 0; i < getChildCount(); i++) {
            View c = getChildAt(i); if (c.getVisibility() == GONE) continue;
            if (x > 0 && x + c.getMeasuredWidth() > max) { x = 0; y += line + gap; line = 0; }
            int cx = getPaddingLeft() + (rtl ? max - x - c.getMeasuredWidth() : x);
            c.layout(cx, getPaddingTop() + y, cx + c.getMeasuredWidth(), getPaddingTop() + y + c.getMeasuredHeight());
            x += c.getMeasuredWidth() + gap; line = Math.max(line, c.getMeasuredHeight());
        }
    }
}
