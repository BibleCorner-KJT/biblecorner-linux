/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import org.json.JSONArray;
import org.json.JSONObject;

import java.util.Calendar;
import java.util.Iterator;

/** 4.62: the hymns of Christmas and Pascha (assets/hymns.json, the same as the website): always among the prayers,
    and on Today with God in their season (25 December to 5 January, 7 to 13 January for the old calendar, and from
    Pascha to the eve of the Ascension). */
final class Hymns {
    static JSONObject all;
    static synchronized JSONObject all() {
        if (all == null) try {
            java.io.InputStream in = K.app.getAssets().open("hymns.json"); java.io.ByteArrayOutputStream b = new java.io.ByteArrayOutputStream();
            byte[] buf = new byte[8192]; int n; while ((n = in.read(buf)) > 0) b.write(buf, 0, n); in.close();
            all = new JSONObject(b.toString("UTF-8"));
        } catch (Throwable t) { all = new JSONObject(); }
        return all;
    }
    static String say(JSONObject h, String part) { JSONObject o = h.optJSONObject(part); return o == null ? "" : o.optString(K.lang(), o.optString("en")); }

    /** the hymn of this day, or null */
    static JSONObject of(Calendar day) {
        int md = (day.get(Calendar.MONTH) + 1) * 100 + day.get(Calendar.DAY_OF_MONTH), y = day.get(Calendar.YEAR);
        if (md >= 1225 || md <= 105 || (md >= 107 && md <= 113)) return all().optJSONObject("christmas");
        int a = y % 4, b = y % 7, c = y % 19, d = (19 * c + 15) % 30, e = (2 * a + 4 * b - d + 34) % 7, x = d + e + 114;
        Calendar p = Calendar.getInstance(); p.clear(); p.set(y, x / 31 - 1, x % 31 + 1, 12, 0); p.add(Calendar.DAY_OF_MONTH, 13);   // Julian to civil calendar (1900 to 2099)
        Calendar q = Calendar.getInstance(); q.clear(); q.set(y, day.get(Calendar.MONTH), day.get(Calendar.DAY_OF_MONTH), 12, 0);
        long n = Math.round((q.getTimeInMillis() - p.getTimeInMillis()) / 86400000.0);
        return n >= 0 && n <= 38 ? all().optJSONObject("pascha") : null;
    }

    /** the prayers with the hymns (when the kept copy of the website's page is from before them) */
    static JSONArray with(JSONArray ps) {
        JSONArray out = new JSONArray();
        try {
            for (int i = 0; ps != null && i < ps.length(); i++) if (ps.getJSONObject(i).optString("id").endsWith("-hymn")) return ps;
            JSONArray hy = new JSONArray(); Iterator<String> ks = all().keys();
            while (ks.hasNext()) { String k = ks.next(); JSONObject h = all().getJSONObject(k);
                hy.put(new JSONObject().put("id", k + "-hymn").put("title", say(h, "title")).put("by", say(h, "by")).put("icon", "🎶").put("blocks", new JSONArray().put(new JSONObject().put("t", say(h, "text"))))); }
            boolean in = false;
            for (int i = 0; ps != null && i < ps.length(); i++) {
                JSONObject p = ps.getJSONObject(i);
                if (!in && (p.optString("id").equals("creed") || p.optString("id").equals("poem"))) { for (int j = 0; j < hy.length(); j++) out.put(hy.get(j)); in = true; }
                out.put(p);
            }
            if (!in) for (int j = 0; j < hy.length(); j++) out.put(hy.get(j));
        } catch (Throwable t) { return ps; }
        return out;
    }
}
