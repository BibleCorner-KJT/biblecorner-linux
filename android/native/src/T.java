/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import org.json.JSONArray;
import org.json.JSONObject;

import android.content.Context;

import java.io.ByteArrayOutputStream;
import java.io.InputStream;

/** 4.7 · the app's own words in the language chosen in Downloads (the same words as the Linux app, assets/i18n.json:
    {"English words": [ar, el, es, fr, hi, ru, tl, zh]}). Words not yet translated stay in English. */
final class T {
    static final String ORDER = "ar el es fr hi ru tl zh de pt nl pl id sv bn ur fa sw ro uk ml sr tr";
    static JSONObject words;

    static synchronized JSONObject words() {
        if (words == null) {
            try {
                InputStream in = K.app.getAssets().open("i18n.json");
                ByteArrayOutputStream b = new ByteArrayOutputStream(); byte[] buf = new byte[65536]; int n;
                while ((n = in.read(buf)) > 0) b.write(buf, 0, n);
                in.close(); words = new JSONObject(new String(b.toByteArray(), "UTF-8"));
            } catch (Throwable t) { return new JSONObject(); }
        }
        return words;
    }

    /** which of the nine: -1 = English */
    static int at() {
        if (K.app == null) return -1;
        try { String l = K.lang(); if (l == null || l.length() != 2 || l.equals("en")) return -1; int i = ORDER.indexOf(l); return i < 0 ? -1 : i / 3; } catch (Throwable t) { return -1; }
    }
    private static String look(String k, int at) { JSONArray a = words().optJSONArray(k); if (a == null) return null; String w = a.optString(at, ""); return w.length() == 0 ? null : w; }

    static String forLang = "";
    static final java.util.HashMap<String, String> done = new java.util.HashMap<>();

    /** 4.48: whole phrases first; then the same phrase without its icon, with its numbers ("# minutes"), the parts between
        " · ", and the words between the tags of a small web text. What is not known stays as it is. */
    static String t(String s) {
        if (s == null || s.length() == 0 || s.length() > 1600) return s;
        int at = at(); if (at < 0) return s;
        synchronized (done) {
            String l = Hant.pick(); if (!l.equals(forLang)) { done.clear(); forLang = l; }
            String r = done.get(s); if (r != null) return r;
            if (done.size() > 3000) done.clear();
        }
        String r; try { r = Hant.z(arrows(tr(s, at, 0))); } catch (Throwable t) { r = s; }
        synchronized (done) { done.put(s, r); }
        return r;
    }
    /** 4.49: arrows point the way the language is read ("Next →" is "التالي ←" in Arabic; "← Back" begins with "→") */
    static String arrows(String s) {
        if (!rtl() || s == null) return s;
        s = s.replace('▸', '◂');
        if (s.indexOf('→') > 0) s = s.charAt(0) + s.substring(1).replace('→', '←');
        if (s.length() > 1 && s.charAt(0) == '←') s = "→" + s.substring(1);
        return s;
    }
    static CharSequence t(CharSequence s) { return s instanceof String ? t((String) s) : s; }
    /** a saying in the quotation marks of its language, never two pairs */
    static String q(String s) {
        s = s == null ? "" : s.trim(); String l = K.lang(), a = "ar el ru es fr".contains(l) ? "«»" : l.equals("ur") ? "”“" : l.equals("fa") ? "«»" : l.equals("ro") ? "„”" : l.equals("uk") ? "«»" : l.equals("sr") ? "„“" : l.equals("sv") ? "””" : l.equals("pl") ? "„”" : l.equals("de") ? "„“" : "“”";
        if (s.length() > 2 && s.endsWith(".") && "»”“\"".indexOf(s.charAt(s.length() - 2)) >= 0) s = s.substring(0, s.length() - 1);
        if (s.length() > 1 && "«“„\"”".indexOf(s.charAt(0)) >= 0 && "»”“\"".indexOf(s.charAt(s.length() - 1)) >= 0) s = s.substring(1, s.length() - 1).trim();
        return a.charAt(0) + s + a.charAt(1);
    }
    /** a place of the Bible, when the maps' own list has no name for it in this language */
    static String place(String en) { String k = "place:" + en, t = t(k); return t.equals(k) ? en : t; }
    static String[] all(String[] a) { String[] o = new String[a.length]; for (int i = 0; i < a.length; i++) o[i] = t(a[i]); return o; }
    /** a phrase with %s where a name or a number goes */
    static String f(String s, Object... a) { String p = t(s); for (Object x : a) { int i = p.indexOf("%s"); if (i < 0) break; p = p.substring(0, i) + x + p.substring(i + 2); } return p; }

    private static final java.util.regex.Pattern NUM = java.util.regex.Pattern.compile("\\d+(?:[.,:]\\d+)*");
    private static String tr(String s, int at, int deep) {
        String core = s.trim(); if (core.length() == 0) return s;
        String w = look(core, at);
        if (w == null) w = part(core, at, deep);
        if (w == null) return s;
        int lead = s.indexOf(core);
        return s.substring(0, lead) + w + s.substring(lead + core.length());
    }
    private static String part(String s, int at, int deep) {
        if (deep > 4) return null;
        if (s.indexOf('<') >= 0 && s.indexOf('>') > 0) {   // the words between the tags
            StringBuilder b = new StringBuilder(); boolean any = false; int i = 0;
            while (i < s.length()) {
                int a = s.indexOf('<', i); if (a < 0) a = s.length();
                if (a > i) { String x = s.substring(i, a), y = tr(x, at, deep + 1); any |= !x.equals(y); b.append(y); }
                if (a >= s.length()) break;
                int e = s.indexOf('>', a); if (e < 0) { b.append(s.substring(a)); break; }
                b.append(s, a, e + 1); i = e + 1;
            }
            return any ? b.toString() : null;
        }
        // without its icon, its tick or its bracket
        int a = 0, e = s.length();
        while (a < e && !Character.isLetterOrDigit(s.codePointAt(a))) a += Character.charCount(s.codePointAt(a));
        while (e > a && !Character.isLetterOrDigit(s.codePointBefore(e))) e -= Character.charCount(s.codePointBefore(e));
        if (e <= a) return null;
        for (int k = e; k <= s.length(); k++) if (a > 0 || k < s.length()) { String w = look(s.substring(a, k), at); if (w != null) return s.substring(0, a) + w + s.substring(k); if (k - e > 3) break; }
        // the same phrase with other numbers
        java.util.regex.Matcher m = NUM.matcher(s); java.util.List<String> n = new java.util.ArrayList<>(); StringBuffer b = new StringBuffer();
        while (m.find()) { n.add(m.group()); m.appendReplacement(b, "#"); } m.appendTail(b);
        if (!n.isEmpty() && n.size() < 6) {
            String k = b.toString(), w = look(k, at); int x = 0;
            if (w == null) { while (x < k.length() && k.charAt(x) != '#' && !Character.isLetter(k.codePointAt(x))) x += Character.charCount(k.codePointAt(x)); if (x > 0 && x < k.length()) w = look(k.substring(x), at); if (w != null) w = k.substring(0, x) + w; }
            if (w != null) { for (String d : n) { int p = w.indexOf('#'); if (p < 0) break; w = w.substring(0, p) + d + w.substring(p + 1); } return w; }
        }
        if (s.contains(" · ")) {   // each part on its own
            StringBuilder o = new StringBuilder(); boolean any = false;
            for (String x : s.split(" · ", -1)) { String y = tr(x, at, deep + 1); any |= !x.equals(y); if (o.length() > 0) o.append(" · "); o.append(y); }
            return any ? o.toString() : null;
        }
        java.util.regex.Matcher q = java.util.regex.Pattern.compile("^(.*\\S)(\\s*\\([\\d.,]+\\)\\s*\\S?)$").matcher(s);   // "Study Pads (5)"
        if (q.find()) { String x = tr(q.group(1), at, deep + 1); return x.equals(q.group(1)) ? null : x + q.group(2); }
        int c = s.indexOf(": ");   // "Speed: 1.25×"
        if (c > 1 && c < 60) {
            String h = s.substring(0, c), w = tr(h + ":", at, deep + 1); if (w.equals(h + ":")) { w = tr(h, at, deep + 1); if (!w.equals(h)) w += ":"; else return null; }
            return w + " " + tr(s.substring(c + 2), at, deep + 1);
        }
        return null;
    }

    /** the app's language, for dates ("22 يناير 2026", always with the digits the rest of the app uses) */
    static java.util.Locale locale() {
        String l = K.lang();
        return l.equals("ar") ? java.util.Locale.forLanguageTag("ar-u-nu-latn") : "hi bn ur fa".contains(l) ? java.util.Locale.forLanguageTag(l + "-u-nu-latn") : l.equals("tl") ? java.util.Locale.forLanguageTag("fil") : l.equals("zh") ? java.util.Locale.SIMPLIFIED_CHINESE : new java.util.Locale(l);
    }
    /** 4.48: larger letters everywhere in Arabic: its joined letters and vowel marks need the room */
    static float ui() { return rtl() ? 1.2f : 1f; }
    /** before each screen is made: the language's direction for its windows and menus, and its size of letters */
    static void screen(android.app.Activity a, Context base) {
        try {
            K.init(base);
            android.content.res.Configuration o = new android.content.res.Configuration();
            o.fontScale = rtl() ? base.getResources().getConfiguration().fontScale * ui() : 0;
            o.setLocale(locale());
            a.applyOverrideConfiguration(o);
        } catch (Throwable t) {}
    }

    /** 4.8: the screens from right to left in Arabic */
    static void direction(android.view.View v) { try { v.setLayoutDirection(rtl() ? android.view.View.LAYOUT_DIRECTION_RTL : android.view.View.LAYOUT_DIRECTION_LTR); } catch (Throwable t) {} }

    static boolean rtl() { try { String l = K.lang(); return "ar".equals(l) || "ur".equals(l) || "fa".equals(l); } catch (Throwable t) { return false; } }
}
