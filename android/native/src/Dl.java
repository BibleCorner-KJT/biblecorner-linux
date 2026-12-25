/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import org.json.JSONArray;
import org.json.JSONObject;

import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicInteger;

/** Fetching what the app keeps on the phone, four files at a time, with its progress. 4.50: also with the screen off, and it goes on after a break. */
final class Dl {
    interface Listener { void changed(); }
    static final List<Listener> listeners = new ArrayList<>();
    static volatile boolean busy, stop;
    static final AtomicInteger done = new AtomicInteger(), total = new AtomicInteger(), errors = new AtomicInteger();
    static volatile String what = "";
    static long lastTell;

    static void tell(boolean force) {
        long now = System.currentTimeMillis();
        if (!force && now - lastTell < 150) return;
        lastTell = now;
        K.ui.post(new Runnable() { public void run() { for (Listener l : new ArrayList<>(listeners)) l.changed(); } });
    }

    /** 4.26: is what came a whole file of its kind? (else an exception, and the file here is kept) */
    static void good(String name, byte[] d) throws Exception {
        if (d == null || d.length < 4) throw new Exception("empty");
        String n = name.toLowerCase(java.util.Locale.ROOT);
        if (n.endsWith(".json.gz")) {
            java.io.InputStream in = new java.util.zip.GZIPInputStream(new java.io.ByteArrayInputStream(d));
            java.io.ByteArrayOutputStream o = new java.io.ByteArrayOutputStream(); byte[] b = new byte[65536]; int k;
            while ((k = in.read(b)) > 0) o.write(b, 0, k);
            json(new String(o.toByteArray(), "UTF-8"));
        } else if (n.endsWith(".json")) json(new String(d, "UTF-8"));
        else if (n.endsWith(".jpg") || n.endsWith(".jpeg")) { if ((d[0] & 0xff) != 0xFF || (d[1] & 0xff) != 0xD8) throw new Exception("not a picture"); }
        else if (n.endsWith(".mp3")) { if (d.length < 1024 || !((d[0] == 'I' && d[1] == 'D' && d[2] == '3') || (d[0] & 0xff) == 0xFF)) throw new Exception("not a recording"); }
    }
    private static void json(String s) throws Exception {
        String t = s.trim();
        if (t.startsWith("[")) new JSONArray(t); else new JSONObject(t);
    }

    static void step(String w) { done.incrementAndGet(); what = w; tell(false); }

    /* ---------------- 4.50: the queue. What was asked for is written down on the phone, one thing after the other, and
       crossed out when it is here. So a download goes on with the screen off (DownloadService), waits when the internet
       goes away, tries again when a file fails, and goes on by itself if the phone closed the app (DlJob, or the next
       time the app opens). What has already come is not fetched again. */
    static volatile boolean waiting;   // no internet just now
    static volatile long since;        // when the present thing was asked for: a file newer than this has come already

    private static JSONArray queue() { try { return new JSONArray(K.get("dl_queue", "[]")); } catch (Throwable t) { return new JSONArray(); } }
    static synchronized boolean left() { return queue().length() > 0; }
    private static String key(JSONObject j) { try { JSONObject x = new JSONObject(j.toString()); x.remove("t"); return x.toString(); } catch (Throwable t) { return ""; } }

    private static synchronized boolean add(JSONObject j) {
        JSONArray q = queue(); String k = key(j);
        for (int i = 0; i < q.length(); i++) if (key(q.optJSONObject(i)).equals(k)) return false;
        q.put(j); K.put("dl_queue", q.toString()); return true;
    }
    private static synchronized void crossOut(JSONObject j) {
        JSONArray q = queue(), r = new JSONArray(); String k = key(j);
        for (int i = 0; i < q.length(); i++) if (!key(q.optJSONObject(i)).equals(k)) r.put(q.optJSONObject(i));
        K.put("dl_queue", r.toString());
    }
    /** the next thing, or null: then the run has ended */
    private static synchronized JSONObject next() {
        JSONObject j = stop ? null : queue().optJSONObject(0);
        if (j == null) busy = false;
        return j;
    }
    /** Stop: what is left is forgotten too */
    static synchronized void cancel() { stop = true; K.put("dl_queue", "[]"); if (K.app != null) DlJob.off(K.app); }

    /** bibles: codes; langs: the dictionary, maps and Today in these languages; fathers: their writings and commentary */
    static void start(List<String> bibles, List<String> langs, boolean maps, boolean fathers) {
        try {
            JSONObject j = new JSONObject().put("k", "set").put("b", new JSONArray(bibles)).put("m", maps).put("f", fathers).put("t", System.currentTimeMillis());
            if (langs != null) j.put("l", new JSONArray(langs));
            add(j);
        } catch (Throwable t) {}
        go();
    }

    /** 4.48: a recording: its chapters (book -> chapters), two at a time; what is here already is not fetched again */
    static void audio(String tr, String track, java.util.Map<String, List<Integer>> want) {
        try {
            JSONObject w = new JSONObject(); for (java.util.Map.Entry<String, List<Integer>> e : want.entrySet()) w.put(e.getKey(), new JSONArray(e.getValue()));
            add(new JSONObject().put("k", "audio").put("tr", tr).put("track", track).put("w", w).put("o", new JSONArray(want.keySet())).put("t", System.currentTimeMillis()));
        } catch (Throwable t) {}
        go();
    }

    /** what was left (the phone closed the app, or was switched off) goes on */
    static void resume() { if (!busy && left()) go(); }

    private static synchronized void go() {
        if (K.app != null) DlJob.on(K.app);
        if (busy) return;
        busy = true; stop = false; waiting = false; done.set(0); total.set(0); errors.set(0); what = "";
        DownloadService.show(K.app);
        tell(true);
        new Thread() { public void run() {
            JSONObject j;
            while ((j = next()) != null) {
                since = j.optLong("t", Long.MAX_VALUE);
                try { if (j.optString("k").equals("audio")) recording(j); else set(j); } catch (Throwable t) { if (!stop) errors.incrementAndGet(); }
                if (!stop) crossOut(j);
            }
            what = ""; waiting = false;
            if (!left()) DlJob.off(K.app);
            DlJob.ended();
            tell(true);
        } }.start();
    }

    private static List<String> list(JSONArray a) { List<String> r = new ArrayList<>(); if (a != null) for (int i = 0; i < a.length(); i++) r.add(a.optString(i)); return r; }

    private static void set(JSONObject j) throws Exception {
        List<String> langs = j.has("l") ? list(j.optJSONArray("l")) : null;
        JSONObject info = Net.info(true);
        for (String tr : list(j.optJSONArray("b"))) { if (stop) break; try { bible(tr); } catch (Exception e) { if (!stop) errors.incrementAndGet(); } }
        if (!stop && langs != null && !langs.isEmpty()) { dictionary(langs); today(langs); }
        if (!stop && j.optBoolean("m")) maps(langs);
        if (!stop && j.optBoolean("f")) { library(); commentary(info.optJSONArray("commentary")); study(); }
    }

    interface Get<T> { T get() throws Exception; }
    /** one file or answer: waits while there is no internet, and tries again (after 2, 4, 8 and 16 seconds) when it fails */
    static <T> T keep(Get<T> g) throws Exception {
        int n = 0;
        while (true) {
            online();
            if (stop) throw new Exception("stopped");
            try { return g.get(); }
            catch (Exception e) {
                String s = "" + e.getMessage();
                if (stop || s.equals("none") || (s.startsWith("HTTP 4") && !s.equals("HTTP 429") && !s.equals("HTTP 408"))) throw e;
                if (Net.online() && ++n >= 5) throw e;
                for (long z = 1000L << Math.max(1, n); z > 0 && !stop; z -= 500) Thread.sleep(500);
            }
        }
    }
    /** waits for the internet; after ten minutes the phone may rest: DlJob goes on when the internet is back */
    private static void online() throws Exception {
        long t0 = System.currentTimeMillis();
        while (!stop && !Net.online()) {
            waiting = true; tell(false);
            if (System.currentTimeMillis() - t0 > 600000L) { stop = true; break; }
            Thread.sleep(2000);
        }
        if (waiting) { waiting = false; tell(true); }
    }
    static String now() { return waiting ? T.t("Waiting for the internet…") : what.isEmpty() ? T.t("Getting ready…") : what; }
    static int percent() { return total.get() <= 0 ? -1 : (int) Math.min(100, 100L * done.get() / total.get()); }

    private static void recording(JSONObject j) throws Exception {
        final String tr = j.optString("tr"), track = j.optString("track"); JSONObject w = j.getJSONObject("w");
        ExecutorService ex = Executors.newFixedThreadPool(2);
        for (final String b : list(j.optJSONArray("o"))) { JSONArray cs = w.optJSONArray(b); for (int i = 0; cs != null && i < cs.length(); i++) {
            final int c = cs.optInt(i);
            total.incrementAndGet();
            ex.execute(new Runnable() { public void run() {
                if (stop) return;
                try {
                    final java.io.File f = Audio.file(tr, track, b, c);
                    if (!f.exists()) keep(new Get<Boolean>() { public Boolean get() throws Exception {
                        JSONObject d = Net.ajax("kjtb_audio", Net.map("tr", Player.atr(tr), "book", b, "ch", "" + c, "track", track), null).optJSONObject("data");
                        if (d == null || d.optString("url").length() == 0) throw new Exception("none");
                        String rel = f.getPath().substring(Db.get().files.getPath().length() + 1);
                        byte[] mp3 = Net.get(d.optString("url"), null, 60000, true); good("x.mp3", mp3);
                        JSONArray v = d.optJSONArray("v"); Db.get().writeFile(rel.replace(".mp3", ".json"), new JSONObject().put("v", v == null ? new JSONArray() : v).toString().getBytes("UTF-8"));
                        Db.get().writeFile(rel, mp3);
                        return true;
                    } });
                } catch (Throwable t) { if (!stop) errors.incrementAndGet(); }
                if (!stop) step("🎧 " + K.bookName(b, tr) + " " + c + "  ·  " + (done.get() + 1) + " / " + total.get());
            } });
        } }
        ex.shutdown(); ex.awaitTermination(48, TimeUnit.HOURS);
    }

    private static void pool(List<Runnable> jobs) throws InterruptedException {
        ExecutorService ex = Executors.newFixedThreadPool(4);
        for (Runnable r : jobs) ex.execute(r);
        ex.shutdown(); ex.awaitTermination(48, TimeUnit.HOURS);
    }

    private static void bible(final String tr) throws Exception {
        boolean built = Db.builtIn(tr);
        if (built) Db.get().importBuiltIn(tr, null);   // 4.0: inside the app already (the 66 books)
        if (built && !Net.online()) return;
        what = T.t("The Holy Bible") + " · " + K.shortBible(tr); tell(true);
        JSONObject r = keep(new Get<JSONObject>() { public JSONObject get() throws Exception { return Net.ajax("kjtb_data", Net.map("op", "books", "tr", tr), null); } });
        JSONArray books = r.optBoolean("success") ? r.optJSONArray("data") : null;
        if (books == null) { if (!built) errors.incrementAndGet(); return; }
        // 4.5: the books already here keep their text and take the website's order; only the missing ones are fetched
        // (for the King James Version: Tobit, Judith, Wisdom, Sirach, Baruch, the Maccabees and the others)
        List<JSONObject> need = new ArrayList<>(); List<Integer> at = new ArrayList<>();
        for (int i = 0; i < books.length(); i++) {
            JSONObject b = books.getJSONObject(i);
            if (Db.get().hasBook(tr, b.optString("book_code"))) Db.get().setOrd(tr, b.optString("book_code"), i);
            else { need.add(b); at.add(i); }
        }
        total.addAndGet(need.size());
        List<Runnable> jobs = new ArrayList<>();
        for (int k = 0; k < need.size(); k++) {
            final int n = at.get(k); final JSONObject b = need.get(k);
            jobs.add(new Runnable() { public void run() {
                if (stop) return;
                final String code = b.optString("book_code"), name = b.optString("book", code);
                try {
                    JSONObject rr = keep(new Get<JSONObject>() { public JSONObject get() throws Exception { return Net.ajax("kjtb_data", Net.map("op", "offline_book", "tr", tr, "book", code), null); } });
                    if (rr.optBoolean("success") && rr.optJSONArray("data") != null && rr.getJSONArray("data").length() > 0) Db.get().putBook(tr, code, name, n, rr.getJSONArray("data")); else errors.incrementAndGet();
                } catch (Throwable t) { if (stop) return; errors.incrementAndGet(); }
                step(T.t("The Holy Bible") + " · " + name);
            } });
        }
        pool(jobs);
    }

    /** 4.50: this file came already since it was asked for (the download was cut off and goes on) */
    private static boolean come(String rel) { java.io.File f = Db.get().file(rel); return f.exists() && f.length() > 0 && f.lastModified() >= since; }
    private static byte[] fetch(final String rel) throws Exception {
        return keep(new Get<byte[]>() { public byte[] get() throws Exception { byte[] d = Net.file(rel); good(rel, d); return d; } });
    }

    private static void files(final List<String> rels, final String label) throws InterruptedException {
        total.addAndGet(rels.size());
        List<Runnable> jobs = new ArrayList<>();
        for (final String rel : rels) jobs.add(new Runnable() { public void run() {
            if (stop) return;
            try { if (!come(rel)) Db.get().writeFile(rel, fetch(rel)); } catch (Throwable t) { if (stop) return; errors.incrementAndGet(); }   // 4.26: a broken file never replaces a good one
            step(label);
        } });
        pool(jobs);
    }

    private static void dictionary(List<String> langs) throws Exception {
        List<String> f = new ArrayList<>();
        if (!langs.contains("en")) f.add("dictionary/en.json");
        for (String l : langs) f.add("dictionary/" + l + ".json");
        f.add("dictionary/people.json");
        f.add("dictionary/names.json");   // 4.38: the meaning of every name
        for (String l : langs) if (!l.equals("en")) f.add("dictionary/names-" + l + ".json");
        files(f, T.t("Bible Dictionary"));
    }

    private static void maps(List<String> langs) throws Exception {
        List<String> f = new ArrayList<>();
        for (String x : new String[]{"base.json", "places.json", "stories.json", "words.json", "chapters.json", "ident.json"}) f.add("maps/" + x);
        if (langs != null) for (String l : langs) if (!l.equals("en")) f.add("maps/names-" + l + ".json");
        f.add("maps/relief/overview.jpg");
        for (int r = 0; r < 3; r++) for (int c = 0; c < 6; c++) f.add("maps/relief/t" + r + "-" + c + ".jpg");
        files(f, T.t("Bible Maps"));
    }

    private static void library() throws Exception {
        byte[] idx = fetch("library/index.json");
        Db.get().writeFile("library/index.json", idx);
        JSONArray a = new JSONArray(new String(idx, "UTF-8"));
        List<String> f = new ArrayList<>();
        for (int i = 0; i < a.length(); i++) f.add("library/" + a.getJSONObject(i).getString("id") + ".json.gz");
        files(f, T.t("The Church Fathers"));
    }

    private static void commentary(JSONArray books) throws Exception {
        if (books == null) return;
        List<String> f = new ArrayList<>();
        for (int i = 0; i < books.length(); i++) f.add("fathers/" + books.getString(i) + ".json.gz");
        files(f, T.t("The Church Fathers on the Bible"));
    }

    /** for the reader: cross-references, the Greek and Hebrew words (with their lexicon) and the words of Christ in red */
    static void study() throws Exception {
        String[] ot = "GEN EXO LEV NUM DEU JOS JDG RUT 1SA 2SA 1KI 2KI 1CH 2CH EZR NEH EST JOB PSA PRO ECC SNG ISA JER LAM EZK DAN HOS JOL AMO OBA JON MIC NAM HAB ZEP HAG ZEC MAL".split(" ");
        List<String> f = new ArrayList<>();
        JSONObject en = K.info().optJSONObject("books") != null ? K.info().optJSONObject("books").optJSONObject("en") : null;
        for (String b : ot) { f.add("xref/" + b + ".json"); f.add("words/" + b + ".json.gz"); }
        for (String b : K.NT) { f.add("xref/" + b + ".json"); f.add("words/" + b + ".json.gz"); if (en != null && en.has(b)) f.add("../assets/red-letters/" + en.optString(b) + ".json"); }
        f.add("words/lexicon.json.gz");
        total.addAndGet(f.size());
        List<Runnable> jobs = new ArrayList<>();
        for (final String rel : f) jobs.add(new Runnable() { public void run() {
            if (stop) return;
            String to = rel.replace("../assets/", ""); try { if (!come(to)) Db.get().writeFile(to, fetch(rel)); } catch (Throwable t) { if (stop) return; }
            step(T.t("For the reader"));
        } });
        pool(jobs);
    }

    static void today(List<String> langs) {
        for (String l : langs) {
            try {
                JSONObject r = Net.ajax("kjtb_desk", Net.map("op", "today", "lang", l, "days", "62"), null);
                if (r.optBoolean("success")) Db.get().setKv("today_" + l, r.getJSONObject("data").toString());
            } catch (Throwable t) {}
            step(T.t("Today with God"));
        }
    }

    static boolean haveBible() { return !Db.get().bibles().isEmpty(); }
}
