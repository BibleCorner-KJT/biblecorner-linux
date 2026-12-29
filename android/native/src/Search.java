/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import org.json.JSONArray;
import org.json.JSONObject;

import java.text.Normalizer;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/** 4.33 · The smarter Bible search, the same as the Linux app (smartsearch.py) and the website (search.php):
 *  every form of a word, spelling mistakes forgiven ("Showing results for"), modern English finds the King James words,
 *  words that mean the same, the verses with most of the words when none has them all, and the best first.
 *  Everything on the phone, from the Bible kept on it: no internet. */
final class Search {
    // ---------- the same letters whatever the accents and marks ----------
    static String norm(String s) {
        s = Normalizer.normalize((s == null ? "" : s).toLowerCase(Locale.ROOT), Normalizer.Form.NFD);
        StringBuilder b = new StringBuilder(s.length());
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            if (c == 'ـ' || c == '\u200c' || c == '\u200d') continue;
            if (Character.getType(c) == Character.NON_SPACING_MARK && (c < 'ऀ' || c > '෿')) continue;   // Hindi keeps its vowel signs
            switch (c) {
                case 'ٱ': case 'أ': case 'إ': case 'آ': c = 'ا'; break;
                case 'ى': c = 'ي'; break;
                case 'ة': c = 'ه'; break;
                case 'ς': c = 'σ'; break;
                case 'ё': c = 'е'; break;
                case 'ſ': c = 's'; break;
                case 'ı': c = 'i'; break;
                case '’': c = '\''; break;
                case 'æ': b.append("ae"); continue;
                case 'œ': b.append("oe"); continue;
            }
            b.append(c);
        }
        return b.toString();
    }

    static final Pattern WORD = Pattern.compile("[\\p{L}\\p{N}][\\p{L}\\p{N}\\p{M}\\u200c\\u200d']*(?<!')");
    static final Pattern TAGS = Pattern.compile("<[^>]+>");

    static List<String> words(String text) {
        List<String> out = new ArrayList<>();
        Matcher m = WORD.matcher(norm(TAGS.matcher(text == null ? "" : text).replaceAll(" ")));
        while (m.find()) out.add(ELIDE.matcher(m.group()).replaceFirst(""));
        return out;
    }
    static final Pattern ELIDE = Pattern.compile("^(?:qu|[ldjnsctm])'(?=[\\p{L}\\p{N}]{2})");   // French: l'eternel -> eternel, qu'il -> il

    static boolean cjk(String s) {
        for (int i = 0; i < s.length(); i++) { char c = s.charAt(i); if (c >= '㐀' && c <= '鿿' || c >= '぀' && c <= 'ヿ' || c >= '가' && c <= '힯') return true; }
        return false;
    }

    // ---------- word forms ----------
    static final Map<String, String> IRR = new HashMap<>();
    static {
        String[] x = {"saith", "sa", "said", "sa", "spake", "spak", "spoke", "spok", "gave", "gav", "given", "giv", "went", "went", "came", "cam",
                "children", "child", "men", "men", "women", "wom", "brethren", "breth", "feet", "feet", "hath", "ha", "doth", "do", "dost", "do"};
        for (int i = 0; i < x.length; i += 2) IRR.put(x[i], x[i + 1]);
    }
    static final String[] SUF = {"fulness", "fulnes", "ness", "ings", "ing", "eth", "est", "edst", "ied", "ies", "ed", "es", "ly", "s", "e", "y"};
    static final Pattern AR_BARE = Pattern.compile("^(?:[وفبلك]{0,2}ال(?=..)|[وفبلك]{1,2}(?=...))");
    static final Set<String> DOUBLE_SUF = new HashSet<>(Arrays.asList("ings", "ing", "eth", "est", "edst", "ed"));
    static final Pattern EN = Pattern.compile("[a-z']+"), DOUBLE = Pattern.compile("([bdgklmnprt])\\1$");

    /** an Arabic word without the joined words in front (و ف ب ل ك and the article ال); other words as they are */
    static String bare(String w) { return !w.isEmpty() && w.charAt(0) >= '\u0600' && w.charAt(0) <= '\u06ff' ? AR_BARE.matcher(w).replaceFirst("") : w; }

    static String stem(String w, boolean english) {
        if (w.length() <= 3) return w;
        if (english && EN.matcher(w).matches()) {
            String irr = IRR.get(w); if (irr != null) return irr;
            if (w.endsWith("'s")) w = w.substring(0, w.length() - 2);
            String cut = "";
            for (String suf : SUF) if (w.length() - suf.length() >= 3 && w.endsWith(suf)) { w = w.substring(0, w.length() - suf.length()); cut = suf; break; }
            if (DOUBLE_SUF.contains(cut) && w.length() >= 4 && DOUBLE.matcher(w).find()) w = w.substring(0, w.length() - 1);   // sinned -> sin (but worry stays worr, never wore)
            return w;
        }
        if (w.charAt(0) >= '؀' && w.charAt(0) <= 'ۿ') {
            w = AR_BARE.matcher(w).replaceFirst("");
            if (w.length() <= 3) return w;
        }
        return w.substring(0, w.length() - (w.length() >= 7 ? 2 : 1));
    }

    // ---------- the words it knows (assets/search-words.json, the same file as on Linux and the website) ----------
    static Map<String, String[]> ARCHAIC; static Map<String, Set<String>> SYN; static Set<String> STOP;

    static synchronized void loadWords() {
        if (ARCHAIC != null) return;
        ARCHAIC = new HashMap<>(); SYN = new HashMap<>(); STOP = new HashSet<>();
        try {
            java.io.InputStream in = K.app.getAssets().open("search-words.json");
            java.io.ByteArrayOutputStream bo = new java.io.ByteArrayOutputStream(); byte[] buf = new byte[16384]; int k;
            while ((k = in.read(buf)) > 0) bo.write(buf, 0, k);
            in.close();
            JSONObject d = new JSONObject(bo.toString("UTF-8"));
            JSONObject a = d.getJSONObject("archaic");
            for (java.util.Iterator<String> it = a.keys(); it.hasNext(); ) {
                String w = it.next(); JSONArray v = a.getJSONArray(w); String[] s = new String[v.length()];
                for (int i = 0; i < s.length; i++) s[i] = v.getString(i);
                ARCHAIC.put(w, s);
            }
            JSONArray g = d.getJSONArray("groups");
            for (int i = 0; i < g.length(); i++) {
                String[] ws = g.getString(i).split(" ");
                for (String w : ws) { Set<String> s = SYN.get(w); if (s == null) SYN.put(w, s = new HashSet<>()); for (String x : ws) if (!x.equals(w)) s.add(x); }
            }
            STOP.addAll(Arrays.asList(d.getString("stop").split(" ")));
        } catch (Throwable t) { /* without the file: the forms and the spelling still work */ }
    }

    static final String[] NONE = {};
    static String[] archaic(String w) { String[] a = ARCHAIC.get(w); return a == null ? NONE : a; }

    /** the number of letters to change, add or take away (two letters swapped count as one); stops above cap */
    static int lev(String a, String b, int cap) {
        if (Math.abs(a.length() - b.length()) > cap) return cap + 1;
        int[] prev2 = null, prev = new int[b.length() + 1];
        for (int j = 0; j <= b.length(); j++) prev[j] = j;
        for (int i = 1; i <= a.length(); i++) {
            int[] cur = new int[b.length() + 1]; cur[0] = i; int best = i;
            char ca = a.charAt(i - 1);
            for (int j = 1; j <= b.length(); j++) {
                char cb = b.charAt(j - 1);
                cur[j] = Math.min(Math.min(prev[j] + 1, cur[j - 1] + 1), prev[j - 1] + (ca != cb ? 1 : 0));
                if (i > 1 && j > 1 && ca == b.charAt(j - 2) && a.charAt(i - 2) == cb) cur[j] = Math.min(cur[j], prev2[j - 2] + 1);
                best = Math.min(best, cur[j]);
            }
            if (best > cap) return cap + 1;
            prev2 = prev; prev = cur;
        }
        return prev[b.length()];
    }

    /** what a search gives back */
    static final class Result {
        final List<Object[]> rows = new ArrayList<>();   // [book, chapter, verse, text]
        final List<Boolean> every = new ArrayList<>();   // the verse has every word
        int total, full;
        final List<String[]> fixed = new ArrayList<>();  // [typed, used]
        final Set<String> marks = new HashSet<>();
    }

    // ---------- one Bible, ready to search ----------
    final boolean english;
    final String[] book; final int[] ch, vs; final String[] text;
    final int[][] toks;        // the words of each verse (as numbers in vocab)
    final String[] vocab;      // every word of this Bible, sorted
    final int[][] post;        // the verses each word is in
    final Map<String, Integer> id = new HashMap<>();
    final Map<String, List<Integer>> stems = new HashMap<>();
    final Map<String, List<Integer>> keymap = new HashMap<>();   // Arabic: the words found by their bare form (العالم, والعالم -> عالم)
    final String[] keys;
    String[] plain;            // Chinese: the verses without spaces (made on the first search)

    Search(List<Object[]> verses, boolean english) {
        loadWords();
        this.english = english;
        int n = verses.size();
        book = new String[n]; ch = new int[n]; vs = new int[n]; text = new String[n];
        List<List<String>> w = new ArrayList<>(n);
        Map<String, Integer> cnt = new HashMap<>();
        for (int i = 0; i < n; i++) {
            Object[] r = verses.get(i);
            book[i] = (String) r[0]; ch[i] = (Integer) r[1]; vs[i] = (Integer) r[2]; text[i] = (String) r[3];
            List<String> ws = words(text[i]); w.add(ws);
            for (String x : new HashSet<>(ws)) { Integer c = cnt.get(x); cnt.put(x, c == null ? 1 : c + 1); }
        }
        vocab = cnt.keySet().toArray(new String[0]); Arrays.sort(vocab);
        for (int i = 0; i < vocab.length; i++) id.put(vocab[i], i);
        post = new int[vocab.length][]; int[] fill = new int[vocab.length];
        for (int i = 0; i < vocab.length; i++) post[i] = new int[cnt.get(vocab[i])];
        toks = new int[n][];
        for (int i = 0; i < n; i++) {
            List<String> ws = w.get(i); int[] t = new int[ws.size()]; Set<Integer> seen = new HashSet<>();
            for (int j = 0; j < t.length; j++) { t[j] = id.get(ws.get(j)); if (seen.add(t[j])) post[t[j]][fill[t[j]]++] = i; }
            toks[i] = t;
        }
        for (int i = 0; i < vocab.length; i++) {
            String s = stem(vocab[i], english); List<Integer> l = stems.get(s);
            if (l == null) stems.put(s, l = new ArrayList<>());
            l.add(i);
            String k = bare(vocab[i]); List<Integer> km = keymap.get(k);
            if (km == null) keymap.put(k, km = new ArrayList<>());
            km.add(i);
        }
        keys = keymap.keySet().toArray(new String[0]); Arrays.sort(keys);
    }

    /** the words of this Bible that begin with s (Arabic: without the joined words in front), at most near letters longer */
    List<Integer> begins(String s, int near) {
        List<Integer> out = new ArrayList<>();
        int i = Arrays.binarySearch(keys, s); if (i < 0) i = -i - 1;
        for (; i < keys.length && keys[i].startsWith(s); i++) if (keys[i].length() - s.length() <= near) out.addAll(keymap.get(keys[i]));
        return out;
    }

    /** the forms of a word in this Bible: love -> love, loved, loveth, lovest, loving; son -> son, sons (never song) */
    Set<Integer> forms(String w) {
        Set<Integer> out = new HashSet<>();
        String st = stem(w, english);
        if (english) {
            if (st.length() >= 3) for (int x : begins(st, 99)) if (vocab[x].length() - st.length() <= 4 && (st.length() >= 4 || stem(vocab[x], true).equals(st))) out.add(x);
        } else if (bare(w).length() <= 4) {
            out.addAll(begins(bare(w), 1));   // doux -> doux (never douze)
        } else {
            out.addAll(begins(st, 5));
        }
        Integer me = id.get(w); if (me != null) out.add(me);
        return out;
    }

    /** a word typed wrongly: the nearest word of this Bible (the most used one when several are as near); nearD: how near */
    int nearD = 9;
    String nearest(String w) {
        String st = stem(w, english); int n = st.length(); nearD = 9;
        if (n < 3) return null;
        int cap = n <= 4 ? 1 : 2, bestD = 99, bestF = -1; String best = null;
        for (Map.Entry<String, List<Integer>> e : stems.entrySet()) {
            String s2 = e.getKey();
            if (Math.abs(s2.length() - n) > cap || s2.length() < 3) continue;
            if (s2.charAt(0) != st.charAt(0) && (n <= 4 || s2.charAt(1) != st.charAt(1))) continue;
            int d = lev(st, s2, cap); if (d > cap) continue;
            for (int x : e.getValue()) {
                int f = post[x].length;
                if (d < bestD || d == bestD && (f > bestF || f == bestF && vocab[x].compareTo(best) < 0)) { bestD = d; bestF = f; best = vocab[x]; }
            }
        }
        if (best != null) nearD = bestD;
        return best;
    }

    /** English: a modern word typed wrongly (tomorow -> tomorrow, which the King James Bible writes to morrow) */
    int modernD = 9;
    String modern(String w) {
        int n = w.length(), cap = n <= 4 ? 1 : 2; String best = null; modernD = 9;
        if (n < 4) return null;
        Set<String> ks = new HashSet<>(ARCHAIC.keySet()); ks.addAll(SYN.keySet());
        for (String k : ks) {
            if (k.isEmpty() || k.charAt(0) != w.charAt(0) || Math.abs(k.length() - n) > cap) continue;
            int d = lev(w, k, cap);
            if (d <= cap && (d < modernD || d == modernD && k.compareTo(best) < 0)) { modernD = d; best = k; }
        }
        return best;
    }

    void addArchaic(Set<Integer> fs, String w) {
        if (english) for (String a : archaic(w)) { Integer x = id.get(a); if (x != null) fs.add(x); }
    }

    Result search(String q, int limit) {
        q = Hant.back(q);   // 4.80
        Result out = new Result();
        q = q == null ? "" : q.trim().replaceAll("\\s+", " ");
        if (q.isEmpty()) return out;
        if (cjk(q)) {   // Chinese: the letters as typed, anywhere in the verse
            String nq = norm(q).replace(" ", "");
            if (plain == null) { String[] p = new String[text.length]; for (int i = 0; i < p.length; i++) p[i] = norm(TAGS.matcher(text[i]).replaceAll("")).replace(" ", ""); plain = p; }
            for (int i = 0; i < plain.length; i++) if (plain[i].contains(nq)) { out.total++; if (out.rows.size() < limit) { out.rows.add(row(i)); out.every.add(true); } }
            out.full = out.total; out.marks.add(nq);
            return out;
        }
        List<String> typed = words(q);
        List<String> keep = new ArrayList<>();
        if (typed.size() > 1) for (String w : typed) if (!STOP.contains(w)) keep.add(w);
        if (keep.isEmpty()) keep = typed;
        keep = new ArrayList<>(new LinkedHashSet<>(keep));
        if (keep.size() > 8) keep = keep.subList(0, 8);
        List<String> tw = new ArrayList<>(); List<Set<Integer>> tf = new ArrayList<>(), ta = new ArrayList<>(); List<Set<String>> same = new ArrayList<>();
        for (String w : keep) {
            Set<Integer> fs = forms(w); addArchaic(fs, w);
            Set<Integer> alts = new HashSet<>();
            if (english && SYN.containsKey(w)) for (String s2 : SYN.get(w)) alts.addAll(forms(s2));
            String used = w;
            if (fs.isEmpty() && alts.isEmpty()) {
                String fix = nearest(w);
                if (english) { String mo = modern(w); if (mo != null && modernD <= nearD) fix = mo; }
                if (fix != null) {
                    out.fixed.add(new String[]{w, fix}); used = fix; fs = forms(fix); addArchaic(fs, fix);
                    if (english && SYN.containsKey(fix)) for (String s2 : SYN.get(fix)) alts.addAll(forms(s2));
                }
            }
            alts.removeAll(fs);
            if (fs.isEmpty() && alts.isEmpty()) continue;
            Set<String> sm = new HashSet<>(); if (english) sm.addAll(Arrays.asList(archaic(w))); sm.add(used);
            tw.add(w); tf.add(fs); ta.add(alts); same.add(sm);
        }
        int n = tw.size();
        if (n == 0) return out;
        // the verses with each word
        List<Set<Integer>> sets = new ArrayList<>();
        for (int k = 0; k < n; k++) {
            Set<Integer> s = new HashSet<>();
            for (int x : tf.get(k)) for (int i : post[x]) s.add(i);
            for (int x : ta.get(k)) for (int i : post[x]) s.add(i);
            sets.add(s);
        }
        Set<Integer> every = new HashSet<>(sets.get(0));
        for (int k = 1; k < n; k++) every.retainAll(sets.get(k));
        Set<Integer> cand = new HashSet<>(every);
        if (n > 1 && every.size() < 20) {   // few verses with every word: also those with most of them (at least half)
            Map<Integer, Integer> cnt = new HashMap<>();
            for (Set<Integer> s : sets) for (int i : s) { Integer c = cnt.get(i); cnt.put(i, c == null ? 1 : c + 1); }
            int need = n > 2 ? Math.max(2, (n + 1) / 2) : 1;
            for (Map.Entry<Integer, Integer> e : cnt.entrySet()) if (e.getValue() >= need) cand.add(e.getKey());
        }
        // the words as typed, one after the other (any of their forms)
        List<Set<Integer>> phrase = new ArrayList<>();
        for (String w : typed) {
            int k = tw.indexOf(w); Set<Integer> p = new HashSet<>();
            if (k >= 0) p.addAll(tf.get(k));
            Integer me = id.get(w); if (me != null) p.add(me);
            if (k < 0) addArchaic(p, w);
            phrase.add(p);
        }
        int L = phrase.size();
        Integer typed0 = typed.isEmpty() ? null : id.get(typed.get(0));
        List<long[]> scored = new ArrayList<>();   // [-score, verse, every]
        for (int i : cand) {
            int[] ws = toks[i]; int hit = 0, exact = 0, synOnly = 0; int[] pos = new int[n]; int npos = 0;
            for (int k = 0; k < n; k++) {
                boolean found = false, alt = false; int first = -1;
                Set<Integer> fs = tf.get(k), as = ta.get(k); Set<String> sm = same.get(k); String w = tw.get(k);
                for (int j = 0; j < ws.length; j++) {
                    if (fs.contains(ws[j])) { found = true; String x = vocab[ws[j]]; if (x.equals(w) || sm.contains(x)) exact++; if (first < 0) first = j; }
                    else if (as.contains(ws[j])) alt = true;
                }
                if (found) { hit++; pos[npos++] = first; }
                else if (alt) { hit++; synOnly++; }
            }
            if (hit == 0) continue;
            boolean all = hit == n;
            long sc = hit * 10 + exact * 3 - synOnly * 4 + (all ? 50 : 0);
            if (L > 1) {
                boolean ph = false;
                for (int j = 0; j + L <= ws.length && !ph; j++) { boolean ok = true; for (int k = 0; k < L && ok; k++) ok = phrase.get(k).contains(ws[j + k]); ph = ok; }
                if (ph) sc += 100;
            } else if (L == 1 && typed0 != null) { for (int x : ws) if (x == typed0) { sc += 6; break; } }
            if (npos > 1) {
                boolean inOrder = true; int lo = pos[0], hi = pos[0];
                for (int k = 1; k < npos; k++) { if (pos[k] < pos[k - 1]) inOrder = false; lo = Math.min(lo, pos[k]); hi = Math.max(hi, pos[k]); }
                if (inOrder) sc += 5;
                sc += Math.max(0, 8 - (hi - lo));
            }
            sc -= Math.min(5, ws.length / 40);
            scored.add(new long[]{-sc, i, all ? 1 : 0});
        }
        Collections.sort(scored, new java.util.Comparator<long[]>() { public int compare(long[] a, long[] b) { return a[0] != b[0] ? Long.compare(a[0], b[0]) : Long.compare(a[1], b[1]); } });
        out.total = scored.size();
        for (long[] s : scored) if (s[2] == 1) out.full++;
        for (int r = 0; r < scored.size() && r < limit; r++) { out.rows.add(row((int) scored.get(r)[1])); out.every.add(scored.get(r)[2] == 1); }
        for (int k = 0; k < n; k++) { for (int x : tf.get(k)) out.marks.add(vocab[x]); for (int x : ta.get(k)) out.marks.add(vocab[x]); }
        return out;
    }

    Object[] row(int i) { return new Object[]{book[i], ch[i], vs[i], text[i]}; }

    /** the words found in a verse, as [start, end] in the text without its tags (compared without accents or marks) */
    static final Pattern MARKWORD = Pattern.compile("[\\p{L}\\p{N}][\\p{L}\\p{N}\\p{M}\\u200c\\u200d'’]*(?<!['’])");
    static List<int[]> spans(String plainText, Set<String> marks) {
        List<int[]> out = new ArrayList<>();
        if (cjk(plainText)) {
            for (String w : marks) { if (w.isEmpty()) continue; int i = plainText.indexOf(w); while (i >= 0) { out.add(new int[]{i, i + w.length()}); i = plainText.indexOf(w, i + w.length()); } }
            return out;
        }
        Matcher m = MARKWORD.matcher(plainText);
        while (m.find()) {
            String w = norm(m.group()); int a = m.start();
            Matcher e = ELIDE.matcher(w);
            if (e.find()) { w = w.substring(e.end()); a += e.end(); }
            if (marks.contains(w)) out.add(new int[]{a, m.end()});
        }
        return out;
    }

    // ---------- each Bible made ready once (about a second, in the background) and kept ----------
    static final Map<String, Search> MEMO = new HashMap<>();
    static synchronized Search of(String tr) {
        Search s = MEMO.get(tr);
        if (s != null) return s;
        List<Object[]> v = Db.get().allVerses(tr);
        if (v.isEmpty()) return null;
        String l = Db.get().bibleLang(tr);
        s = new Search(v, "en".equals(l));
        MEMO.clear();   // one Bible at a time is enough for a phone
        MEMO.put(tr, s);
        return s;
    }
    static void forget(String tr) { synchronized (Search.class) { MEMO.remove(tr); } }
    static void ready(final String tr) { new Thread(new Runnable() { public void run() { try { of(tr); } catch (Throwable t) {} } }).start(); }
}
