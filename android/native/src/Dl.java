package today.knowingjesus.biblecorner;

import org.json.JSONArray;
import org.json.JSONObject;

import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.atomic.AtomicInteger;

/** Fetching what the app keeps on the phone, four files at a time, with its progress. */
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

    /** bibles: codes; langs: the dictionary, maps and Today in these languages; fathers: their writings and commentary */
    static void start(final List<String> bibles, final List<String> langs, final boolean maps, final boolean fathers) {
        if (busy) return;
        busy = true; stop = false; done.set(0); total.set(0); errors.set(0); what = "";
        tell(true);
        new Thread() { public void run() {
            try {
                JSONObject info = Net.info(true);
                for (String tr : bibles) { if (stop) break; bible(tr); }
                if (!stop && langs != null && !langs.isEmpty()) { dictionary(langs); today(langs); }
                if (!stop && maps) maps(langs);
                if (!stop && fathers) { library(); commentary(info.optJSONArray("commentary")); study(); }
            } catch (Throwable t) { errors.incrementAndGet(); }
            busy = false; what = "";
            tell(true);
        } }.start();
    }

    /** 4.48: a recording: its chapters (book -> chapters), two at a time; what is here already is not fetched again */
    static void audio(final String tr, final String track, final java.util.Map<String, List<Integer>> want) {
        if (busy) return;
        busy = true; stop = false; done.set(0); total.set(0); errors.set(0); what = "";
        tell(true);
        new Thread() { public void run() {
            try {
                ExecutorService ex = Executors.newFixedThreadPool(2);
                for (final java.util.Map.Entry<String, List<Integer>> e : want.entrySet()) for (final int c : e.getValue()) {
                    total.incrementAndGet();
                    ex.execute(new Runnable() { public void run() {
                        if (stop) return;
                        String b = e.getKey();
                        try {
                            java.io.File f = Audio.file(tr, track, b, c);
                            if (!f.exists()) {
                                JSONObject d = Net.ajax("kjtb_audio", Net.map("tr", Player.atr(tr), "book", b, "ch", "" + c, "track", track), null).optJSONObject("data");
                                if (d == null || d.optString("url").length() == 0) throw new Exception("none");
                                String rel = f.getPath().substring(Db.get().files.getPath().length() + 1);
                                byte[] mp3 = Net.get(d.optString("url"), null, 180000, true); good("x.mp3", mp3);
                                JSONArray v = d.optJSONArray("v"); Db.get().writeFile(rel.replace(".mp3", ".json"), new JSONObject().put("v", v == null ? new JSONArray() : v).toString().getBytes("UTF-8"));
                                Db.get().writeFile(rel, mp3);
                            }
                        } catch (Throwable t) { errors.incrementAndGet(); }
                        step("🎧 " + K.bookName(b, tr) + " " + c + "  ·  " + (done.get() + 1) + " / " + total.get());
                    } });
                }
                ex.shutdown(); ex.awaitTermination(12, TimeUnit.HOURS);
            } catch (Throwable t) { errors.incrementAndGet(); }
            busy = false; what = "";
            tell(true);
        } }.start();
    }

    private static void pool(List<Runnable> jobs) throws InterruptedException {
        ExecutorService ex = Executors.newFixedThreadPool(4);
        for (Runnable r : jobs) ex.execute(r);
        ex.shutdown(); ex.awaitTermination(2, TimeUnit.HOURS);
    }

    private static void bible(final String tr) throws Exception {
        boolean built = Db.builtIn(tr);
        if (built) Db.get().importBuiltIn(tr, null);   // 4.0: inside the app already (the 66 books)
        if (built && !Net.online()) return;
        what = T.t("The Holy Bible") + " · " + K.shortBible(tr); tell(true);
        JSONObject r = Net.ajax("kjtb_data", Net.map("op", "books", "tr", tr), null);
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
                String code = b.optString("book_code"), name = b.optString("book", code);
                try {
                    JSONObject rr = Net.ajax("kjtb_data", Net.map("op", "offline_book", "tr", tr, "book", code), null);
                    if (rr.optBoolean("success") && rr.optJSONArray("data") != null && rr.getJSONArray("data").length() > 0) Db.get().putBook(tr, code, name, n, rr.getJSONArray("data")); else errors.incrementAndGet();
                } catch (Throwable t) { errors.incrementAndGet(); }
                step(T.t("The Holy Bible") + " · " + name);
            } });
        }
        pool(jobs);
    }

    private static void files(final List<String> rels, final String label) throws InterruptedException {
        total.addAndGet(rels.size());
        List<Runnable> jobs = new ArrayList<>();
        for (final String rel : rels) jobs.add(new Runnable() { public void run() {
            if (stop) return;
            try { byte[] d = Net.file(rel); good(rel, d); Db.get().writeFile(rel, d); } catch (Throwable t) { errors.incrementAndGet(); }   // 4.26: a broken file never replaces a good one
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
        byte[] idx = Net.file("library/index.json");
        good("library/index.json", idx);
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
            try { Db.get().writeFile(rel.replace("../assets/", ""), Net.file(rel)); } catch (Throwable t) {}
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
