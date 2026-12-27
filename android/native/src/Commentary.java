/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;
import java.util.ArrayList;
import java.util.List;
import java.util.TreeSet;

import org.json.JSONArray;
import org.json.JSONObject;

/** 4.64: which verses the Church Fathers speak of, in the numbering of the Bible being read (the Russian, Greek and Dutch
    Bibles number some Psalms and verses in another way than the King James Version, whose numbers the commentary uses).
    assets/fathers-verses.json comes from the website's plugin; the Linux app has the same file. */
final class Commentary {
    static JSONObject data;
    static synchronized JSONObject data() {
        if (data == null) try {
            java.io.InputStream in = K.app.getAssets().open("fathers-verses.json"); java.io.ByteArrayOutputStream b = new java.io.ByteArrayOutputStream(); byte[] buf = new byte[16384]; int n;
            while ((n = in.read(buf)) > 0) b.write(buf, 0, n); in.close(); data = new JSONObject(b.toString("UTF-8"));
        } catch (Throwable t) { data = new JSONObject(); }
        return data;
    }
    static boolean on() { return "1".equals(K.get("fathersMarks", "1")); }
    static String scheme(String tr) { JSONObject s = data().optJSONObject("schemes"); return s == null || tr == null ? "" : s.optString(tr, ""); }

    /** the verses of this chapter that have commentary (none when the marks are turned off) */
    static TreeSet<Integer> marked(String tr, String code, int ch) {
        TreeSet<Integer> out = new TreeSet<>(); if (!on()) return out;
        JSONObject m = data().optJSONObject("marks"); if (m == null) return out;
        String s = scheme(tr); JSONObject t = m.optJSONObject(s.length() > 0 ? s : "kjv"), b = t == null ? null : t.optJSONObject(code);
        if (b == null) { t = m.optJSONObject("kjv"); b = t == null ? null : t.optJSONObject(code); }
        String r = b == null ? "" : b.optString("" + ch, ""); if (r.length() == 0) return out;
        for (String x : r.split(",")) { int k = x.indexOf('-'), a = Integer.parseInt(k < 0 ? x : x.substring(0, k)), z = k < 0 ? a : Integer.parseInt(x.substring(k + 1)); for (int i = a; i <= z; i++) out.add(i); }
        return out;
    }

    /** a King James chapter and verse in this Bible's own numbers */
    static int[] map(String s, String code, int c, int v) {
        JSONObject all = data().optJSONObject("vers"); JSONArray t = all == null ? null : all.optJSONArray(s);
        if (t != null) for (int i = 0; i < t.length(); i++) { JSONArray r = t.optJSONArray(i);
            if (r.optInt(1) == c && v >= r.optInt(2) && v <= r.optInt(3) && code.equals(r.optString(0))) return new int[]{r.optInt(4), r.optInt(5) + v - r.optInt(2)}; }
        return new int[]{c, v};
    }
    /** 4.68: the other way: this Bible's own chapter and verse as "chapter:verse" of the King James Bible (the cross-references and the original words count so); verse 0: the title */
    static String back(String s, String code, int c, int v) { int[] n = kjv(s, code, c, v); return n[0] + ":" + n[1]; }
    static int[] kjv(String s, String code, int c, int v) {
        JSONObject all = data().optJSONObject("vers"); JSONArray t = all == null ? null : all.optJSONArray(s);
        if (t != null) for (int i = 0; i < t.length(); i++) { JSONArray r = t.optJSONArray(i);
            if (r.optInt(4) == c && v >= r.optInt(5) && v <= r.optInt(5) + r.optInt(3) - r.optInt(2) && code.equals(r.optString(0))) return new int[]{r.optInt(1), r.optInt(2) + v - r.optInt(5)}; }
        if (t != null) for (int i = 0; i < t.length(); i++) { JSONArray r = t.optJSONArray(i);   // the title of a Psalm, counted as its first verses
            if (r.optInt(4) == c && r.optInt(2) == 1 && v < r.optInt(5) && code.equals(r.optString(0))) return new int[]{r.optInt(1), 0}; }
        return new int[]{c, v};
    }

    /** {first verse, last verse, row} of the commentary file on this chapter of this Bible; verse 0: the whole chapter */
    static List<Object[]> sayings(JSONObject d, String tr, String code, int ch) {
        List<Object[]> out = new ArrayList<>(); String s = scheme(tr); boolean other = s.length() > 0; JSONObject e = d.optJSONObject("e"); if (e == null) return out;
        for (int kc = other ? ch - 1 : ch; kc <= (other ? ch + 1 : ch); kc++) {
            JSONArray items = e.optJSONArray("" + kc); if (items == null) continue;
            for (int i = 0; i < items.length(); i++) {
                JSONArray r = items.optJSONArray(i); int v1 = r.optInt(0), v2 = Math.max(r.optInt(1), v1);
                if (other) {
                    int[] a = map(s, code, kc, Math.max(1, v1)), z = map(s, code, kc, Math.max(1, v2)); if (a[0] != ch) continue;
                    if (v1 > 0) { v1 = a[1]; v2 = z[0] == a[0] && z[1] >= a[1] ? z[1] : a[1]; } else v2 = 0;
                }
                out.add(new Object[]{v1, v2, r});
            }
        }
        return out;
    }
}
