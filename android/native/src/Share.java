/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.app.AlertDialog;
import android.content.DialogInterface;
import android.content.Intent;
import android.graphics.Bitmap;
import android.widget.ImageView;
import android.widget.LinearLayout;

/** 4.5 · sharing: words to any app (Messages, SimpleX, Telegram, email…), or the verse as a picture in the look you choose */
final class Share {
    static void text(android.app.Activity a, String words) {
        Intent i = new Intent(Intent.ACTION_SEND); i.setType("text/plain"); i.putExtra(Intent.EXTRA_TEXT, Hant.z(words));
        try { a.startActivity(Intent.createChooser(i, T.t("Share"))); } catch (Throwable t) { K.toast(T.t("No app on this phone can share it")); }
    }

    static void picture(final android.app.Activity a, final String text, final String ref) {
        if (text == null || text.trim().isEmpty()) return;
        final String[] names = new String[VersePic.THEMES.length]; for (int i = 0; i < names.length; i++) names[i] = VersePic.THEMES[i][0];
        final int[] at = {Math.max(0, java.util.Arrays.asList(names).indexOf(K.get("pic_theme", "Royal")))};
        final String[] shapes = {"Portrait", "Square", "Story"}; final int[] sh = {Math.max(0, java.util.Arrays.asList(shapes).indexOf(K.get("pic_shape", "Portrait")))};
        LinearLayout box = new LinearLayout(a); box.setOrientation(LinearLayout.VERTICAL); box.setPaddingRelative(K.dp(14), K.dp(8), K.dp(14), 0);
        final ImageView pic = new ImageView(a); pic.setAdjustViewBounds(true); box.addView(pic, new LinearLayout.LayoutParams(-1, K.dp(300)));
        final Bitmap[] cur = new Bitmap[1];
        final Runnable draw = new Runnable() { public void run() { cur[0] = VersePic.render(text, ref, at[0], sh[0]); pic.setImageBitmap(cur[0]); K.put("pic_theme", names[at[0]]); K.put("pic_shape", shapes[sh[0]]); } };
        android.widget.HorizontalScrollView hs = new android.widget.HorizontalScrollView(a); LinearLayout row = new LinearLayout(a);
        for (int i = 0; i < names.length; i++) {
            final int n = i;
            android.widget.TextView c = K.text(a, names[i], 13.5f, 0xffffffff, true); c.setPaddingRelative(K.dp(12), K.dp(7), K.dp(12), K.dp(7));
            c.setBackground(K.round(Integer.parseInt(VersePic.THEMES[i][1].substring(1), 16) | 0xff000000, 16));
            c.setOnClickListener(new android.view.View.OnClickListener() { public void onClick(android.view.View v) { at[0] = n; draw.run(); } });
            LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(-2, -2); K.margins(lp, 0, K.dp(8), K.dp(6), 0); row.addView(c, lp);
        }
        for (int i = 0; i < shapes.length; i++) {
            final int n = i;
            android.widget.TextView c = K.text(a, shapes[i], 13.5f, K.fg(), false); c.setPaddingRelative(K.dp(12), K.dp(7), K.dp(12), K.dp(7)); c.setBackground(K.round(K.card(), 16));
            c.setOnClickListener(new android.view.View.OnClickListener() { public void onClick(android.view.View v) { sh[0] = n; draw.run(); } });
            LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(-2, -2); K.margins(lp, 0, K.dp(8), K.dp(6), 0); row.addView(c, lp);
        }
        hs.addView(row); box.addView(hs);
        draw.run();
        new Ask(a).setTitle(T.t("Share as a picture")).setView(box)
            .setPositiveButton(T.t("Share"), new DialogInterface.OnClickListener() { public void onClick(DialogInterface d, int w) { VersePic.share(a, cur[0], "verse.png", null); } })
            .setNegativeButton(T.t("Cancel"), null).show();
    }
}
