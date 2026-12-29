/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.app.Activity;
import android.app.Application;
import android.os.Bundle;
import android.text.SpannableStringBuilder;
import android.text.Spanned;
import android.view.View;
import android.view.ViewGroup;
import android.view.ViewTreeObserver;
import android.widget.EditText;
import android.widget.TextView;
import org.json.JSONObject;
import java.util.HashMap;
import java.util.Iterator;
import java.util.Locale;
import java.util.WeakHashMap;

/** 4.80 · Chinese in Traditional letters (繁體): the texts are kept once, in Simplified, and shown in the letters the reader chose.
    The same table as the website's (assets/zh-hant.json); for the Bible it was checked against the printed Traditional Union Version. */
final class Hant {
    private static HashMap<Character, Character> C, B; private static HashMap<String, String> P; private static HashMap<Character, int[]> L;
    private static final WeakHashMap<TextView, CharSequence> seen = new WeakHashMap<>();
    private static final WeakHashMap<View, Boolean> watched = new WeakHashMap<>();

    /** what the reader chose in the list of languages: "zh" or "zh-hant" (or any other language) */
    static String pick() { return on() ? "zh-hant" : K.lang(); }
    static boolean on() {
        if (K.app == null || !"zh".equals(K.lang())) return false;
        String z = K.get("zh", "");
        if (z.length() > 0) return z.equals("hant");
        Locale l = Locale.getDefault(); return "zh".equals(l.getLanguage()) && ("Hant".equals(l.getScript()) || "TW HK MO".contains(l.getCountry().isEmpty() ? "-" : l.getCountry()));
    }
    /** a language from the list: kept as zh, and which letters */
    static String chosen(String l) {
        if (l.equals("zh-hant")) { K.put("zh", "hant"); return "zh"; }
        if (l.equals("zh")) K.put("zh", "hans");
        return l;
    }
    private static synchronized void load() {
        if (C != null) return;
        HashMap<Character, Character> c = new HashMap<>(), b = new HashMap<>(); HashMap<String, String> p = new HashMap<>(); HashMap<Character, java.util.TreeSet<Integer>> n = new HashMap<>();
        try {
            java.io.InputStream in = K.app.getAssets().open("zh-hant.json"); java.io.ByteArrayOutputStream o = new java.io.ByteArrayOutputStream(); byte[] x = new byte[16384]; int k; while ((k = in.read(x)) > 0) o.write(x, 0, k); in.close();
            JSONObject j = new JSONObject(o.toString("UTF-8"));
            String s = j.getString("c"); for (int i = 0; i + 1 < s.length(); i += 2) c.put(s.charAt(i), s.charAt(i + 1));
            s = j.getString("b"); for (int i = 0; i + 1 < s.length(); i += 2) b.put(s.charAt(i), s.charAt(i + 1));
            JSONObject q = j.getJSONObject("p");
            for (Iterator<String> it = q.keys(); it.hasNext(); ) { String w = it.next(); p.put(w, q.getString(w)); java.util.TreeSet<Integer> t = n.get(w.charAt(0)); if (t == null) n.put(w.charAt(0), t = new java.util.TreeSet<>()); t.add(-w.length()); }
        } catch (Throwable t) { }
        c.put('\u201c', '「'); c.put('\u201d', '」'); c.put('\u2018', '『'); c.put('\u2019', '』');
        HashMap<Character, int[]> l = new HashMap<>();
        for (java.util.Map.Entry<Character, java.util.TreeSet<Integer>> e : n.entrySet()) { int[] a = new int[e.getValue().size()]; int i = 0; for (int v : e.getValue()) a[i++] = -v; l.put(e.getKey(), a); }
        P = p; L = l; B = b; C = c;
    }
    static boolean han(CharSequence s) { if (s == null) return false; for (int i = 0, n = s.length(); i < n; i++) { char c = s.charAt(i); if (c >= 0x3400 && c <= 0x9fff) return true; } return false; }

    /** at[i] = where letter i of the old text begins in the new one */
    private static String conv(String s, int[] at) {
        load(); StringBuilder o = new StringBuilder(s.length() + 8); int i = 0, n = s.length();
        while (i < n) {
            char c = s.charAt(i); int[] l = L.get(c); boolean hit = false;
            if (l != null) for (int k : l) if (i + k <= n) { String w = P.get(s.substring(i, i + k)); if (w != null) { if (at != null) for (int j = 0; j < k; j++) at[i + j] = o.length() + (w.length() == k ? j : j == 0 ? 0 : Math.min(j, w.length())); o.append(w); i += k; hit = true; break; } }
            if (hit) continue;
            if (at != null) at[i] = o.length();
            Character t = C.get(c); if (c == '\u2019' && i > 0 && i + 1 < n && s.charAt(i - 1) < 0x250 && Character.isLetter(s.charAt(i - 1)) && Character.isLetter(s.charAt(i + 1))) t = null;
            o.append(t == null ? c : t.charValue()); i++;
        }
        if (at != null) at[n] = o.length();
        return o.toString();
    }
    static String conv(String s) { return s == null || !han(s) ? s : conv(s, null); }
    /** when Traditional letters are chosen; else the text as it is */
    static String z(String s) { return s != null && on() ? conv(s) : s; }
    static CharSequence z(CharSequence s) {
        if (s == null || !on() || !han(s)) return s;
        String a = s.toString(); if (!(s instanceof Spanned)) return conv(a);
        int[] at = new int[a.length() + 1]; String t = conv(a, at); if (t.equals(a)) return s;
        SpannableStringBuilder o = new SpannableStringBuilder(t); Spanned sp = (Spanned) s;
        for (Object x : sp.getSpans(0, a.length(), Object.class)) try { o.setSpan(x, at[sp.getSpanStart(x)], at[sp.getSpanEnd(x)], sp.getSpanFlags(x)); } catch (Throwable e) { }
        return o;
    }
    /** a search typed in Traditional letters, in Simplified */
    static String back(String s) { if (s == null || !"zh".equals(K.lang()) && !han(s)) return s; load(); StringBuilder o = new StringBuilder(s); for (int i = 0; i < o.length(); i++) { Character c = B.get(o.charAt(i)); if (c != null) o.setCharAt(i, c); } return o.toString(); }

    // ---------- every text on the screen, just before it is drawn ----------
    static void install(android.content.Context c) {
        if (!(c instanceof Application)) return;
        ((Application) c).registerActivityLifecycleCallbacks(new Application.ActivityLifecycleCallbacks() {
            public void onActivityCreated(Activity a, Bundle b) { } public void onActivityStarted(Activity a) { watch(a.getWindow().getDecorView()); }
            public void onActivityResumed(Activity a) { watch(a.getWindow().getDecorView()); } public void onActivityPaused(Activity a) { } public void onActivityStopped(Activity a) { }
            public void onActivitySaveInstanceState(Activity a, Bundle b) { } public void onActivityDestroyed(Activity a) { }
        });
    }
    static void watch(final View root) {
        if (root == null || watched.containsKey(root)) return; watched.put(root, true);
        final java.lang.ref.WeakReference<View> r = new java.lang.ref.WeakReference<>(root);
        root.getViewTreeObserver().addOnPreDrawListener(new ViewTreeObserver.OnPreDrawListener() { public boolean onPreDraw() {
            View v = r.get(); if (v == null || !"zh".equals(K.lang())) return true;
            try { return !tree(v); } catch (Throwable t) { return true; }
        } });
    }
    private static boolean tree(View v) {
        boolean ch = false;
        if (v.getVisibility() == View.GONE) return false;
        if (v instanceof TextView) {
            TextView t = (TextView) v; Object g = v.getTag();
            if ("nozh".equals(g) || "zh".equals(g) || "zh-hant".equals(g)) return false;
            CharSequence h = t.getHint(); if (han(h)) { CharSequence n = z(h); if (!n.toString().contentEquals(h)) t.setHint(n); }
            if (t instanceof EditText) return false;
            CharSequence s = t.getText(); if (seen.get(t) == s) return false;
            if (han(s)) {   // the shape of the letters, and where the comma stands: in the middle in Traditional, low at the left in Simplified
                Locale w = on() ? new Locale("zh", "HK") : Locale.SIMPLIFIED_CHINESE; if (!w.equals(t.getTextLocale())) { t.setTextLocale(w); ch = true; }
                CharSequence n = z(s); if (!n.toString().contentEquals(s)) { t.setText(n); ch = true; }
            }
            seen.put(t, t.getText());
        } else if (v instanceof ViewGroup) { ViewGroup g = (ViewGroup) v; for (int i = 0, n = g.getChildCount(); i < n; i++) ch |= tree(g.getChildAt(i)); }
        return ch;
    }
    private static String js;
    static String js(android.content.Context c) {
        if (!on()) return "";
        if (js == null) try { java.io.InputStream in = c.getAssets().open("hant.js"); java.io.ByteArrayOutputStream o = new java.io.ByteArrayOutputStream(); byte[] b = new byte[16384]; int n; while ((n = in.read(b)) > 0) o.write(b, 0, n); in.close(); js = o.toString("UTF-8"); } catch (Throwable t) { js = ""; }
        return "window.KJT_ZH_PAGE=1;window.KJT_ZH_FORCE=true;" + js + ";";
    }
}
