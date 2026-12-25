/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import org.json.JSONArray;
import org.json.JSONObject;

import java.util.ArrayList;
import java.util.Calendar;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Iterator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.TimeZone;

/** 4.2 · Bible Study Journey (My Reading Journey), as on the website and in the Linux app: "Mark as read" under every
    chapter, progress for every book (grouped the Orthodox way, with the Anagignoskomena), reading plans from the
    Church's life, milestones, reading days and streaks. Kept on the phone; signed in, it is the same record as on the
    website and the computer (kjtb_reading), merged so that nothing read is ever lost. */
final class Journey {
    interface Listener { void changed(); }
    static final List<Listener> listeners = new ArrayList<>();
    static JSONObject S;
    static String note = "";

    static final String[][] GROUPS = {{"law", "The Law · Books of Moses", "ot"}, {"history", "Historical Books", "ot"}, {"wisdom", "Wisdom and Poetry", "ot"}, {"prophets", "The Prophets", "ot"},
        {"anag", "Anagignoskomena · “worthy to be read”", "anag"}, {"appendix", "Appendix of the Slavonic Bible (not counted)", "appendix"},
        {"gospels", "The Holy Gospels", "nt"}, {"acts", "The Acts of the Apostles", "nt"}, {"paul", "The Epistles of St Paul", "nt"}, {"catholic", "The Catholic Epistles", "nt"}, {"revelation", "The Revelation of St John", "nt"}};
    static final Map<String, String[]> CODES = new LinkedHashMap<>();
    static {
        CODES.put("law", "GEN EXO LEV NUM DEU".split(" "));
        CODES.put("history", "JOS JDG RUT 1SA 2SA 1KI 2KI 1CH 2CH EZR NEH EST".split(" "));
        CODES.put("wisdom", "JOB PSA PRO ECC SNG".split(" "));
        CODES.put("prophets", "ISA JER LAM EZK DAN HOS JOL AMO OBA JON MIC NAM HAB ZEP HAG ZEC MAL".split(" "));
        CODES.put("anag", "1ES TOB JDT ESG WIS SIR BAR PRA SUS BEL PRM 1MA 2MA".split(" "));
        CODES.put("appendix", new String[]{"2ES"});
        CODES.put("gospels", "MAT MRK LUK JHN".split(" "));
        CODES.put("acts", new String[]{"ACT"});
        CODES.put("paul", "ROM 1CO 2CO GAL EPH PHP COL 1TH 2TH 1TI 2TI TIT PHM HEB".split(" "));
        CODES.put("catholic", "JAS 1PE 2PE 1JN 2JN 3JN JUD".split(" "));
        CODES.put("revelation", new String[]{"REV"});
    }
    static final Map<String, String> EXTRA = new HashMap<>();
    static {
        String[] e = {"1ES", "1 Esdras", "2ES", "2 Esdras", "TOB", "Tobit", "JDT", "Judith", "ESG", "Esther (Greek)", "WIS", "Wisdom of Solomon", "SIR", "Wisdom of Sirach", "BAR", "Baruch",
            "PRA", "Prayer of Azariah", "SUS", "Susanna", "BEL", "Bel and the Dragon", "PRM", "Prayer of Manasseh", "1MA", "1 Maccabees", "2MA", "2 Maccabees"};
        for (int i = 0; i < e.length; i += 2) EXTRA.put(e[i], e[i + 1]);
    }
    static JSONObject VERSES = new JSONObject();
    static final List<String[]> BOOKS = new ArrayList<>();   // [code, chapters, group]
    static final Map<String, String[]> BY = new HashMap<>();

    static synchronized void init() {
        if (S != null) return;
        try {
            java.io.InputStream in = K.app.getAssets().open("journey-chapters.json");
            java.io.ByteArrayOutputStream b = new java.io.ByteArrayOutputStream(); byte[] buf = new byte[16384]; int n; while ((n = in.read(buf)) > 0) b.write(buf, 0, n); in.close();
            VERSES = new JSONObject(b.toString("UTF-8"));
        } catch (Throwable t) {}
        for (Map.Entry<String, String[]> g : CODES.entrySet()) for (String c : g.getValue()) {
            JSONArray v = VERSES.optJSONArray(c);
            if (v != null && v.length() > 0) { String[] r = {c, "" + v.length(), g.getKey()}; BOOKS.add(r); BY.put(c, r); }
        }
        JSONObject x = null; try { String s = Db.get().kv("journey"); if (s != null) x = new JSONObject(s); } catch (Throwable t) {}
        S = promote(merge(x, null), today());
    }

    static String testament(String g) { for (String[] x : GROUPS) if (x[0].equals(g)) return x[2]; return "ot"; }
    static int nch(String code) { String[] b = BY.get(code); return b == null ? 0 : Integer.parseInt(b[1]); }

    static String bname(String code) {
        String n = K.bookName(code, null);
        if (n == null || n.equals(code)) { String x = Db.get().bookName("eng-kjv", code); if (x != null) n = x; }
        return n == null || n.isEmpty() || n.equals(code) ? (EXTRA.containsKey(code) ? EXTRA.get(code) : code) : n;
    }
    static String label(String k) { String[] p = k.split("\\."); return bname(p[0]) + " " + p[1]; }

    static List<String> chapters(String... codes) {
        List<String> out = new ArrayList<>();
        for (String c : codes) { int n = nch(c); for (int i = 1; i <= n; i++) out.add(c + "." + i); }
        return out;
    }
    static List<String> chapters(List<String> codes) { return chapters(codes.toArray(new String[0])); }

    /** days since 1 January 1970, here */
    static int today() {
        Calendar c = Calendar.getInstance();
        Calendar u = Calendar.getInstance(TimeZone.getTimeZone("UTC")); u.clear(); u.set(c.get(Calendar.YEAR), c.get(Calendar.MONTH), c.get(Calendar.DAY_OF_MONTH));
        return (int) (u.getTimeInMillis() / 86400000L);
    }
    static Calendar dateOf(int d) { Calendar u = Calendar.getInstance(TimeZone.getTimeZone("UTC")); u.setTimeInMillis(d * 86400000L); return u; }
    static final String[] MON = {"Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"};
    static String fmt(int d) { Calendar x = dateOf(d); if (T.at() >= 0) { java.text.DateFormat f = java.text.DateFormat.getDateInstance(java.text.DateFormat.LONG, T.locale()); f.setTimeZone(TimeZone.getTimeZone("UTC")); return f.format(x.getTime()); }   // 4.48
        return x.get(Calendar.DAY_OF_MONTH) + " " + MON[x.get(Calendar.MONTH)] + " " + x.get(Calendar.YEAR); }

    static JSONObject blank() {
        try {
            return new JSONObject().put("v", 1).put("read", new JSONObject()).put("days", new JSONObject()).put("earned", new JSONObject()).put("church", new JSONObject()).put("parts", new JSONObject())
                .put("plan", JSONObject.NULL).put("settings", new JSONObject().put("anag", true).put("auto", false).put("streaks", true).put("prayer", false).put("at", 0));
        } catch (Throwable t) { return new JSONObject(); }
    }

    static JSONArray union(JSONArray lst) {
        List<int[]> a = new ArrayList<>();
        for (int i = 0; lst != null && i < lst.length(); i++) { JSONArray x = lst.optJSONArray(i); if (x == null || x.length() < 2) continue; int p = x.optInt(0), q = Math.min(x.optInt(1), 999); if (p > 0 && q >= p) a.add(new int[]{p, q}); }
        Collections.sort(a, new java.util.Comparator<int[]>() { public int compare(int[] x, int[] y) { return x[0] != y[0] ? x[0] - y[0] : x[1] - y[1]; } });
        List<int[]> o = new ArrayList<>();
        for (int[] x : a) { if (!o.isEmpty() && x[0] <= o.get(o.size() - 1)[1] + 1) o.get(o.size() - 1)[1] = Math.max(o.get(o.size() - 1)[1], x[1]); else o.add(x); }
        JSONArray out = new JSONArray(); for (int i = 0; i < Math.min(60, o.size()); i++) out.put(new JSONArray().put(o.get(i)[0]).put(o.get(i)[1]));
        return out;
    }

    /** two records together: nothing read is ever lost (as on the website) */
    static JSONObject merge(JSONObject a, JSONObject b) {
        try {
            if (a == null) a = blank(); if (b == null) b = blank();
            JSONObject o = blank(); JSONObject read = o.getJSONObject("read"), days = o.getJSONObject("days"), earned = o.getJSONObject("earned"), church = o.getJSONObject("church"), parts = o.getJSONObject("parts");
            for (JSONObject x : new JSONObject[]{a, b}) {
                JSONObject p = x.optJSONObject("parts");
                if (p != null) for (Iterator<String> it = p.keys(); it.hasNext(); ) { String k = it.next(); JSONArray all = new JSONArray(); JSONArray q = parts.optJSONArray(k); for (int i = 0; q != null && i < q.length(); i++) all.put(q.get(i)); JSONArray r = p.optJSONArray(k); for (int i = 0; r != null && i < r.length(); i++) all.put(r.get(i)); parts.put(k, union(all)); }
                JSONObject c = x.optJSONObject("church");
                if (c != null) for (Iterator<String> it = c.keys(); it.hasNext(); ) { String d = it.next(); JSONObject have = church.optJSONObject(d); if (have == null) { have = new JSONObject(); church.put(d, have); } JSONObject n = c.optJSONObject(d); if (n != null) for (Iterator<String> j = n.keys(); j.hasNext(); ) { String kk = j.next(); have.put(kk, n.get(kk)); } }
                JSONObject rd = x.optJSONObject("read");
                if (rd != null) for (Iterator<String> it = rd.keys(); it.hasNext(); ) {
                    String k = it.next(); JSONArray v = rd.optJSONArray(k); if (v == null || v.length() < 2) continue;
                    int v0 = v.optInt(0), v1 = v.optInt(1), v2 = Math.max(1, v.optInt(2, 1));
                    JSONArray cur = read.optJSONArray(k);
                    read.put(k, cur != null ? new JSONArray().put(Math.min(cur.optInt(0), v0)).put(Math.max(cur.optInt(1), v1)).put(Math.max(cur.optInt(2, 1), v2)) : new JSONArray().put(v0).put(v1).put(v2));
                }
                JSONObject ds = x.optJSONObject("days");
                if (ds != null) for (Iterator<String> it = ds.keys(); it.hasNext(); ) { String d = it.next(); days.put(d, Math.max(days.optInt(d, 0), ds.optInt(d, 0))); }
                JSONObject es = x.optJSONObject("earned");
                if (es != null) for (Iterator<String> it = es.keys(); it.hasNext(); ) { String e = it.next(); earned.put(e, earned.has(e) ? Math.min(earned.optInt(e), es.optInt(e)) : es.optInt(e)); }
            }
            for (String k : new String[]{"plan", "settings"}) {
                Object pa = a.opt(k), pb = b.opt(k);
                long ta = pa instanceof JSONObject ? ((JSONObject) pa).optLong("at") : 0, tb = pb instanceof JSONObject ? ((JSONObject) pb).optLong("at") : 0;
                Object v = tb >= ta ? (pb != null && pb != JSONObject.NULL ? pb : pa) : pa;
                o.put(k, v == null ? JSONObject.NULL : v);
            }
            JSONObject st = blank().getJSONObject("settings"); JSONObject have = o.optJSONObject("settings");
            if (have != null) for (Iterator<String> it = have.keys(); it.hasNext(); ) { String k = it.next(); st.put(k, have.get(k)); }
            o.put("settings", st);
            List<String> drop = new ArrayList<>(); for (Iterator<String> it = parts.keys(); it.hasNext(); ) { String k = it.next(); if (read.has(k) || parts.optJSONArray(k).length() == 0) drop.add(k); }
            for (String k : drop) parts.remove(k);
            return o;
        } catch (Throwable t) { return a != null ? a : blank(); }
    }

    static int vcount(String k) { String[] p = k.split("\\."); JSONArray v = VERSES.optJSONArray(p[0]); try { return v.getInt(Integer.parseInt(p[1]) - 1); } catch (Throwable t) { return 0; } }

    static JSONObject promote(JSONObject o, int day) {
        try {
            JSONObject parts = o.getJSONObject("parts"), read = o.getJSONObject("read");
            List<String> ks = new ArrayList<>(); for (Iterator<String> it = parts.keys(); it.hasNext(); ) ks.add(it.next());
            for (String k : ks) {
                int n = vcount(k); JSONArray p = parts.getJSONArray(k); if (n == 0) continue;
                if (p.length() == 1 && p.getJSONArray(0).optInt(0) <= 1 && p.getJSONArray(0).optInt(1) >= n) { if (!read.has(k)) read.put(k, new JSONArray().put(day).put(day).put(1)); parts.remove(k); }
                else if (read.has(k)) parts.remove(k);
            }
        } catch (Throwable t) {}
        return o;
    }

    static JSONObject settings() { return S.optJSONObject("settings"); }
    static JSONObject read() { return S.optJSONObject("read"); }
    static boolean isRead(String k) { init(); return read().has(k); }
    static boolean counted(String[] b) { return !b[2].equals("appendix") && (!b[2].equals("anag") || settings().optBoolean("anag", true)); }

    static void changed() { K.ui.post(new Runnable() { public void run() { for (Listener l : new ArrayList<>(listeners)) l.changed(); } }); }

    static void save(boolean send) {
        Db.get().setKv("journey", S.toString());
        if (send && Study.user() != null) { K.put("journey_unsent", "1"); K.ui.removeCallbacks(push); K.ui.postDelayed(push, 1500); }
    }
    static final Runnable push = new Runnable() { public void run() { sync(null); } };

    /** send what waits, and bring in what was read on the other devices */
    static void sync(final Runnable done) {
        init();
        if (Study.user() == null || !Net.online()) { if (done != null) K.ui.post(done); return; }
        final String snap = S.toString();
        K.bg.execute(new Runnable() { public void run() {
            try {
                JSONObject i = K.info(); String nonce = i.optString("nonce_study");
                if (nonce.length() > 0) {
                    JSONObject r = Net.ajax("kjtb_reading", null, Net.map("op", "save", "nonce", nonce, "data", snap));
                    if (r.optBoolean("success")) {
                        K.put("journey_unsent", "");
                        JSONObject d = r.optJSONObject("data") != null ? r.getJSONObject("data").optJSONObject("data") : null;
                        if (d != null) synchronized (Journey.class) { S = promote(merge(S, d), today()); save(false); }
                        check(true); changed();
                    }
                }
            } catch (Throwable t) {}
            if (done != null) K.ui.post(done);
        } });
    }

    /** marks the chapter as read; returns the milestones it reached */
    static List<Object[]> mark(String k, String how) {
        init();
        try {
            int t = today(); JSONArray r = read().optJSONArray(k);
            read().put(k, r != null ? new JSONArray().put(r.optInt(0)).put(t).put(Math.max(1, r.optInt(2, 1)) + 1) : new JSONArray().put(t).put(t).put(1));
            JSONObject days = S.getJSONObject("days"); days.put("" + t, days.optInt("" + t, 0) + 1);
            S.getJSONObject("parts").remove(k);
            String[] b = BY.get(k.split("\\.")[0]);
            note = b != null && b[2].equals("gospels") ? "Glory to Thee, O Lord, glory to Thee!" : "auto".equals(how) ? "Marked as read." : "Glory to God!";
        } catch (Throwable x) {}
        save(true); List<Object[]> got = check(false); changed();
        return got;
    }

    static void unmark(String k) {
        try {
            JSONArray r = read().optJSONArray(k); if (r == null) return;
            if (r.optInt(2, 1) > 1) read().put(k, new JSONArray().put(r.optInt(0)).put(r.optInt(1)).put(r.optInt(2) - 1)); else read().remove(k);
            String t = "" + today(); JSONObject days = S.getJSONObject("days");
            if (days.optInt(t) > 0) { days.put(t, days.optInt(t) - 1); if (days.optInt(t) == 0) days.remove(t); }
        } catch (Throwable x) {}
        note = ""; save(true); changed();
    }

    static double partShare(String k) {
        int n = vcount(k); JSONArray p = S.optJSONObject("parts") == null ? null : S.optJSONObject("parts").optJSONArray(k);
        if (n == 0 || p == null) return 0;
        int got = 0; for (int i = 0; i < p.length(); i++) { JSONArray x = p.optJSONArray(i); got += Math.max(0, Math.min(x.optInt(1), n) - x.optInt(0) + 1); }
        return Math.min(1, got / (double) n);
    }

    static final class Stats {
        Map<String, Integer> books = new HashMap<>(); Map<String, int[]> groups = new HashMap<>(); Map<String, Integer> partN = new HashMap<>();
        int read, total, chapters, streak, days, best; int[] ot = new int[2], nt = new int[2];
    }

    static Stats stats() {
        init();
        Stats st = new Stats(); JSONObject rd = read(); st.chapters = rd.length();
        for (String[] b : BOOKS) {
            int n = 0, pn = 0, nc = Integer.parseInt(b[1]);
            for (int i = 1; i <= nc; i++) { String k = b[0] + "." + i; if (rd.has(k)) n++; else if (partShare(k) > 0) pn++; }
            st.books.put(b[0], n); st.partN.put(b[0], pn);
            int[] g = st.groups.get(b[2]); if (g == null) { g = new int[2]; st.groups.put(b[2], g); } g[0] += n; g[1] += nc;
            if (!counted(b)) continue;
            st.read += n; st.total += nc;
            int[] t = testament(b[2]).equals("nt") ? st.nt : st.ot; t[0] += n; t[1] += nc;
        }
        Set<Integer> days = new HashSet<>(); JSONObject ds = S.optJSONObject("days");
        for (Iterator<String> it = ds.keys(); it.hasNext(); ) { String d = it.next(); if (ds.optInt(d) > 0) try { days.add(Integer.parseInt(d)); } catch (Throwable t) {} }
        int t = today(), d = days.contains(t) ? t : t - 1, run = 0; while (days.contains(d)) { run++; d--; }
        st.streak = run; st.days = days.size();
        List<Integer> sorted = new ArrayList<>(days); Collections.sort(sorted);
        int best = 0, r = 0; Integer prev = null; for (int x : sorted) { r = prev != null && prev == x - 1 ? r + 1 : 1; best = Math.max(best, r); prev = x; }
        st.best = best;
        return st;
    }

    static boolean full(Stats s, String g) { int[] x = s.groups.get(g); return x != null && x[1] > 0 && x[0] >= x[1]; }
    static String pct(int a, int b) { if (b == 0) return "0"; int v = a * 100 / b; return v == 0 && a > 0 ? "<1" : "" + v; }

    // ---------- reading plans ----------
    static final int[][] KATHISMATA = {{1, 8}, {9, 17}, {18, 24}, {25, 32}, {33, 37}, {38, 46}, {47, 55}, {56, 64}, {65, 70}, {71, 77}, {78, 85}, {86, 91}, {92, 101}, {102, 105}, {106, 109}, {110, 118}, {119, 119}, {120, 134}, {135, 143}, {144, 150}};
    static final String[][] PLANS = {
        {"psalter", "📜", "The Psalter in 20 Kathismata", "20", "The whole Psalter as the Church divides it for prayer: one kathisma a day. Monks read it every week; begin with one kathisma a day."},
        {"pascha", "☀️", "From Pascha to Pentecost: Acts and St John", "50", "The Acts of the Apostles and the Gospel of St John, as read in church between Pascha and Pentecost. One chapter a day."},
        {"lent", "🕊️", "Great Lent: Genesis, Isaiah and Proverbs", "40", "The Old Testament books read through the Lenten weekdays: Genesis and Proverbs at Vespers, Isaiah at the Sixth Hour."},
        {"gospels40", "✝️", "The Four Holy Gospels in 40 days", "40", "Matthew, Mark, Luke and John: about two chapters a day. Beautiful for a fasting season."},
        {"nt90", "📖", "The New Testament in 90 days", "90", "The whole New Testament, about three chapters a day."},
        {"year", "📚", "The Holy Bible in a Year", "365", "The Old Testament and the New Testament side by side each day. Include the Anagignoskomena in Settings if you wish."}};
    static String[] plan(String id) { for (String[] p : PLANS) if (p[0].equals(id)) return p; return null; }

    static List<String> ntCodes() { List<String> o = new ArrayList<>(); for (String g : new String[]{"gospels", "acts", "paul", "catholic", "revelation"}) for (String c : CODES.get(g)) if (BY.containsKey(c)) o.add(c); return o; }
    static List<String> otCodes() { List<String> o = new ArrayList<>(); List<String> gs = new ArrayList<>(java.util.Arrays.asList("law", "history", "wisdom", "prophets")); if (settings().optBoolean("anag", true)) gs.add("anag"); for (String g : gs) for (String c : CODES.get(g)) if (BY.containsKey(c)) o.add(c); return o; }

    static List<List<String>> portions(String pid) {
        int days = Integer.parseInt(plan(pid)[3]);
        List<List<String>> out = new ArrayList<>();
        if (pid.equals("psalter")) { for (int[] k : KATHISMATA) { List<String> d = new ArrayList<>(); for (int i = k[0]; i <= k[1]; i++) d.add("PSA." + i); out.add(d); } return out; }
        if (pid.equals("pascha")) {
            List<String> all = chapters("ACT"); all.addAll(chapters("JHN")); int per = (all.size() + days - 1) / days;
            for (int d = 0; d < days; d++) out.add(new ArrayList<>(all.subList(Math.min(all.size(), d * per), Math.min(all.size(), (d + 1) * per))));
            return out;
        }
        List<List<String>> tracks = new ArrayList<>();
        if (pid.equals("lent")) { tracks.add(chapters("GEN")); tracks.add(chapters("ISA")); tracks.add(chapters("PRO")); }
        else if (pid.equals("gospels40")) tracks.add(chapters("MAT", "MRK", "LUK", "JHN"));
        else if (pid.equals("nt90")) tracks.add(chapters(ntCodes()));
        else { tracks.add(chapters(otCodes())); tracks.add(chapters(ntCodes())); }
        for (int i = 0; i < days; i++) {
            List<String> day = new ArrayList<>();
            for (List<String> t : tracks) day.addAll(t.subList(i * t.size() / days, (i + 1) * t.size() / days));
            out.add(day);
        }
        return out;
    }

    static final class PlanStatus { String id; List<List<String>> parts; int day, behind, done, total; List<String> today; boolean complete; }

    static PlanStatus planStatus() {
        init();
        JSONObject p = S.optJSONObject("plan");
        if (p == null || plan(p.optString("id")) == null) return null;
        PlanStatus s = new PlanStatus(); s.id = p.optString("id"); s.parts = portions(s.id);
        s.day = Math.min(s.parts.size() - 1, Math.max(0, today() - p.optInt("start", today())));
        s.today = s.parts.get(s.day);
        int dueUnread = 0, todayUnread = 0, done = 0, total = 0;
        for (int i = 0; i < s.parts.size(); i++) for (String k : s.parts.get(i)) { total++; boolean r = read().has(k); if (r) done++; if (i <= s.day && !r) dueUnread++; if (i == s.day && !r) todayUnread++; }
        s.behind = Math.max(0, dueUnread - todayUnread); s.done = done; s.total = total; s.complete = total > 0 && done == total;
        return s;
    }

    static String nextUnread(List<String> lst) {
        init();
        if (lst == null) { List<String> codes = new ArrayList<>(); for (String[] b : BOOKS) if (counted(b)) codes.add(b[0]); lst = chapters(codes); }
        for (String k : lst) if (!read().has(k)) return k;
        return null;
    }

    static void startPlan(String pid) { try { S.put("plan", new JSONObject().put("id", pid).put("start", today()).put("at", System.currentTimeMillis())); } catch (Throwable t) {} save(true); changed(); }
    static void stopPlan() { try { S.put("plan", JSONObject.NULL); } catch (Throwable t) {} save(true); changed(); }
    static void setSetting(String k, boolean v) { try { settings().put(k, v); settings().put("at", System.currentTimeMillis()); } catch (Throwable t) {} save(true); changed(); }

    // ---------- milestones: [id, icon, title, how, verse, reference] ----------
    static final String[][] MILESTONES = {
        {"first", "🕯️", "In the beginning", "Read your first chapter", "Thy word is a lamp unto my feet, and a light unto my path.", "Psalm 119:105"},
        {"ch100", "📜", "One hundred chapters", "Read 100 chapters", "But his delight is in the law of the LORD; and in his law doth he meditate day and night.", "Psalm 1:2"},
        {"ch500", "🍯", "Sweeter than honey", "Read 500 chapters", "How sweet are thy words unto my taste! yea, sweeter than honey to my mouth!", "Psalm 119:103"},
        {"ch1000", "💎", "Hidden in the heart", "Read 1,000 chapters", "Thy word have I hid in mine heart, that I might not sin against thee.", "Psalm 119:11"},
        {"law", "🪨", "The Books of Moses", "Read the whole Law, Genesis to Deuteronomy", "The law of the LORD is perfect, converting the soul.", "Psalm 19:7"},
        {"history", "🏰", "The Historical Books", "Read Joshua to Esther", "For whatsoever things were written aforetime were written for our learning.", "Romans 15:4"},
        {"psalter", "🎶", "The Psalter", "Read all 150 Psalms", "Let every thing that hath breath praise the LORD.", "Psalm 150:6"},
        {"wisdom", "🦉", "The Books of Wisdom", "Read Job, Psalms, Proverbs, Ecclesiastes and the Song", "The fear of the LORD is the beginning of wisdom.", "Proverbs 9:10"},
        {"prophets", "🗣️", "The Holy Prophets", "Read all the Prophets, Isaiah to Malachi", "Surely the Lord GOD will do nothing, but he revealeth his secret unto his servants the prophets.", "Amos 3:7"},
        {"anag", "📗", "Worthy to be read", "Read the Anagignoskomena", "For she is the brightness of the everlasting light, the unspotted mirror of the power of God, and the image of his goodness.", "Wisdom 7:26"},
        {"ot", "🌳", "The Old Testament", "Read the whole Old Testament", "And beginning at Moses and all the prophets, he expounded unto them in all the scriptures the things concerning himself.", "Luke 24:27"},
        {"gospels", "✝️", "The Four Holy Gospels", "Read Matthew, Mark, Luke and John", "But these are written, that ye might believe that Jesus is the Christ, the Son of God.", "John 20:31"},
        {"acts", "🔥", "The Acts of the Apostles", "Read the book of Acts", "But ye shall receive power, after that the Holy Ghost is come upon you.", "Acts 1:8"},
        {"paul", "✉️", "The Epistles of St Paul", "Read Romans to Hebrews", "I have fought a good fight, I have finished my course, I have kept the faith.", "2 Timothy 4:7"},
        {"catholic", "🤝", "The Catholic Epistles", "Read James to Jude", "Beloved, let us love one another: for love is of God.", "1 John 4:7"},
        {"revelation", "👑", "The Revelation", "Read the Revelation of St John", "Even so, come, Lord Jesus.", "Revelation 22:20"},
        {"nt", "📖", "The New Testament", "Read the whole New Testament", "For the word of God is quick, and powerful, and sharper than any twoedged sword.", "Hebrews 4:12"},
        {"bible", "☦", "The whole Holy Bible", "Read every chapter of the Bible. Glory to God for all things!", "The grass withereth, the flower fadeth: but the word of our God shall stand for ever.", "Isaiah 40:8"},
        {"streak7", "🌅", "New every morning", "Read on 7 days in a row", "His compassions fail not. They are new every morning.", "Lamentations 3:22-23"},
        {"streak40", "🏔️", "Forty days", "Read on 40 days in a row, like the forty days of the Fast", "Man shall not live by bread alone, but by every word that proceedeth out of the mouth of God.", "Matthew 4:4"},
        {"plan", "🏁", "A plan completed", "Finish a reading plan", "I press toward the mark for the prize of the high calling of God in Christ Jesus.", "Philippians 3:14"}};

    static boolean reached(String id, Stats s) {
        switch (id) {
            case "first": return s.chapters >= 1;
            case "ch100": return s.chapters >= 100;
            case "ch500": return s.chapters >= 500;
            case "ch1000": return s.chapters >= 1000;
            case "psalter": return s.books.containsKey("PSA") && s.books.get("PSA") >= nch("PSA");
            case "ot": return s.ot[1] > 0 && s.ot[0] >= s.ot[1];
            case "nt": return s.nt[1] > 0 && s.nt[0] >= s.nt[1];
            case "bible": return s.total > 0 && s.read >= s.total;
            case "streak7": return s.best >= 7;
            case "streak40": return s.best >= 40;
            case "plan": { if (S.optJSONObject("earned").has("plan")) return true; PlanStatus p = planStatus(); return p != null && p.complete; }
            default: return full(s, id);
        }
    }

    static List<Object[]> check(boolean quiet) {
        Stats st = stats(); List<Object[]> got = new ArrayList<>();
        JSONObject earned = S.optJSONObject("earned");
        for (String[] m : MILESTONES) if (!earned.has(m[0]) && reached(m[0], st)) { try { earned.put(m[0], today()); } catch (Throwable t) {} got.add(m); }
        if (!got.isEmpty()) save(true);
        return quiet ? new ArrayList<Object[]>() : got;
    }

    // ---------- the Church's season ----------
    static int pascha(int y) {
        int a = y % 4, b = y % 7, c = y % 19, d = (19 * c + 15) % 30, e = (2 * a + 4 * b - d + 34) % 7, mo = (d + e + 114) / 31, day = (d + e + 114) % 31 + 1;
        Calendar u = Calendar.getInstance(TimeZone.getTimeZone("UTC")); u.clear(); u.set(y, mo - 1, day);
        return (int) (u.getTimeInMillis() / 86400000L) + 13;
    }

    /** [title, words, plan] or null */
    static String[] season() {
        int t = today(), P = pascha(dateOf(t).get(Calendar.YEAR));
        if (P - 48 <= t && t <= P - 9) return new String[]{"🕊️ Great Lent", "A blessed Lent! During the Fast the Church reads Genesis, Isaiah and Proverbs on weekdays.", "lent"};
        if (P - 8 <= t && t < P) return new String[]{"✝️ Holy Week", "Walk with Christ to His Passion: read the last chapters of the Gospels.", "gospels40"};
        if (P <= t && t <= P + 39) return new String[]{"☀️ Christ is risen! Truly He is risen!", "From Pascha to Pentecost the Church reads the Acts of the Apostles and the Gospel of St John.", "pascha"};
        if (P + 39 < t && t <= P + 49) return new String[]{"🔥 Towards Pentecost", "O Heavenly King, the Comforter, the Spirit of Truth, come and abide in us.", "pascha"};
        return null;
    }

    static final String[][] FATHERS = {
        {"This is the cause of all evils, the not knowing the Scriptures.", "St John Chrysostom, Homily 9 on Colossians"},
        {"Ignorance of the Scriptures is ignorance of Christ.", "St Jerome, Commentary on Isaiah"},
        {"Who is able to understand, Lord, even one of your words? We lose more of it than we grasp, like those who drink from a living spring.", "St Ephrem the Syrian, Commentary on the Diatessaron"},
        {"A psalm is the calm of souls, the bringer of peace.", "St Basil the Great, Homily on Psalm 1"},
        {"The soul should be nourished with the word of God; above all, with reading the New Testament and the Psalter.", "St Seraphim of Sarov, Spiritual Instructions (paraphrased)"},
        {"If an earthly king wrote you a letter, would you not read it with joy? The King of Heaven has written to you.", "after St Tikhon of Zadonsk"}};
    static final String PRAYER = "Illumine our hearts, O Master who lovest mankind, with the pure light of Thy divine knowledge, and open the eyes of our mind to the understanding of "
        + "Thy Gospel teachings. Implant in us also the fear of Thy blessed commandments, that trampling down all carnal desires, we may enter upon a spiritual "
        + "manner of living, both thinking and doing all things that are well-pleasing unto Thee. For Thou art the illumination of our souls and bodies, O Christ "
        + "our God, and unto Thee we ascribe glory, together with Thy Father, who is from everlasting, and Thine all-holy, good and life-creating Spirit, now and "
        + "ever, and unto ages of ages. Amen.";
}
