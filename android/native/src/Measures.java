/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.app.AlertDialog;
import android.content.DialogInterface;
import android.graphics.Typeface;
import android.text.SpannableStringBuilder;
import android.text.Spanned;
import android.text.TextPaint;
import android.text.style.ClickableSpan;
import android.view.View;
import android.widget.LinearLayout;
import android.widget.TextView;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.InputStream;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/** 4.43 · Measures, weights and coins in the Bible text: the words ("cubits", "ephah", "firkins", "two mites"…) get a
    faint dotted line; a tap opens a small card (what it is today, a line about it, the dictionary entry, and
    "Measures and money in the Bible"). The words of each Bible's language; a word that can mean something else only
    where it is the measure (assets/measures/data/<lang>.json, the same as on the website). */
final class Measures {
    static final class Rule { String id, lang; Pattern re; String[] at, not; }
    static List<Rule> rules;
    static final Map<String, JSONObject> cards = new HashMap<>();

    static JSONObject data(String l) {
        if (cards.containsKey(l)) return cards.get(l);
        JSONObject o = null;
        try (InputStream in = K.app.getAssets().open("measures/data/" + l + ".json")) {
            java.io.ByteArrayOutputStream b = new java.io.ByteArrayOutputStream(); byte[] buf = new byte[16384]; int n;
            while ((n = in.read(buf)) > 0) b.write(buf, 0, n);
            o = new JSONObject(b.toString("UTF-8"));
        } catch (Throwable t) {}
        cards.put(l, o);
        return o;
    }
    static String[] arr(JSONArray a) { if (a == null) return null; String[] s = new String[a.length()]; for (int i = 0; i < a.length(); i++) s[i] = a.optString(i); return s; }
    static synchronized List<Rule> rules() {
        if (rules != null) return rules;
        rules = new ArrayList<>();
        JSONObject d = data("en"); if (d == null) return rules;
        JSONArray w = d.optJSONArray("words"); if (w == null) return rules;
        for (int i = 0; i < w.length(); i++) {
            JSONArray x = w.optJSONArray(i); if (x == null) continue;
            Rule r = new Rule(); r.id = x.optString(0); r.lang = x.optString(1);
            String b = "[\\p{L}\\p{M}\\p{N}]", core = "(?:" + x.optString(2).replace("’", "[’']").replace("[[’']']", "[’']") + ")";
            int fl = Pattern.UNICODE_CASE | (r.lang.equals("de") ? 0 : Pattern.CASE_INSENSITIVE);
            try { r.re = Pattern.compile(r.lang.equals("zh") ? core : "(?<!" + b + ")" + core + "(?!" + b + ")", fl); } catch (Throwable t) { continue; }
            r.at = x.isNull(3) ? null : arr(x.optJSONArray(3)); r.not = x.isNull(4) ? null : arr(x.optJSONArray(4));
            rules.add(r);
        }
        return rules;
    }
    static boolean applies(Rule r, String bk, int ch, int v) {
        String[] here = {bk, bk + " " + ch, bk + " " + ch + ":" + v};
        if (r.not != null) for (String n : r.not) for (String h : here) if (n.equals(h)) return false;
        if (r.at == null) return true;
        for (String a : r.at) for (String h : here) if (a.equals(h)) return true;
        return false;
    }

    /** marks the measures in one verse of the chapter (text from t0 to the end of `s`) */
    static void mark(final Main m, SpannableStringBuilder s, int t0, String plain, String lang, String bk, int ch, int v) {
        if (lang == null || lang.length() == 0 || !K.get("measure_words", "1").equals("1")) return;
        List<int[]> taken = new ArrayList<>();
        for (final Rule r : rules()) {
            if (!r.lang.equals(lang) || !applies(r, bk, ch, v)) continue;
            Matcher mt = r.re.matcher(plain);
            while (mt.find()) {
                int a = mt.start(), b = mt.end(); if (b <= a) continue;
                boolean clash = false; for (int[] q : taken) if (a < q[1] && q[0] < b) { clash = true; break; }
                if (clash) continue;
                taken.add(new int[]{a, b});
                s.setSpan(new ClickableSpan() {
                    public void onClick(View w) { card(m, r.id); }
                    public void updateDrawState(TextPaint p) { p.setUnderlineText(false); }
                }, t0 + a, t0 + b, Spanned.SPAN_EXCLUSIVE_EXCLUSIVE | (200 << Spanned.SPAN_PRIORITY_SHIFT));
                s.setSpan(new DottedUnderline(K.dark() ? 0x99e0a8d8 : 0x8c7a1f6b), t0 + a, t0 + b, Spanned.SPAN_EXCLUSIVE_EXCLUSIVE);
            }
        }
    }

    /** a dotted line under the word, drawn by the text itself (no layout change) */
    static final class DottedUnderline extends android.text.style.ReplacementSpan implements android.text.style.UpdateAppearance {
        final int color; DottedUnderline(int c) { color = c; }
        @Override public int getSize(android.graphics.Paint p, CharSequence t, int a, int b, android.graphics.Paint.FontMetricsInt fm) {
            if (fm != null) p.getFontMetricsInt(fm); return Math.round(p.measureText(t, a, b));
        }
        @Override public void draw(android.graphics.Canvas c, CharSequence t, int a, int b, float x, int top, int y, int bottom, android.graphics.Paint p) {
            c.drawText(t, a, b, x, y, p);
            float w = p.measureText(t, a, b), yy = y + p.getTextSize() * 0.16f, dot = Math.max(1.5f, p.getTextSize() * 0.07f);
            int keep = p.getColor(); android.graphics.Paint.Style st = p.getStyle();
            p.setColor(color); p.setStyle(android.graphics.Paint.Style.FILL);
            for (float i = x + dot; i < x + w; i += dot * 3) c.drawCircle(i, yy, dot * 0.55f, p);
            p.setColor(keep); p.setStyle(st);
        }
    }

    /** 4.45: a measure, a weight or a coin typed in the Bible search ("denarius", "Elle", "динарий"): its card first,
        with the word this Bible uses for it (the KJV says "penny"). Each: {id, name, value, note, word, word} */
    static String norm(String s) {
        String t = java.text.Normalizer.normalize(s == null ? "" : s.toLowerCase(java.util.Locale.ROOT), java.text.Normalizer.Form.NFD);
        return t.replaceAll("\\p{M}+", "").replaceAll("[^\\p{L}\\p{N}]+", "");
    }
    static List<String> names(JSONObject d, String id) {
        List<String> out = new ArrayList<>(); if (d == null) return out;
        JSONArray u = d.optJSONObject("u") != null ? d.optJSONObject("u").optJSONArray(id) : null; String n0 = u != null ? u.optString(0) : "";
        java.util.regex.Matcher mm = Pattern.compile("^(.*?)\\s*\\((.*)\\)\\s*$").matcher(n0);
        if (mm.find()) { out.add(mm.group(1)); for (String x : mm.group(2).split("[,،;/]\\s*")) out.add(x); } else out.add(n0);
        JSONObject o = d.optJSONObject("n"); if (o != null) for (String x : o.optString(id).split("[,،;/]\\s*")) if (x.trim().length() > 0) out.add(x);
        JSONObject or = d.optJSONObject("o"); if (or != null && or.optString(id).length() > 0) out.add(or.optString(id));
        return out;
    }
    static List<String[]> search(String q, String textLang) {
        List<String[]> out = new ArrayList<>();
        JSONObject d = data(K.lang()); if (d == null) d = data("en"); if (d == null || d.optJSONObject("u") == null) return out;
        JSONObject en = data("en"), td = textLang == null || textLang.isEmpty() ? null : data(textLang);
        String n = norm(q); if (n.length() < 2) return out;
        java.util.Iterator<String> it = d.optJSONObject("u").keys();
        while (it.hasNext() && out.size() < 2) {
            String id = it.next(); List<String> all = names(d, id); all.addAll(names(en, id)); all.addAll(names(td, id));
            boolean ok = false;
            for (String x : all) { String y = norm(x); if (y.length() > 0 && (y.equals(n) || (n.length() >= 4 && y.startsWith(n)) || (y.length() >= 4 && n.startsWith(y) && n.length() - y.length() <= 2))) { ok = true; break; } }
            if (!ok) continue;
            JSONObject sd = td != null ? td : d; List<String> row = new ArrayList<>();
            JSONArray u = d.optJSONObject("u").optJSONArray(id), val = d.optJSONObject("val").optJSONArray(id);
            row.add(id); row.add(u.optString(0)); row.add(val != null ? val.optString(0) : ""); row.add(u.optString(1));
            JSONObject sn = sd.optJSONObject("n");
            if (sn != null) for (String w : sn.optString(id).split("[,،]\\s*")) if (w.trim().length() > 0 && !norm(w).equals(n) && row.size() < 6) row.add(w.trim());
            out.add(row.toArray(new String[0]));
        }
        return out;
    }

    /** the card: name, value today, a line about it; the dictionary entry; the whole section */
    static void card(final Main m, final String id) {
        JSONObject d = data(K.lang()); if (d == null) d = data("en"); if (d == null) return;
        JSONArray u = d.optJSONObject("u").optJSONArray(id), val = d.optJSONObject("val").optJSONArray(id);
        if (u == null) return;
        LinearLayout box = new LinearLayout(m); box.setOrientation(LinearLayout.VERTICAL); box.setPaddingRelative(K.dp(22), K.dp(8), K.dp(22), 0); T.direction(box);
        TextView k = K.text(m, "📏 " + d.optJSONObject("t").optString("title"), 12, K.brand(), true); box.addView(k);
        TextView t = K.text(m, u.optString(0), 20, K.fg(), true); t.setTypeface(K.read(T.rtl(), true)); t.setPaddingRelative(0, K.dp(4), 0, K.dp(4)); box.addView(t);
        if (val != null) {
            TextView v = K.text(m, val.optString(0) + (val.optString(1).length() > 0 ? "  ·  " + val.optString(1) : ""), 16, K.dark() ? 0xffe0a8d8 : 0xff7a1f6b, true); box.addView(v);
        }
        TextView x = K.text(m, u.optString(1), 15, K.fg(), false); x.setPaddingRelative(0, K.dp(8), 0, 0); x.setLineSpacing(0, 1.15f); box.addView(x);
        new Ask(m).setView(box)
            .setPositiveButton("📚 " + T.t("Bible Dictionary"), new DialogInterface.OnClickListener() { public void onClick(DialogInterface di, int w) { m.openDict("measure-" + id); } })
            .setNeutralButton(T.t("Measures and money"), new DialogInterface.OnClickListener() { public void onClick(DialogInterface di, int w) { PageActivity.open(m, PageActivity.MEASURES + "#ms-" + id); } })
            .setNegativeButton(T.t("Close"), null).show();
    }
}
