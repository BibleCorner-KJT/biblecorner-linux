/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.app.Activity;
import android.content.Context;
import android.content.SharedPreferences;
import android.content.res.Configuration;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.os.Handler;
import android.os.Looper;
import android.text.TextUtils;
import android.util.TypedValue;
import android.view.Gravity;
import android.view.View;
import android.widget.Button;
import android.widget.LinearLayout;
import android.widget.TextView;
import android.widget.Toast;

import org.json.JSONArray;
import org.json.JSONObject;

import java.util.Locale;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

/** Small things the whole app uses: the website, settings, colours, sizes, work in the background. */
final class K {
    static final String SITE = "https://biblecorner.com";
    static final String[] LANGS = {"en", "ar", "el", "ru", "es", "fr", "de", "bn", "fa", "hi", "id", "ml", "nl", "pl", "pt", "ro", "sr", "sv", "sw", "tl", "tr", "uk", "ur", "zh"};
    static final String[] LANG_NAMES = {"English", "العربية", "Ελληνικά", "Русский", "Español", "Français", "Deutsch", "বাংলা", "فارسی", "हिन्दी", "Bahasa Indonesia", "മലയാളം", "Nederlands", "Polski", "Português", "Română", "Српски", "Svenska", "Kiswahili", "Tagalog", "Türkçe", "Українська", "اردو", "简体中文"};
    static final String[][] DEFAULT_BIBLES = {{"en", "eng-kjv"}, {"ar", "arb-vd"}, {"el", "grcorth"}, {"ru", "russyn"}, {"es", "spaRV1909"}, {"fr", "fraLSG"}, {"hi", "hin2017"}, {"tl", "tglulb"}, {"zh", "cmn-cu89s"}, {"de", "deu1912"}, {"pt", "porbrbsl"}, {"nl", "nldsv"}, {"pl", "polgdanska"}, {"id", "indayt"}, {"sv", "swe1917"}, {"bn", "benirv"}, {"ur", "urdgvu"}, {"fa", "pesOPV"}, {"sw", "swhonen"}, {"ro", "ronbtf"}, {"uk", "ukroh1988"}, {"ml", "malirv"}, {"sr", "srpdke"}, {"tr", "eng-kjv"}};
    static final String[] NT = "MAT MRK LUK JHN ACT ROM 1CO 2CO GAL EPH PHP COL 1TH 2TH 1TI 2TI TIT PHM HEB JAS 1PE 2PE 1JN 2JN 3JN JUD REV".split(" ");

    static Context app;
    static SharedPreferences prefs;
    static final Handler ui = new Handler(Looper.getMainLooper());
    static final ExecutorService bg = Executors.newFixedThreadPool(4);
    static float density = 2;

    static void init(Context c) {
        if (app != null) return;
        app = c.getApplicationContext();
        prefs = app.getSharedPreferences("kjt3", Context.MODE_PRIVATE);
        density = app.getResources().getDisplayMetrics().density;
        Hant.install(app);
    }

    // settings
    static String get(String k, String d) { return prefs.getString(k, d); }
    static int geti(String k, int d) { return prefs.getInt(k, d); }
    static float getf(String k, float d) { return prefs.getFloat(k, d); }
    static void put(String k, String v) { prefs.edit().putString(k, v).apply(); }
    static void puti(String k, int v) { prefs.edit().putInt(k, v).apply(); }
    static void putf(String k, float v) { prefs.edit().putFloat(k, v).apply(); }

    static String lang() {
        String l = get("lang", "");
        if (l.length() > 0) return l;
        String sys = Locale.getDefault().getLanguage();
        for (String x : LANGS) if (x.equals(sys)) return x;
        return "en";
    }

    /** 4.69: the language of the app was changed: when the Bible that is open is the one of the old language, the Bible of the
        new language opens at the same chapter and verse. A Bible the reader chose himself (another one) stays. */
    static void follow(String old, String now) {
        String a = defaultBible(old), b = defaultBible(now), cur = get("tr", "");
        if (a.equals(b) || !(cur.isEmpty() || cur.equals(a)) || !(Db.builtIn(b) || Db.get().bibles().contains(b))) return;
        String book = get("book", "JHN"), code = Db.canon(book); int c = geti("ch", 1), v = 1;
        try { JSONObject p = new JSONObject(get("place", "{}")); if (p.optString("book").equals(book) && p.optInt("ch") == c) v = Math.max(1, p.optInt("v")); } catch (Throwable t) {}
        int[] k = Commentary.kjv(Commentary.scheme(a), code, c, v), n = Commentary.map(Commentary.scheme(b), code, k[0], Math.max(1, k[1]));
        put("tr", b); put("book", code); puti("ch", n[0]);
        try { put("place", new JSONObject().put("tr", b).put("book", code).put("ch", n[0]).put("v", n[1]).toString()); } catch (Throwable t) {}
    }

    static String defaultBible(String l) {
        try { JSONObject d = info().optJSONObject("defaults"); if (d != null && d.has(l)) return d.getString(l); } catch (Throwable t) {}
        for (String[] b : DEFAULT_BIBLES) if (b[0].equals(l)) return b[1];
        return "eng-kjv";
    }

    static boolean nt(String code) { for (String b : NT) if (b.equals(code)) return true; return false; }

    // what the website said about itself (Bibles, book names, the Church Fathers ...)
    static JSONObject info() { return Db.get().kvJson("info"); }

    /** 4.19: always the full name of a book. Some Bibles keep only codes for some books (SOL, EZE, JOE, MAR, NAH,
        TOB…): the names are looked up by the book's usual code, and a code or an abbreviation is never shown. */
    /** 4.47: German writes a reference as "1. Könige 14,25": the book's number with a full stop, chapter and verse with a comma */
    /** 4.63: right to left, "20:19–31" stays in its order */
    static String ltr(String s) { return T.rtl() && s.indexOf('\u2066') < 0 ? s.replaceAll("\\d+:\\d+(?:–\\d+(?::\\d+)?)?", "\u2066$0\u2069") : s; }
    static String cv() { return "de".equals(lang()) ? "," : ":"; }
    static String bookName(String code, String tr) { String n = bookName0(code, tr); return "de".equals(lang()) ? n.replaceFirst("^([1-4]) ", "$1. ") : n; }
    static String bookName0(String code, String tr) {
        String c = Db.canon(code);
        try {
            JSONObject books = info().optJSONObject("books");
            if (books != null) {
                JSONObject m = books.optJSONObject(lang());
                if (m != null) { if (m.has(c)) return m.getString(c); if (m.has(code)) return m.getString(code); }
            }
        } catch (Throwable t) {}
        if (tr != null) { String n = Db.get().bookName(tr, code); if (n != null && !abbreviated(n, code)) return n; }
        try { JSONObject m = info().optJSONObject("books").optJSONObject("en"); if (m != null) { if (m.has(c)) return m.getString(c); if (m.has(code)) return m.getString(code); } } catch (Throwable t) {}
        return code;
    }
    static boolean abbreviated(String n, String code) { n = n.trim(); return n.isEmpty() || n.equals(code) || n.endsWith(".") || n.matches("^[1-4]?\\s?[A-Z]{2,5}$"); }

    static String bibleName(String tr) {
        if (tr != null && tr.startsWith("cmn-cu89") && "zh".equals(lang())) return "和合本 · 中文";
        try { JSONArray v = info().optJSONObject("versions").optJSONArray(tr); if (v != null) return v.getString(1); } catch (Throwable t) {}
        return tr;
    }

    static String shortBible(String tr) {
        String n = bibleName(tr); int i = n.indexOf(" · "); return i > 0 ? n.substring(0, i) : n;
    }

    static boolean rtl(String tr) {
        try { JSONArray v = info().optJSONObject("versions").optJSONArray(tr); if (v != null && v.length() > 2) return "rtl".equals(v.getString(2)); } catch (Throwable t) {}
        return tr.startsWith("arb") || tr.startsWith("heb") || tr.startsWith("urd") || tr.startsWith("pes");
    }

    // looks
    static boolean dark() { return (app.getResources().getConfiguration().uiMode & Configuration.UI_MODE_NIGHT_MASK) == Configuration.UI_MODE_NIGHT_YES; }
    static int bg() { return dark() ? 0xff17121a : 0xfffbf8fc; }
    static int card() { return dark() ? 0xff241c28 : 0xffffffff; }
    static int fg() { return dark() ? 0xffece4ef : 0xff221a26; }
    static int dim() { return dark() ? 0xffa99bb0 : 0xff6d5f74; }
    static int brand() { return dark() ? 0xffe9c8f0 : 0xff3e093f; }
    static int gold() { return 0xffc99a1d; }
    static int accent() { return dark() ? 0xff8cc4e8 : 0xff2b6a8e; }
    static int line() { return dark() ? 0x22ffffff : 0x18000000; }
    static int sel() { return dark() ? 0xff6b4d78 : 0xffe9d8f3; }
    static final String[] COLORS = {"yellow", "green", "blue", "pink", "purple"};
    static final int[] COLOR_VALUES = {0xfff6d365, 0xff9be3a4, 0xff9cc9f5, 0xfff7a8c4, 0xffc9a7f0};
    static int color(String name) { for (int i = 0; i < COLORS.length; i++) if (COLORS[i].equals(name)) return COLOR_VALUES[i]; return COLOR_VALUES[0]; }

    static int dp(float v) { return Math.round(v * density); }

    /** 4.29: every Orthodox cross (☦) drawn by us, never by the phone's font: the slanted bar raised on the
        viewer's left (Christ's right, toward the penitent thief), as in the app icon */
    static CharSequence cx(CharSequence s) {
        if (s == null) return s;
        String t = s.toString(); int i = t.indexOf('\u2626'); if (i < 0) return s;
        android.text.SpannableStringBuilder b = new android.text.SpannableStringBuilder(s);
        for (; i >= 0; i = t.indexOf('\u2626', i + 1)) {
            int e = i + 1; if (e < t.length() && t.charAt(e) == '\ufe0f') e++;
            b.setSpan(new CrossSpan(), i, e, android.text.Spanned.SPAN_EXCLUSIVE_EXCLUSIVE);
        }
        return b;
    }
    static String crossJs;
    /** the same, for the web pages shown in the app (assets/kjt-cross.js, the website's own) */
    static String crossJs(Context c) {
        if (crossJs == null) { try { java.io.InputStream in = c.getAssets().open("kjt-cross.js"); java.io.ByteArrayOutputStream o = new java.io.ByteArrayOutputStream(); byte[] b = new byte[8192]; int n; while ((n = in.read(b)) > 0) o.write(b, 0, n); in.close(); crossJs = o.toString("UTF-8"); } catch (Exception e) { crossJs = ""; } }
        return Hant.js(c) + crossJs;   // 4.80: and Traditional Chinese
    }
    static CharSequence[] cx(CharSequence[] a) { CharSequence[] o = new CharSequence[a.length]; for (int i = 0; i < a.length; i++) o[i] = cx(a[i]); return o; }
    /** the cross itself, in the text's colour and size (the same shape as the website's and the Linux app's cross font) */
    static final class CrossSpan extends android.text.style.ReplacementSpan {
        // in thousandths of the text size, y upwards from the baseline: the stem, the title, the arms, the footrest
        static final float[][] R = {{284, -150, 376, 800}, {205, 640, 455, 712}, {60, 470, 600, 552}};
        static final float[] FOOT = {160, 171, 160, 259, 500, 99, 500, 11};   // left end high, right end low
        @Override public int getSize(android.graphics.Paint p, CharSequence text, int start, int end, android.graphics.Paint.FontMetricsInt fm) {
            if (fm != null) p.getFontMetricsInt(fm);
            return Math.round(p.getTextSize() * 0.66f);
        }
        @Override public void draw(android.graphics.Canvas c, CharSequence text, int start, int end, float x, int top, int y, int bottom, android.graphics.Paint p) {
            float k = p.getTextSize() / 1000f;
            android.graphics.Paint.Style st = p.getStyle(); p.setStyle(android.graphics.Paint.Style.FILL);
            android.graphics.Path path = new android.graphics.Path();
            for (float[] r : R) path.addRect(x + r[0] * k, y - r[3] * k, x + r[2] * k, y - r[1] * k, android.graphics.Path.Direction.CW);
            path.moveTo(x + FOOT[0] * k, y - FOOT[1] * k);
            for (int i = 2; i < FOOT.length; i += 2) path.lineTo(x + FOOT[i] * k, y - FOOT[i + 1] * k);
            path.close(); path.setFillType(android.graphics.Path.FillType.WINDING);
            c.drawPath(path, p); p.setStyle(st);
        }
    }

    static TextView text(Context c, String s, float sp, int color, boolean bold) {
        TextView t = new TextView(c);
        t.setText(cx(T.t(s))); t.setTextSize(TypedValue.COMPLEX_UNIT_SP, sp); t.setTextColor(color);
        if (bold) t.setTypeface(Typeface.DEFAULT_BOLD);
        return t;
    }

    // ---------- 4.48: letters to read ----------
    static Typeface naskh, naskhBold;
    /** the letters of the Bible and of long texts: for Arabic script the app's own Naskh (Scheherazade New by SIL, open
        font licence, assets/fonts), whose joins and vowel marks stay open and clear; else the phone's serif letters */
    static Typeface read(boolean arabic, boolean bold) {
        if (arabic) try {
            if (naskh == null) { naskh = Typeface.createFromAsset(app.getAssets(), "fonts/kjt-naskh-regular.ttf"); naskhBold = Typeface.createFromAsset(app.getAssets(), "fonts/kjt-naskh-bold.ttf"); }
            return bold ? naskhBold : naskh;
        } catch (Throwable t) {}
        return bold ? Typeface.create(Typeface.SERIF, Typeface.BOLD) : Typeface.SERIF;
    }
    static boolean arabic(CharSequence s) {
        if (s == null) return false; int ar = 0, other = 0;
        for (int i = 0; i < s.length() && i < 400; i++) { char c = s.charAt(i); if (c >= 0x620 && c <= 0x6ff) ar++; else if (Character.isLetter(c)) other++; }
        return ar > other;
    }
    /** the size of the Bible text, before the reader's own A- and A+: 20, and 24 in Arabic letters */
    static float readSp(boolean arabic) { return (arabic ? 24f : 20f) / T.ui(); }
    /** a text to read: letters, size and room between the lines. Arabic is never slanted. */
    static void reading(TextView t, CharSequence sample, float sp, boolean italic) {
        boolean ar = arabic(sample);
        t.setTextSize(TypedValue.COMPLEX_UNIT_SP, ar ? sp * 1.2f / T.ui() : sp / T.ui());
        if (ar) t.setTypeface(read(true, false)); else t.setTypeface(Typeface.SERIF, italic ? Typeface.ITALIC : Typeface.NORMAL);
        t.setLineSpacing(ar ? 0 : dp(3), ar ? 0.98f : 1.14f);
    }
    /** Settings › Reading: Arabic with or without its vowel marks */
    static boolean marks() { return get("ar_marks", "1").equals("1"); }
    private static boolean mark(char c) { return (c >= 0x64b && c <= 0x65f) || c == 0x670 || (c >= 0x6d6 && c <= 0x6ed && c != 0x6dd && c != 0x6de); }
    static String bare(String s) {
        if (marks() || s == null) return s;
        StringBuilder b = null; for (int i = 0; i < s.length(); i++) { char c = s.charAt(i); if (mark(c) || c == 0x671) { if (b == null) b = new StringBuilder(s.substring(0, i)); if (c == 0x671) b.append((char) 0x627); } else if (b != null) b.append(c); }
        return b == null ? s : b.toString();
    }
    /** the same place in the text without its vowel marks */
    static int bareAt(String s, int at) { if (marks()) return at; int n = 0; for (int i = 0; i < at && i < s.length(); i++) if (!mark(s.charAt(i))) n++; return n; }

    static TextView title(Context c, String s) {
        TextView t = text(c, s, 22, brand(), true); t.setTypeface(read(T.rtl(), true)); return t;
    }

    /** 4.49: margins that follow the language: the second is on the side where the line begins */
    static void margins(android.view.ViewGroup.MarginLayoutParams p, int start, int top, int end, int bottom) { p.setMargins(start, top, end, bottom); p.setMarginStart(start); p.setMarginEnd(end); }

    static GradientDrawable round(int color, float radiusDp) {
        GradientDrawable g = new GradientDrawable(); g.setColor(color); g.setCornerRadius(dp(radiusDp)); return g;
    }

    static Button button(Context c, String s, boolean main) {
        Button b = new Button(c);
        b.setText(T.t(s)); b.setAllCaps(false); b.setTextSize(15);
        b.setTextColor(main ? 0xffffffff : brand());
        b.setBackground(round(main ? 0xff3e093f : (dark() ? 0xff33283a : 0xfff1e8f4), 22));
        b.setPaddingRelative(dp(18), dp(8), dp(18), dp(8));
        b.setMinHeight(dp(44)); b.setMinimumHeight(dp(44));
        return b;
    }

    /** a flat tappable row: a title and a smaller line under it */
    static LinearLayout row(Context c, CharSequence title, CharSequence sub, View.OnClickListener click) {
        LinearLayout r = new LinearLayout(c); r.setOrientation(LinearLayout.VERTICAL);
        r.setPaddingRelative(dp(16), dp(11), dp(16), dp(11));
        TextView a = text(c, "", 16, fg(), false); a.setText(T.t(title)); r.addView(a);
        if (sub != null && sub.length() > 0) { TextView b = text(c, "", 13, dim(), false); b.setText(T.t(sub)); b.setMaxLines(3); b.setEllipsize(TextUtils.TruncateAt.END); r.addView(b); }
        if (click != null) { r.setOnClickListener(click); r.setBackgroundResource(android.R.drawable.list_selector_background); }
        return r;
    }

    static View divider(Context c) {
        View v = new View(c); v.setBackgroundColor(line());
        v.setLayoutParams(new LinearLayout.LayoutParams(-1, Math.max(1, dp(0.6f))));
        return v;
    }

    static void toast(final String s) { ui.post(new Runnable() { public void run() { Toast.makeText(act != null ? act : app, T.t(s), Toast.LENGTH_SHORT).show(); } }); }

    interface Work<T> { T run() throws Exception; }
    interface Done<T> { void done(T result, Throwable error); }

    /** work in the background, then the answer back on the screen */
    static <T> void bg(final Work<T> w, final Done<T> d) {
        bg.execute(new Runnable() { public void run() {
            T r = null; Throwable e = null;
            try { r = w.run(); } catch (Throwable t) { e = t; }
            final T rr = r; final Throwable ee = e;
            if (d != null) ui.post(new Runnable() { public void run() { d.done(rr, ee); } });
        } });
    }

    static String strip(String html) { return html == null ? "" : html.replaceAll("<[^>]+>", "").trim(); }

    static String esc(String s) { return s == null ? "" : s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;"); }

    static int gravityStart() { return Gravity.START | Gravity.CENTER_VERTICAL; }

    static Activity act;

    // 4.2: helpers for the pages made from the website's pages
    static LinearLayout cardIn(Context c, LinearLayout parent) {
        LinearLayout f = new LinearLayout(c); f.setOrientation(LinearLayout.VERTICAL);
        f.setBackground(round(card(), 14)); f.setElevation(dp(1.5f)); f.setPaddingRelative(dp(16), dp(12), dp(16), dp(12));
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(-1, -2); K.margins(lp, 0, dp(6), 0, dp(6));
        parent.addView(f, lp); return f;
    }
    static TextView para(Context c, CharSequence s, float sp, int color) {
        TextView t = text(c, "", sp, color, false); t.setText(T.t(s)); t.setTextIsSelectable(true); t.setLineSpacing(dp(2), T.rtl() ? 1.2f : 1.12f); t.setPaddingRelative(0, dp(3), 0, dp(3)); return t;
    }
    /** 4.61: the full name with its trademark sign. The isolate marks keep "™" at the end of the name (its right side) in Arabic too */
    static final String NAME = "KJT Bible Corner", NAME_TM = "\u2066KJT Bible Corner\u2122\u2069";
    static String tm(String s) { return s == null ? null : s.replace(NAME, NAME_TM); }
    static void copy(String s) {
        try { ((android.content.ClipboardManager) app.getSystemService(Context.CLIPBOARD_SERVICE)).setPrimaryClip(android.content.ClipData.newPlainText("KJT Bible Corner", s)); toast(T.t("Copied")); } catch (Throwable t) {}
    }
    static Button pill(Context c, String s, boolean main, View.OnClickListener l) {
        Button b = button(c, s, main); b.setOnClickListener(l); return b;
    }
    static Object kvJson(String k) { String s = Db.get().kv(k); if (s == null) return null; try { return s.trim().startsWith("[") ? new JSONArray(s) : new JSONObject(s); } catch (Throwable t) { return null; } }
}
