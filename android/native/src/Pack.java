/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.util.HashMap;
import java.util.Map;
import java.util.zip.GZIPInputStream;

/** 4.7 · the offline pack inside the app (assets/pack, made from the website by GitHub): the nine Bibles of the app's
    languages, the dictionary, the maps, the cross-references and Greek and Hebrew words, the Church Fathers, Today with
    God for about two years, the Prayer and You Today pages, Churches near me and the games. With it the app works with
    no internet, even on its very first start. The website, when it can be reached, only brings what is newer. */
final class Pack {
    static final String DIR = "pack/";
    static JSONObject manifest;
    static volatile boolean ready;   // the files are where the app reads them

    static boolean has(String rel) { try { InputStream in = K.app.getAssets().open(DIR + rel); in.close(); return true; } catch (Throwable t) { return false; } }

    static byte[] bytes(String rel) {
        try {
            InputStream in = K.app.getAssets().open(DIR + rel);
            if (rel.endsWith(".gz")) in = new GZIPInputStream(in);
            ByteArrayOutputStream b = new ByteArrayOutputStream(); byte[] buf = new byte[65536]; int n;
            while ((n = in.read(buf)) > 0) b.write(buf, 0, n);
            in.close(); return b.toByteArray();
        } catch (Throwable t) { return null; }
    }

    static String text(String rel) { byte[] b = bytes(rel); try { return b == null ? null : new String(b, "UTF-8"); } catch (Throwable t) { return null; } }

    static JSONObject manifest() {
        if (manifest == null) { try { manifest = new JSONObject(text("manifest.json")); } catch (Throwable t) { manifest = new JSONObject(); } }
        return manifest;
    }

    static boolean present() { return manifest().length() > 0; }

    // ---------- the Bibles ----------
    static boolean hasBible(String tr) { return has("bibles/" + tr + "/books.json"); }

    static JSONArray books(String tr) { try { return new JSONArray(text("bibles/" + tr + "/books.json")); } catch (Throwable t) { return null; } }

    /** one book as the website gives it: [{chapter, verse, text}] */
    static JSONArray book(String tr, String code) {
        try {
            JSONArray rows = new JSONArray(text("bibles/" + tr + "/" + code + ".json.gz")), out = new JSONArray();
            for (int i = 0; i < rows.length(); i++) { JSONArray r = rows.getJSONArray(i); out.put(new JSONObject().put("chapter", r.getInt(0)).put("verse", r.getInt(1)).put("text", r.getString(2))); }
            return out;
        } catch (Throwable t) { return null; }
    }

    // ---------- once, after each new pack: everything to where the app reads it ----------
    static void start() {
        if (!present()) { ready = true; return; }
        final String made = manifest().optString("made");
        // the website's list of Bibles and book names, until the website is reached
        if (K.info().length() == 0) { String i = text("info.json"); if (i != null) Db.get().setKv("info", i); }
        if (made.equals(Db.get().kv("pack_made"))) { ready = true; return; }
        K.bg.execute(new Runnable() { public void run() {
            try {
                copy("data");
                Db.get().setKv("pack_made", made);
            } catch (Throwable t) {}
            ready = true;
            Dl.tell(true);   // the pages that wait for files (the reader's people and places) look again
        } });
    }

    /** the folder's files into the app's files (a file the website brought later is newer and stays) */
    static void copy(String folder) throws Exception {
        String[] list = K.app.getAssets().list(DIR + folder);
        if (list == null) return;
        for (String n : list) {
            String rel = folder + "/" + n;
            String[] sub = K.app.getAssets().list(DIR + rel);
            if (sub != null && sub.length > 0) { copy(rel); continue; }
            String target = rel.substring("data/".length());
            File f = Db.get().file(target);
            if (f.exists() && f.lastModified() > packTime() && !refresh(target)) continue;
            f.getParentFile().mkdirs();
            InputStream in = K.app.getAssets().open(DIR + rel);
            File tmp = new File(f.getPath() + ".part"); FileOutputStream o = new FileOutputStream(tmp);
            byte[] buf = new byte[65536]; int k; while ((k = in.read(buf)) > 0) o.write(buf, 0, k);
            in.close(); o.close(); tmp.renameTo(f);
        }
    }

    /** 4.45: the folders the pack names in "refresh" (the dictionary) are always brought up to date */
    static boolean refresh(String target) {
        JSONArray r = manifest().optJSONArray("refresh"); if (r == null) return false;
        for (int i = 0; i < r.length(); i++) if (target.startsWith(r.optString(i, "\u0000"))) return true;
        return false;
    }

    static long packTime() {
        try { return new java.text.SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss", java.util.Locale.US).parse(manifest().optString("made").substring(0, 19)).getTime(); } catch (Throwable t) { return 0; }
    }

    // ---------- Today with God ----------
    static final Map<String, Map<String, JSONObject>> days = new HashMap<>();

    static synchronized JSONObject day(String lang, String iso) {
        Map<String, JSONObject> m = days.get(lang);
        if (m == null) {
            m = new HashMap<>();
            try { JSONArray a = new JSONObject(text("today/" + lang + ".json.gz")).getJSONArray("days"); for (int i = 0; i < a.length(); i++) m.put(a.getJSONObject(i).optString("date"), a.getJSONObject(i)); } catch (Throwable t) {}
            days.put(lang, m);
        }
        return m.get(iso);
    }

    /** 4.8: the Church's days from a month ago to two months ahead, for the Daily Helps (newest data first: what the
        Today screen fetched, then the pack) */
    static String daysJson(String lang) { return daysJson(lang, null, 92); }

    static String daysJson(String lang, String from, int n) {
        JSONArray out = new JSONArray();
        java.text.SimpleDateFormat f = new java.text.SimpleDateFormat("yyyy-MM-dd", java.util.Locale.US);
        java.util.Calendar c = java.util.Calendar.getInstance();
        try { if (from != null && from.length() == 10) c.setTime(f.parse(from)); else c.add(java.util.Calendar.DAY_OF_MONTH, -31); } catch (Throwable t) { c.add(java.util.Calendar.DAY_OF_MONTH, -31); }
        JSONArray fetched = Db.get().kvJson("today_" + lang).optJSONArray("days");
        Map<String, JSONObject> net = new HashMap<>();
        if (fetched != null) for (int i = 0; i < fetched.length(); i++) { JSONObject d = fetched.optJSONObject(i); if (d != null) net.put(d.optString("date"), d); }
        for (int i = 0; i < n; i++) {
            String iso = f.format(c.getTime()); c.add(java.util.Calendar.DAY_OF_MONTH, 1);
            JSONObject d = net.get(iso); if (d == null) d = day(lang, iso); if (d == null) d = day("en", iso);
            if (d != null) out.put(d);
        }
        return out.toString();
    }

    // ---------- the pages made from the website (Prayer, You Today) ----------
    static String page(String key, String lang) { String h = text("pages/" + key + "-" + lang + ".html"); return h != null ? h : text("pages/" + key + "-en.html"); }

    // ---------- Churches near me ----------
    static String church(String name) { return text("churches/" + name); }

    // ---------- Good Fun ----------
    static JSONObject games;
    static synchronized JSONObject games() { if (games == null) { try { games = new JSONObject(text("games/index.json")); } catch (Throwable t) { games = new JSONObject(); } } return games; }
}
