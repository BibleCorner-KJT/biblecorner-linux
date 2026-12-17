package today.knowingjesus.biblecorner;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.ByteArrayOutputStream;
import java.io.InputStream;

/** 4.7 · the app's own words in the language chosen in Downloads (the same words as the Linux app, assets/i18n.json:
    {"English words": [ar, el, es, fr, hi, ru, tl, zh]}). Words not yet translated stay in English. */
final class T {
    static final String ORDER = "ar el es fr hi ru tl zh de";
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

    static String t(String s) {
        if (s == null || K.app == null) return s;
        String l;
        try { l = K.lang(); } catch (Throwable t) { return s; }
        if (l == null || l.equals("en")) return s;
        int i = ORDER.indexOf(l); if (i < 0 || l.length() != 2) return s;
        String core = s.trim(); if (core.length() == 0) return s;
        JSONArray a = words().optJSONArray(core);
        if (a == null) return s;
        String w = a.optString(i / 3, ""); if (w.length() == 0) return s;
        int lead = s.indexOf(core);
        return s.substring(0, lead) + w + s.substring(lead + core.length());
    }

    /** 4.8: the screens from right to left in Arabic */
    static void direction(android.view.View v) { try { v.setLayoutDirection(rtl() ? android.view.View.LAYOUT_DIRECTION_RTL : android.view.View.LAYOUT_DIRECTION_LTR); } catch (Throwable t) {} }

    static boolean rtl() { try { return "ar".equals(K.lang()); } catch (Throwable t) { return false; } }
}
