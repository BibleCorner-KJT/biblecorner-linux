/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.app.AlertDialog;
import android.content.Context;
import android.graphics.drawable.BitmapDrawable;
import android.graphics.drawable.Drawable;
import android.view.Gravity;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;
import java.util.Arrays;
import java.util.Comparator;

/** 4.75 · the languages as a grid, each with its flag (assets/flags, from flag-icons, MIT) */
final class Flags {
    interface Pick { void go(String lang); }

    static String name(String l) { if (l.equals("zh-hant")) return "繁體中文"; for (int i = 0; i < K.LANGS.length; i++) if (K.LANGS[i].equals(l)) return K.LANG_NAMES[i]; return l; }

    /** Latin letters first (A to Z), then Greek, Cyrillic, Arabic and the others: the same order as on the website */
    static String[] byName() {
        String[] o = Arrays.copyOf(K.LANGS, K.LANGS.length + 1); o[K.LANGS.length] = "zh-hant";   // 4.80: Chinese in both kinds of letters
        Arrays.sort(o, new Comparator<String>() { public int compare(String a, String b) { return name(a).compareTo(name(b)); } });
        return o;
    }

    static Drawable flag(Context c, String l) {
        try {
            java.io.InputStream in = c.getAssets().open("flags/" + l + ".png");
            BitmapDrawable d = new BitmapDrawable(c.getResources(), android.graphics.BitmapFactory.decodeStream(in)); in.close();
            d.setBounds(0, 0, K.dp(28), K.dp(21)); return d;
        } catch (Throwable t) { return null; }
    }

    static TextView with(TextView t, String l) {
        t.setCompoundDrawablesRelative(flag(t.getContext(), l), null, null, null); t.setCompoundDrawablePadding(K.dp(10)); return t;
    }

    static void choose(final Main m, final Pick p) {
        final LinearLayout box = new LinearLayout(m); box.setOrientation(LinearLayout.VERTICAL); box.setPaddingRelative(K.dp(12), K.dp(12), K.dp(12), K.dp(12));
        final AlertDialog[] dlg = new AlertDialog[1]; String cur = Hant.pick(); String[] ls = byName();
        int cols = m.getResources().getConfiguration().screenWidthDp >= 600 ? 3 : 2; LinearLayout row = null; View on = null;
        for (int i = 0; i < ls.length; i++) {
            if (i % cols == 0) { row = new LinearLayout(m); row.setOrientation(LinearLayout.HORIZONTAL); box.addView(row, new LinearLayout.LayoutParams(-1, -2)); }
            final String l = ls[i]; boolean is = l.equals(cur);
            TextView t = with(K.text(m, name(l), 15, K.fg(), is), l);
            t.setTag("nozh"); t.setGravity(Gravity.CENTER_VERTICAL | Gravity.START); t.setMinHeight(K.dp(50)); t.setPaddingRelative(K.dp(10), K.dp(6), K.dp(8), K.dp(6));
            t.setBackground(K.round(is ? K.sel() : K.bg(), 12)); t.setClickable(true); t.setFocusable(true); t.setSelected(is);
            t.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { try { dlg[0].dismiss(); } catch (Throwable x) {} p.go(l); } });
            LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(0, -1, 1f); lp.setMargins(K.dp(3), K.dp(3), K.dp(3), K.dp(3)); row.addView(t, lp);
            if (is) on = row;
        }
        for (int i = ls.length; i % cols != 0; i++) row.addView(new View(m), new LinearLayout.LayoutParams(0, 1, 1f));
        final ScrollView sv = new ScrollView(m); sv.addView(box);
        dlg[0] = new Ask(m).setTitle(T.t("Language")).setView(sv).show();
        final View at = on; if (at != null) sv.post(new Runnable() { public void run() { sv.scrollTo(0, Math.max(0, at.getTop() - K.dp(120))); } });
    }
}
