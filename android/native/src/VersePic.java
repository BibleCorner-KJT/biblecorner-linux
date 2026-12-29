/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.content.Intent;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.LinearGradient;
import android.graphics.Paint;
import android.graphics.Shader;
import android.graphics.Typeface;
import android.net.Uri;
import android.text.Layout;
import android.text.StaticLayout;
import android.text.TextPaint;

import java.io.File;
import java.io.FileOutputStream;

/** 4.4 · the Verse of the day as a picture, as the website and the Linux app make it (Royal, portrait):
    the words in the middle, the reference under them, the Orthodox cross and the website at the bottom. */
final class VersePic {
    /** 4.5: the looks of the website's designer: name, background from, to, frame, words, reference, website */
    static final String[][] THEMES = {
        {"Royal", "#4b0b4b", "#22061f", "#c9a227", "#fff8e6", "#f3c548", "#d9c6dc"}, {"Gold", "#f6dc8a", "#c9a227", "#5a0e2a", "#2a0a2c", "#5a0e2a", "#4a2a12"},
        {"Parchment", "#f8eed5", "#e6d2a2", "#8b5a2b", "#3a2412", "#8e2438", "#6b4a2a"}, {"Sunrise", "#ffad5c", "#d6336c", "#ffffff", "#ffffff", "#fff3c4", "#ffe6ee"},
        {"Sea", "#2a86c8", "#0b3557", "#bfe6ff", "#ffffff", "#bfe6ff", "#d6ecfa"}, {"Olive", "#5b8a42", "#1f3d1a", "#e8d48a", "#fffbe8", "#f3e08a", "#dfe8cf"},
        {"Rose", "#b33a6b", "#4a0d2a", "#ffd1e1", "#fff1f6", "#ffd1e1", "#f6d6e2"}, {"Night", "#132552", "#03081a", "#c9a227", "#f4f1ff", "#f3c548", "#c9cde8"}};
    static int col(String h) { return 0xff000000 | Integer.parseInt(h.substring(1), 16); }

    static Bitmap render(String text, String ref) { return render(text, ref, 0, 0); }

    static Bitmap render(String text, String ref, int theme, int shape) {
        text = Hant.z(text); ref = Hant.z(ref);   // 4.80
        String[] T = THEMES[Math.max(0, Math.min(THEMES.length - 1, theme))];
        int W = 1080, H = shape == 1 ? 1080 : shape == 2 ? 1920 : 1350; float m = W * 0.06f;
        Bitmap b = Bitmap.createBitmap(W, H, Bitmap.Config.ARGB_8888); Canvas c = new Canvas(b);
        Paint p = new Paint(Paint.ANTI_ALIAS_FLAG);
        p.setShader(new LinearGradient(0, 0, W * 0.4f, H, col(T[1]), col(T[2]), Shader.TileMode.CLAMP)); c.drawRect(0, 0, W, H, p); p.setShader(null);
        if (T[0].equals("Night")) { java.util.Random r = new java.util.Random(7); p.setStyle(Paint.Style.FILL); for (int i = 0; i < 90; i++) { p.setColor(Color.argb((int) (255 * (0.25 + r.nextDouble() * 0.55)), 255, 255, 255)); c.drawCircle(r.nextFloat() * W, r.nextFloat() * H * 0.7f, 1 + r.nextFloat() * 2.2f, p); } }
        p.setStyle(Paint.Style.STROKE); p.setColor(col(T[3])); p.setStrokeWidth(5); c.drawRect(m, m, W - m, H - m, p);
        p.setStrokeWidth(1.5f); c.drawRect(m + 14, m + 14, W - m - 14, H - m - 14, p);
        int boxW = (int) (W - 2 * m - 120); float top = m + 70, bottom = H - m - 200;
        String words = text.length() <= 900 ? text : text.substring(0, 880).replaceAll("\\s+\\S*$", "") + " …";
        boolean rtl = words.matches("(?s).*[\\u0590-\\u08ff].*");
        String quoted = rtl ? "«" + words + "»" : "“" + words + "”";
        TextPaint tp = new TextPaint(Paint.ANTI_ALIAS_FLAG); tp.setColor(col(T[4])); tp.setTypeface(K.read(K.arabic(words), false));
        TextPaint rp = new TextPaint(Paint.ANTI_ALIAS_FLAG); rp.setColor(col(T[5])); rp.setTypeface(Typeface.create(Typeface.SANS_SERIF, Typeface.BOLD));
        if (Hant.on()) { java.util.Locale hk = new java.util.Locale("zh", "HK"); tp.setTextLocale(hk); rp.setTextLocale(hk); }
        StaticLayout lay, rl; int size = 78;
        while (true) {
            tp.setTextSize(size * 1.333f); rp.setTextSize(Math.max(28, size / 2) * 1.333f);
            lay = new StaticLayout(quoted, tp, boxW, Layout.Alignment.ALIGN_CENTER, 1.18f, 0, false);
            rl = new StaticLayout("— " + ref, rp, boxW, Layout.Alignment.ALIGN_CENTER, 1f, 0, false);
            if (lay.getHeight() + 30 + rl.getHeight() <= bottom - top || size <= 20) break;
            size -= 2;
        }
        float y0 = top + (bottom - top - (lay.getHeight() + 30 + rl.getHeight())) / 2;
        c.save(); c.translate((W - boxW) / 2f, y0); lay.draw(c); c.translate(0, lay.getHeight() + 30); rl.draw(c); c.restore();
        // the Orthodox cross: the slanted bar rises on the left as you look at it
        float x = W / 2f, y = H - m - 120, s = 64;
        p.setStyle(Paint.Style.STROKE); p.setColor(col(T[5])); p.setStrokeWidth(s * 0.11f); p.setStrokeCap(Paint.Cap.ROUND);
        float[][] bars = {{0, -0.5f, 0, 0.5f}, {-0.13f, -0.34f, 0.13f, -0.34f}, {-0.28f, -0.14f, 0.28f, -0.14f}, {-0.17f, 0.2f, 0.17f, 0.34f}};
        for (float[] q : bars) c.drawLine(x + q[0] * s, y + q[1] * s, x + q[2] * s, y + q[3] * s, p);
        TextPaint sp = new TextPaint(Paint.ANTI_ALIAS_FLAG); sp.setColor(col(T[6])); sp.setTextSize(26 * 1.333f); sp.setTextAlign(Paint.Align.CENTER);
        c.drawText("biblecorner.com", W / 2f, H - m - 70 + 34, sp);
        return b;
    }

    /** the picture handed to another app (SimpleX, Telegram, Messages…) through the app's own file provider */
    static void share(android.app.Activity a, Bitmap b, String name, String words) {
        try {
            File d = new File(a.getCacheDir(), "give"); d.mkdirs();
            File f = new File(d, name); FileOutputStream o = new FileOutputStream(f); b.compress(Bitmap.CompressFormat.PNG, 100, o); o.close();
            Intent i = new Intent(Intent.ACTION_SEND); i.setType("image/png");
            i.putExtra(Intent.EXTRA_STREAM, Uri.parse("content://today.knowingjesus.biblecorner.files/" + name));
            if (words != null) i.putExtra(Intent.EXTRA_TEXT, words);
            i.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
            a.startActivity(Intent.createChooser(i, T.t("Send the picture")));
        } catch (Throwable t) { K.toast("The picture could not be shared"); }
    }
}
