/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.app.AlertDialog;
import android.app.Dialog;
import android.content.ClipData;
import android.content.ClipboardManager;
import android.content.Context;
import android.content.DialogInterface;
import android.content.Intent;
import android.content.res.ColorStateList;
import android.graphics.Path;
import android.graphics.Typeface;
import android.widget.ImageView;
import android.text.Editable;
import android.text.Html;
import android.text.SpannableStringBuilder;
import android.text.Spanned;
import android.text.TextPaint;
import android.text.TextWatcher;
import android.text.method.LinkMovementMethod;
import android.text.style.BackgroundColorSpan;
import android.text.style.ClickableSpan;
import android.text.style.ForegroundColorSpan;
import android.text.style.RelativeSizeSpan;
import android.text.style.StyleSpan;
import android.text.style.SuperscriptSpan;
import android.text.style.TypefaceSpan;
import android.util.TypedValue;
import android.view.GestureDetector;
import android.view.Gravity;
import android.view.MotionEvent;
import android.view.View;
import android.view.inputmethod.EditorInfo;
import android.widget.Button;
import android.widget.CheckBox;
import android.widget.EditText;
import android.widget.FrameLayout;
import android.widget.GridLayout;
import android.widget.HorizontalScrollView;
import android.widget.ImageButton;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;

import org.json.JSONArray;
import org.json.JSONObject;

import java.text.Normalizer;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.TreeSet;

/** The Holy Bible: reading, comparing, searching, listening, the Church Fathers on each chapter, and your study. */
final class BiblePage implements Main.Page {
    final Main m;
    String tr, tr2, book; int ch;
    final TreeSet<Integer> sel = new TreeSet<>();
    float size;
    LinearLayout root, selBar;
    TextView text, where, trBtn, selLabel;
    ScrollView scroll;
    final GestureDetector swipe;
    final List<int[]> vpos = new ArrayList<>();   // [verse, start, end]
    float touchX, touchY;
    static final String[][] CATS = {{"law", "Law (Pentateuch)", "GEN EXO LEV NUM DEU", "#dc2626", "#fdeeee", "#991b1b"},
        {"hist", "History", "JOS JDG RUT 1SA 2SA 1KI 2KI 1CH 2CH EZR NEH EST", "#9ca3af", "#ffffff", "#374151"},
        {"wis", "Wisdom and Poetry", "JOB PSA PRO ECC SNG", "#f97316", "#fff2e8", "#9a3412"},
        {"major", "Major Prophets", "ISA JER LAM EZK DAN", "#2563eb", "#edf3ff", "#1e40af"},
        {"minor", "Minor Prophets", "HOS JOL AMO OBA JON MIC NAM HAB ZEP HAG ZEC MAL", "#ec4899", "#fdeef6", "#9d174d"},
        {"dc", "Deuterocanonical books", "", "#0d9488", "#e8f7f5", "#115e59"},
        {"gosp", "Gospels", "MAT MRK LUK JHN", "#16a34a", "#eaf7ee", "#166534"},
        {"acts", "Church History", "ACT", "#9333ea", "#f5edfd", "#6b21a8"},
        {"paul", "Epistles of St Paul", "ROM 1CO 2CO GAL EPH PHP COL 1TH 2TH 1TI 2TI TIT PHM HEB", "#facc15", "#fffbe2", "#854d0e"},
        {"gen", "General Epistles", "JAS 1PE 2PE 1JN 2JN 3JN JUD", "#92400e", "#f6eee6", "#78350f"},
        {"rev", "Prophecy (Revelation)", "REV", "#c9a227", "#fff6d8", "#7a5a00"}};

    static String[] cat(String code) {
        String c = Db.canon(code);
        for (String[] k : CATS) for (String b : k[2].split(" ")) if (b.equals(c)) return k;
        return CATS[5];
    }

    BiblePage(Main m) {
        this.m = m;
        tr = K.get("tr", ""); tr2 = K.get("tr2", ""); book = K.get("book", "JHN"); ch = K.geti("ch", 1); size = K.getf("size", 1f);
        root = new LinearLayout(m); root.setOrientation(LinearLayout.VERTICAL); root.setBackgroundColor(K.bg());
        trBtn = m.barTitle(""); trBtn.setTextSize(14); trBtn.setPaddingRelative(K.dp(10), 0, K.dp(4), 0);
        trBtn.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { chooseBible(false); } });
        where = m.barTitle(""); where.setGravity(Gravity.CENTER);
        where.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { pickBook(); } });
        // 4.28: the top bar shows only where you are (book, chapter and Bible: tap to change) and search;
        // the chapter's tools are in the menu (the logo in the middle of the bottom bar), under "This chapter"
        LinearLayout title = new LinearLayout(m); title.setGravity(Gravity.CENTER_VERTICAL);
        title.addView(where, new LinearLayout.LayoutParams(0, -1, 1));
        root.addView(m.bar(title,
            m.barButton("ic_search", T.t("Search the Bible"), new View.OnClickListener() { public void onClick(View v) { search(); } })));
        FrameLayout body = new FrameLayout(m);
        scroll = new ScrollView(m);
        text = new TextView(m);
        text.setPaddingRelative(K.dp(18), K.dp(14), K.dp(18), K.dp(8));
        text.setTextColor(K.fg());
        text.setMovementMethod(LinkMovementMethod.getInstance());
        text.setHighlightColor(0x00000000);
        // 4.2: "Mark as read" under the chapter (Bible Study Journey)
        LinearLayout page = new LinearLayout(m); page.setOrientation(LinearLayout.VERTICAL);
        // 4.13: People and places in this chapter, folded, above the Bible text (the same as the website and the Linux app)
        ppBox = new LinearLayout(m); ppBox.setOrientation(LinearLayout.VERTICAL); ppBox.setPaddingRelative(K.dp(18), K.dp(10), K.dp(18), 0);
        page.addView(ppBox);
        page.addView(text);
        markBar = new LinearLayout(m); markBar.setOrientation(LinearLayout.VERTICAL); markBar.setPaddingRelative(K.dp(18), K.dp(4), K.dp(18), K.dp(90));
        page.addView(markBar);
        contBox = new LinearLayout(m); contBox.setOrientation(LinearLayout.VERTICAL);
        page.addView(contBox);
        scroll.addView(page);
        Journey.listeners.add(new Journey.Listener() { public void changed() { if (root.isAttachedToWindow()) markBar(); } });
        Dl.listeners.add(new Dl.Listener() { public void changed() {   // 4.6: when the dictionary, the maps or new books arrive, the chapter shows them
            if (Dl.busy) { dlWas = true; return; }
            if (dlWas) { dlWas = false; if (root.isAttachedToWindow()) draw(true, 0); else drawn = false; }
        } });
        body.addView(scroll, new FrameLayout.LayoutParams(-1, -1));
        // previous and next chapter: round buttons at the bottom corners, or a swipe
        body.addView(roundButton("ic_prev", T.t("Previous chapter"), -1), corner(Gravity.BOTTOM | Gravity.START));
        body.addView(roundButton("ic_next", T.t("Next chapter"), 1), corner(Gravity.BOTTOM | Gravity.END));
        root.addView(body, new LinearLayout.LayoutParams(-1, 0, 1));
        swipe = new GestureDetector(m, new GestureDetector.SimpleOnGestureListener() {
            public boolean onFling(MotionEvent a, MotionEvent b, float vx, float vy) {
                if (a == null || b == null) return false;
                float dx = b.getX() - a.getX(), dy = b.getY() - a.getY();
                if (Math.abs(dx) > K.dp(90) && Math.abs(dx) > 2 * Math.abs(dy) && Math.abs(vx) > 600) { step((dx < 0) != T.rtl() ? 1 : -1); return true; }
                return false;
            }
        });
        View.OnTouchListener sw = new View.OnTouchListener() { public boolean onTouch(View v, MotionEvent e) { if (e.getActionMasked() == MotionEvent.ACTION_MOVE) awayUntil = System.currentTimeMillis() + 8000; if (v == text) { touchX = e.getX(); touchY = e.getY(); } swipe.onTouchEvent(e); return false; } };
        text.setOnLongClickListener(new View.OnLongClickListener() { public boolean onLongClick(View v) {
            int off = text.getOffsetForPosition(touchX, touchY);
            for (int[] p : vpos) if (off >= p[1] && off < p[2]) { if (!sel.contains(p[0])) { sel.clear(); sel.add(p[0]); draw(true, 0); } menu(); return true; }
            return false;
        } });
        scroll.setOnScrollChangeListener(new View.OnScrollChangeListener() { public void onScrollChange(View v, int x, int y, int ox, int oy) { K.ui.removeCallbacks(keepPlace); K.ui.postDelayed(keepPlace, 700); autoMark(); contScrolled(y); } });
        scroll.setOnTouchListener(sw); text.setOnTouchListener(sw);
        selBar = selectionBar();
        root.addView(selBar);
        Study.listeners.add(new Study.Listener() { public void changed() { if (root.isAttachedToWindow()) draw(true, 0); } });
    }

    /** the verse at the top of the screen, kept to continue reading there */
    final Runnable keepPlace = new Runnable() { public void run() {
        if (text.getLayout() == null) return;
        if (contCurB != null && !(contCurB.equals(book) && contCurC == ch)) { try { K.put("place", new JSONObject().put("tr", tr).put("book", contCurB).put("ch", contCurC).put("v", 1).toString()); } catch (Throwable t) {} return; }
        int off = text.getLayout().getOffsetForHorizontal(text.getLayout().getLineForVertical(Math.max(0, scroll.getScrollY() - text.getTop()) + K.dp(30)), 0);
        for (int[] p : vpos) if (off < p[2]) { try { K.put("place", new JSONObject().put("tr", tr).put("book", book).put("ch", ch).put("v", p[0]).toString()); } catch (Throwable t) {} return; }
    } };

    FrameLayout.LayoutParams corner(int g) {
        FrameLayout.LayoutParams p = new FrameLayout.LayoutParams(K.dp(44), K.dp(44), g); K.margins(p, K.dp(12), 0, K.dp(12), K.dp(12)); return p;
    }

    ImageButton roundButton(String ic, String desc, final int d) {
        ImageButton b = new ImageButton(m); b.setImageResource(m.icon(ic)); b.setImageTintList(ColorStateList.valueOf(0xffffffff));
        b.setBackground(K.round(0xcc3e093f, 22)); b.setElevation(K.dp(3)); b.setContentDescription(desc);
        b.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { step(d); } });
        return b;
    }

    boolean drawn, dlWas; static boolean importing;
    public View view() { return root; }
    public void show() {
        List<String> have = Db.get().bibles();
        String d = K.defaultBible(K.lang());
        if (tr.length() == 0) tr = have.contains(d) || Db.builtIn(d) ? d : (have.isEmpty() ? "eng-kjv" : have.get(0));
        if (!have.contains(tr) && !Db.builtIn(tr)) tr = have.contains(d) ? d : (have.isEmpty() ? (Db.builtIn(d) ? d : "eng-kjv") : have.get(0));
        // 4.0: the Bibles inside the app: this book now (a moment), the rest in the background
        if (Db.builtIn(tr) && !Db.get().complete(tr)) {
            if (!Db.get().hasBook(tr, Db.canon(book))) Db.get().importBuiltIn(tr, book);
            if (!importing) { importing = true; K.bg.execute(new Runnable() { public void run() {
                for (String x : Db.BUILT_IN) Db.get().importBuiltIn(x, null);
                K.ui.post(new Runnable() { public void run() { importing = false; if (root.isAttachedToWindow()) draw(true, 0); } });
            } }); }
        }
        String b = Db.get().findBook(tr, book); if (b != null) book = b;
        if (drawn) { draw(true, 0); return; }
        drawn = true;
        // 4.0: straight back to the verse where you stopped reading
        int v = 0;
        try { JSONObject p = new JSONObject(K.get("place", "{}")); if (p.optString("book").equals(book) && p.optInt("ch") == ch) v = p.optInt("v"); } catch (Throwable t) {}
        draw(false, v > 1 ? v : 0);
    }
    public boolean back() { if (!sel.isEmpty()) { sel.clear(); draw(true, 0); return true; } return false; }

    // ---------- moving ----------
    void go(String b, int c, int v) {
        book = b; ch = c; sel.clear(); if (v > 0) sel.add(v);
        K.put("book", b); K.puti("ch", c); K.put("tr", tr);
        draw(false, v);
        if (Study.user() != null) try { Study.send(new JSONObject().put("op", "position").put("translation", tr).put("book", b).put("chapter", c).put("verse", v > 0 ? v : 1), false); } catch (Throwable t) {}
    }

    void open(String name, int c, int v, String withTr) {
        if (withTr != null && Db.get().bibles().contains(withTr)) tr = withTr;
        String code = codeFor(name);
        String b = Db.get().findBook(tr, code);
        if (b == null) for (String t : Db.get().bibles()) { b = Db.get().findBook(t, code); if (b != null) { tr = t; break; } }
        if ("kjva".equals(withTr)) {   // 4.68: the links of the website and of the app count as the King James Bible does: Psalm 23 is Psalm 22 in the Russian Bible
            int[] n = Commentary.map(Commentary.scheme(tr), b != null ? b : code, c, Math.max(1, v)); c = n[0]; if (v > 0) v = n[1];
        }
        go(b != null ? b : code, c, v);
    }

    /** 'Exodus', '1 Chronicles', 'JHN' or a name in another language -> the book's code */
    static String codeFor(String name) {
        String n = name.trim();
        if (n.matches("[1-4A-Za-z]{3}")) return Db.canon(n);
        JSONObject books = K.info().optJSONObject("books");
        if (books != null) {
            java.util.Iterator<String> ls = books.keys();
            while (ls.hasNext()) {
                JSONObject b = books.optJSONObject(ls.next()); if (b == null) continue;
                java.util.Iterator<String> it = b.keys();
                while (it.hasNext()) { String c = it.next(); if (b.optString(c).equalsIgnoreCase(n)) return c; }
            }
        }
        return Db.canon(n);
    }

    void step(int d) {
        if (contCurB != null && !(contCurB.equals(book) && contCurC == ch)) { book = contCurB; ch = contCurC; }   // continuous reading: from the chapter being read
        List<Integer> chs = Db.get().chapters(tr, book);
        if (chs.contains(ch + d)) { go(book, ch + d, 0); return; }
        List<String[]> bks = Db.get().books(tr);
        for (int i = 0; i < bks.size(); i++) if (bks.get(i)[0].equals(book)) {
            int j = i + d;
            if (j >= 0 && j < bks.size()) { List<Integer> c = Db.get().chapters(tr, bks.get(j)[0]); if (!c.isEmpty()) go(bks.get(j)[0], d > 0 ? c.get(0) : c.get(c.size() - 1), 0); else if (Online.can(tr, bks.get(j)[0])) go(bks.get(j)[0], 1, 0); }
            return;
        }
    }

    // ---------- the chapter ----------
    /** 4.48: larger letters to read (20; 24 in Arabic, in its own open letters, with room for the vowel marks) */
    void letters(TextView t) {
        boolean ar = tr.startsWith("arb") || tr.startsWith("sw-ar") || tr.startsWith("sw-Ar") || tr.startsWith("urd") || tr.startsWith("pes") || "ar".equals(Db.get().bibleLang(tr));
        t.setTextSize(TypedValue.COMPLEX_UNIT_SP, K.readSp(ar) * size); t.setTypeface(K.read(ar, false));
        t.setLineSpacing(ar ? 0 : K.dp(4), ar ? 0.98f : 1.14f);
    }
    void draw(boolean keep, final int scrollTo) {
        final int y = scroll.getScrollY();
        String name = K.bookName(book, tr);
        where.setText(name + " " + ch + " · " + K.shortBible(tr) + " ▾");
        trBtn.setText(K.shortBible(tr) + " ▾");
        boolean rtl = K.rtl(tr);
        text.setTextDirection(rtl ? View.TEXT_DIRECTION_RTL : View.TEXT_DIRECTION_LTR);
        letters(text);
        List<Object[]> rows = Db.get().chapter(tr, book, ch);
        if (rows.isEmpty()) { String fb = Db.get().findBook(tr, book); if (fb != null && !fb.equals(book)) { book = fb; rows = Db.get().chapter(tr, book, ch); } }   // 4.47: this Bible's own code (JOH / JHN)
        Map<Integer, Object> other = new java.util.HashMap<>();
        if (tr2.length() > 0 && !tr2.equals(tr)) {
            String b2 = Db.get().findBook(tr2, book);
            if (b2 != null) for (Object[] r : Db.get().chapter(tr2, b2, ch)) other.put((Integer) r[0], r[1]);
            if (other.isEmpty() && Online.can(tr2, b2 != null ? b2 : book)) { final String t2 = tr2; Online.ensure(tr2, b2 != null ? b2 : book, new Runnable() { public void run() { if (t2.equals(tr2)) draw(true, 0); } }); }   // 4.47
        }
        Map<Integer, JSONObject> marks = Study.inChapter(tr, book, ch);
        JSONObject red = redLetters();
        vpos.clear();
        final String mLang = Db.get().bibleLang(tr), mBook = Db.canon(book);
        SpannableStringBuilder s = new SpannableStringBuilder();
        int a = s.length();
        s.append(name).append(" ").append(String.valueOf(ch)).append("\n");
        s.setSpan(new RelativeSizeSpan(1.45f), a, s.length(), 0); s.setSpan(new StyleSpan(Typeface.BOLD), a, s.length(), 0); s.setSpan(new ForegroundColorSpan(K.brand()), a, s.length(), 0);
        if (rows.isEmpty()) {   /* 4.47: read from the website, natively, and kept on the phone */
            if (Online.can(tr, book)) { s.append("\n").append(T.t("Opening this book from the website…")).append("\n"); final String t0 = tr, b0 = book; final int c0 = ch;
                Online.ensure(tr, book, new Runnable() { public void run() { if (t0.equals(tr) && b0.equals(book) && c0 == ch) draw(false, scrollTo); } }); }
            else s.append("\n").append(T.t("This chapter is not on this phone yet. With the internet it opens from the website; or open the menu, then Downloads, to keep this Bible.")).append("\n");
        }
        int pos = -1;
        final TreeSet<Integer> cms = Commentary.marked(tr, Db.canon(book), ch);
        for (Object[] r : rows) {
            final int v = (Integer) r[0];
            int start = s.length();
            if (v == scrollTo) pos = start;
            s.append(" ").append(String.valueOf(v)).append(" ");
            s.setSpan(new SuperscriptSpan(), start, s.length(), 0); s.setSpan(new RelativeSizeSpan(0.6f), start, s.length(), 0);
            s.setSpan(new ForegroundColorSpan(K.dark() ? 0xff5fc4b5 : 0xff2b8a7e), start, s.length(), 0); s.setSpan(new StyleSpan(Typeface.BOLD), start, s.length(), 0);
            int cr = -1; if (cms.contains(v)) {   /* 4.64: the Church Fathers speak of this verse: a tap on the cross (or the number) opens it */
                int c0 = s.length(); s.append("\u2626 "); cr = s.length();
                s.setSpan(new K.CrossSpan(), c0, c0 + 1, 0); s.setSpan(new SuperscriptSpan(), c0, cr, 0); s.setSpan(new RelativeSizeSpan(0.66f), c0, cr, 0); s.setSpan(new ForegroundColorSpan(K.dark() ? 0xffa58a4a : 0xffc4ab6c), c0, cr, 0);
                s.setSpan(new ClickableSpan() {
                    public void onClick(View w) { fathers(book, ch, v); }
                    public void updateDrawState(TextPaint p) { p.setUnderlineText(false); }
                }, start, cr, Spanned.SPAN_EXCLUSIVE_EXCLUSIVE);
            }
            int t0 = s.length();
            String plain = K.strip((String) r[1]);
            String shown = K.bare(plain);   // 4.48: without the vowel marks, when chosen in Settings
            s.append(shown);
            Measures.mark(m, s, t0, shown, mLang, mBook, ch, v);   // 4.43: measures, weights and coins open a card
            JSONArray rl = red != null ? red.optJSONArray("" + v) : null;
            if (rl != null && plain.equals(rl.optString(0).trim())) {
                JSONArray rs = rl.optJSONArray(1);
                if (rs != null) for (int i = 0; i < rs.length(); i++) { JSONArray ra = rs.optJSONArray(i); int rx = K.bareAt(plain, Math.min(plain.length(), ra.optInt(0))), ry = K.bareAt(plain, Math.min(plain.length(), ra.optInt(1))); if (ry > rx) s.setSpan(new ForegroundColorSpan(K.dark() ? 0xffff8a80 : 0xffb3261e), t0 + rx, t0 + ry, 0); }
            }
            JSONObject rec = marks.get(v);
            if (rec != null) {
                // 4.1: the colour of a bookmark is the colour of its Study Pads (several pads: the verse in several colours)
                List<Integer> cols = Study.colorsOf(rec);
                if (cols.size() > 6) cols = cols.subList(0, 6);
                int e0 = s.length(), span = Math.max(1, e0 - t0);
                if (!cols.isEmpty()) {
                    for (int i = 0; i < cols.size(); i++) {
                        int a0 = t0 + span * i / cols.size(), b0 = i == cols.size() - 1 ? e0 : t0 + span * (i + 1) / cols.size();
                        s.setSpan(new BackgroundColorSpan((cols.get(i) & 0x00ffffff) | (K.dark() ? 0x8c000000 : 0x55000000)), a0, b0, 0);
                    }
                } else if (rec.has("color")) {
                    s.setSpan(new BackgroundColorSpan(K.color(rec.optString("color", "yellow"))), t0, s.length(), 0);
                    if (K.dark()) s.setSpan(new ForegroundColorSpan(0xff1d1a1f), t0, s.length(), 0);
                } else s.setSpan(new android.text.style.UnderlineSpan(), t0, s.length(), 0);
                if (rec.optString("note").length() > 0 && rec.optInt("verse") == v) {
                    int n0 = s.length(); s.append(" ✎\n").append(rec.optString("note").trim()).append("\n");
                    s.setSpan(new ForegroundColorSpan(0xffc08a00), n0, s.length(), 0); if (!K.arabic(rec.optString("note"))) s.setSpan(new StyleSpan(Typeface.ITALIC), n0, s.length(), 0); s.setSpan(new RelativeSizeSpan(0.82f), n0, s.length(), 0);
                }
            }
            if (sel.contains(v)) s.setSpan(new BackgroundColorSpan(K.sel()), start, s.length(), 0);
            if (other.containsKey(v)) {
                int o0 = s.length(); s.append("\n").append(K.bare(K.strip((String) other.get(v))));
                boolean ar2 = K.arabic(s.subSequence(o0, s.length())); if (!ar2) s.setSpan(new StyleSpan(Typeface.ITALIC), o0, s.length(), 0);
                if (ar2 != K.arabic(shown)) s.setSpan(new RelativeSizeSpan(ar2 ? 1.2f : 0.84f), o0, s.length(), 0); s.setSpan(new ForegroundColorSpan(K.dim()), o0, s.length(), 0);
            }
            s.setSpan(new ClickableSpan() {
                public void onClick(View w) { choose(v); }
                public void updateDrawState(TextPaint p) { p.setUnderlineText(false); }
            }, cr < 0 ? start : cr, s.length(), Spanned.SPAN_EXCLUSIVE_EXCLUSIVE);
            vpos.add(new int[]{v, start, s.length()});
            s.append(other.isEmpty() ? " " : "\n\n");
        }
        text.setText(s, TextView.BufferType.SPANNABLE);
        readSpan = null; if (m.player != null && m.player.active && m.player.verse > 0 && m.player.book.equals(book) && m.player.ch == ch && m.player.tr.equals(tr)) { final int rv = m.player.verse; text.post(new Runnable() { public void run() { reading(rv, false); } }); }
        updateBar();
        markBar(); ppBar(); shownAt = System.currentTimeMillis(); autoDone = false;
        contReset(rows.isEmpty());
        final int p = pos;
        if (!keep) scrollTo(p, 10);
        if (keep) scroll.post(new Runnable() { public void run() { scroll.scrollTo(0, y); } });
    }

    // ---------- 4.24: continuous reading (More › Continuous reading) ----------
    // The next chapters are added under this one as you read (into the next book after the last chapter). Nothing
    // above is ever replaced, so the page never jumps. Each added chapter has its own "Mark as read", and a link
    // to open it in full (to listen, mark verses, compare).
    static boolean contOn() { return "1".equals(K.get("cont", "0")); }
    String contKey = "";
    void contReset(boolean empty) {
        boolean on = contOn() && !empty && !(tr2.length() > 0 && !tr2.equals(tr));
        // the same chapter drawn again (a verse chosen, a note synced…): the chapters added below stay as they are
        String key = on ? tr + "|" + book + "|" + ch + "|" + size + "|" + K.dark() + K.marks() : "";
        if (key.equals(contKey) && !contItems.isEmpty()) return;
        contKey = key;
        contBox.removeAllViews(); contItems.clear(); contCurB = null;
        markBar.setPaddingRelative(K.dp(18), K.dp(4), K.dp(18), K.dp(on ? 10 : 90));
        if (on) contAdd();
    }
    String[] contAfter(String b, int c) {
        List<Integer> chs = Db.get().chapters(tr, b);
        if (chs.contains(c + 1)) return new String[]{b, String.valueOf(c + 1)};
        List<String[]> bks = Db.get().books(tr);
        for (int i = 0; i < bks.size() - 1; i++) if (bks.get(i)[0].equals(b)) { List<Integer> cc = Db.get().chapters(tr, bks.get(i + 1)[0]); return cc.isEmpty() ? null : new String[]{bks.get(i + 1)[0], String.valueOf(cc.get(0))}; }
        return null;
    }
    void contAdd() {
        if (contItems.size() >= 150) return;
        String lb = contItems.isEmpty() ? book : (String) contItems.get(contItems.size() - 1)[0];
        int lc = contItems.isEmpty() ? ch : (Integer) contItems.get(contItems.size() - 1)[1];
        String[] nx = contAfter(lb, lc); if (nx == null) return;
        final String nb = nx[0]; final int nc = Integer.parseInt(nx[1]);
        List<Object[]> rows = Db.get().chapter(tr, nb, nc); if (rows.isEmpty()) return;
        LinearLayout block = new LinearLayout(m); block.setOrientation(LinearLayout.VERTICAL);
        TextView tv = new TextView(m);
        tv.setPaddingRelative(K.dp(18), K.dp(22), K.dp(18), K.dp(6));
        tv.setTextColor(K.fg());
        tv.setTextDirection(K.rtl(tr) ? View.TEXT_DIRECTION_RTL : View.TEXT_DIRECTION_LTR);
        letters(tv);
        SpannableStringBuilder s = new SpannableStringBuilder();
        s.append(K.bookName(nb, tr)).append(" ").append(String.valueOf(nc)).append("\n");
        s.setSpan(new RelativeSizeSpan(1.45f), 0, s.length(), 0); s.setSpan(new StyleSpan(Typeface.BOLD), 0, s.length(), 0); s.setSpan(new ForegroundColorSpan(K.brand()), 0, s.length(), 0);
        Map<Integer, JSONObject> marks = Study.inChapter(tr, nb, nc);
        final TreeSet<Integer> cms = Commentary.marked(tr, Db.canon(nb), nc);
        for (Object[] r : rows) {
            final int v = (Integer) r[0];
            final int a = s.length(); s.append(" ").append(String.valueOf(v)).append(" ");
            s.setSpan(new SuperscriptSpan(), a, s.length(), 0); s.setSpan(new RelativeSizeSpan(0.6f), a, s.length(), 0);
            s.setSpan(new ForegroundColorSpan(K.dark() ? 0xff5fc4b5 : 0xff2b8a7e), a, s.length(), 0); s.setSpan(new StyleSpan(Typeface.BOLD), a, s.length(), 0);
            int cr = -1; if (cms.contains(v)) {   /* 4.64: the Church Fathers speak of this verse: a tap on the cross (or the number) opens it */
                int c0 = s.length(); s.append("\u2626 "); cr = s.length();
                s.setSpan(new K.CrossSpan(), c0, c0 + 1, 0); s.setSpan(new SuperscriptSpan(), c0, cr, 0); s.setSpan(new RelativeSizeSpan(0.66f), c0, cr, 0); s.setSpan(new ForegroundColorSpan(K.dark() ? 0xffa58a4a : 0xffc4ab6c), c0, cr, 0);
                s.setSpan(new ClickableSpan() {
                    public void onClick(View w) { fathers(nb, nc, v); }
                    public void updateDrawState(TextPaint p) { p.setUnderlineText(false); }
                }, a, cr, Spanned.SPAN_EXCLUSIVE_EXCLUSIVE);
            }
            int t0 = s.length();
            s.append(K.bare(K.strip((String) r[1])));
            // 4.29: its bookmarks in their colours, as in the chapter above
            JSONObject rec = marks.get(v);
            if (rec != null) {
                List<Integer> cols = Study.colorsOf(rec);
                if (!cols.isEmpty()) s.setSpan(new BackgroundColorSpan((cols.get(0) & 0x00ffffff) | (K.dark() ? 0x8c000000 : 0x55000000)), t0, s.length(), 0);
                else if (rec.has("color")) s.setSpan(new BackgroundColorSpan(K.color(rec.optString("color", "yellow"))), t0, s.length(), 0);
                else s.setSpan(new android.text.style.UnderlineSpan(), t0, s.length(), 0);
            }
            // 4.29: a tap on a verse chooses it here, as in the chapter above: this chapter becomes the one in full,
            // with the verse at the same place on the screen (nothing jumps)
            s.setSpan(new ClickableSpan() {
                public void onClick(View w) {
                    int y = K.dp(40);
                    try { android.text.Layout L = ((TextView) w).getLayout(); int[] p1 = new int[2], p2 = new int[2]; w.getLocationInWindow(p1); scroll.getLocationInWindow(p2);
                        y = p1[1] - p2[1] + w.getPaddingTop() + L.getLineTop(L.getLineForOffset(a)); } catch (Throwable t) {}
                    keepAt = Math.max(0, y); go(nb, nc, v);
                }
                public void updateDrawState(TextPaint p) { p.setUnderlineText(false); }
            }, cr < 0 ? a : cr, s.length(), Spanned.SPAN_EXCLUSIVE_EXCLUSIVE);
            s.append(" ");
        }
        tv.setText(s, TextView.BufferType.SPANNABLE);
        tv.setMovementMethod(LinkMovementMethod.getInstance()); tv.setHighlightColor(0x00000000);
        block.addView(tv);
        final LinearLayout bar = new LinearLayout(m); bar.setOrientation(LinearLayout.VERTICAL); bar.setPaddingRelative(K.dp(18), K.dp(4), K.dp(18), K.dp(4));
        block.addView(bar);
        String bc = Db.canon(nb); Journey.init();
        final String k = Journey.BY.containsKey(bc) ? bc + "." + nc : null;
        contBar(bar, k);
        LinearLayout row = new LinearLayout(m); row.setPaddingRelative(K.dp(18), 0, K.dp(18), K.dp(8));
        row.addView(K.pill(m, "↗ " + K.bookName(nb, tr) + " " + nc, false, new View.OnClickListener() { public void onClick(View v) { go(nb, nc, 0); } }));
        block.addView(row);
        contBox.addView(block);
        contItems.add(new Object[]{nb, nc, block});
    }
    void contBar(final LinearLayout bar, final String k) {
        bar.removeAllViews(); if (k == null) return;
        JSONArray r = Journey.read().optJSONArray(k);
        if (r == null) {
            android.widget.Button b = K.button(m, T.t("✓ Mark as read · ") + Journey.label(k), true);
            b.setBackground(K.round(0xff6d1530, 22)); b.setTextColor(0xffffffff);
            b.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { mark(k, "button"); contBar(bar, k); } });
            bar.addView(b, new LinearLayout.LayoutParams(-2, -2));
        } else {
            bar.addView(K.text(m, "✓ " + Journey.label(k) + " read" + (r.optInt(2, 1) > 1 ? " " + r.optInt(2) + "×" : "") + " · " + Journey.fmt(r.optInt(1)), 15, K.dark() ? 0xff9fd59a : 0xff2e7d32, true));
            if (r.optInt(1) == Journey.today()) bar.addView(K.pill(m, "Undo", false, new View.OnClickListener() { public void onClick(View v) { Journey.unmark(k); contBar(bar, k); } }));
        }
    }
    void contScrolled(int y) {
        if (contItems.isEmpty()) return;
        View c = scroll.getChildAt(0); int h = scroll.getHeight();
        // near the end: add the next chapter (below you, so nothing moves)
        if (c != null && !contAdding && c.getHeight() - (y + h) < h * 5 / 2) {
            contAdding = true;
            K.ui.post(new Runnable() { public void run() { contAdding = false; contAdd(); } });
        }
        // which chapter is being read: shown at the top, and kept for the next time
        String cb = book; int cc = ch;
        int base = ((View) contBox.getParent()).getTop() + contBox.getTop();
        for (Object[] it : contItems) { if (base + ((View) it[2]).getTop() <= y + h * 2 / 5) { cb = (String) it[0]; cc = (Integer) it[1]; } else break; }
        if (!(cb.equals(contCurB == null ? book : contCurB) && cc == (contCurB == null ? ch : contCurC))) {
            contCurB = cb; contCurC = cc;
            where.setText(K.bookName(cb, tr) + " " + cc + " · " + K.shortBible(tr) + " ▾");
        }
    }

    int keepAt = -1;   // 4.29: where on the screen the verse should stay (a verse tapped in a chapter added below)
    void scrollTo(final int off, final int tries) {
        scroll.postDelayed(new Runnable() { public void run() {
            if (off < 0) { scroll.scrollTo(0, 0); return; }
            if (text.getLayout() == null) { if (tries > 0) scrollTo(off, tries - 1); return; }
            int at = keepAt >= 0 ? keepAt : K.dp(40); keepAt = -1;
            scroll.scrollTo(0, Math.max(0, text.getTop() + text.getLayout().getLineTop(text.getLayout().getLineForOffset(off)) - at));
        } }, 60);
    }

    void scrollToVerse(int v) { for (int[] p : vpos) if (p[0] == v) { scrollTo(p[1], 10); return; } }

    JSONObject redLetters() {
        if (!tr.startsWith("eng-kjv")) return null;
        JSONObject en = K.info().optJSONObject("books") != null ? K.info().optJSONObject("books").optJSONObject("en") : null;
        if (en == null || !en.has(Db.canon(book))) return null;
        Object o = Db.get().readJson("red-letters/" + en.optString(Db.canon(book)) + ".json");
        return o instanceof JSONObject ? ((JSONObject) o).optJSONObject("" + ch) : null;
    }

    /** the people and places named in this chapter: {id, name, "📍" or "👤"} (4.7: shown as chips under the chapter) */
    /** 4.13: the people (the best-known ones too, who have a full dictionary entry) and then the places named in this
        chapter; from the phone's dictionary and maps, else the app's own offline copy, else the website (kept). */
    static JSONObject ppPeople, ppPlaces, ppNames; static String ppNamesLang; static JSONArray ppBest; static boolean ppAsked;
    static Object ppRead(String rel) {
        Object o = Db.get().readJson(rel); if (o != null) return o;
        try { String t = Pack.text("data/" + rel); if (t != null) return new JSONObject(t); } catch (Throwable e) {}
        return Db.get().readJson("cache/" + rel);
    }
    void ppLoad() {
        if (ppBest == null) try { java.io.InputStream in = m.getAssets().open("chapter-people.json"); java.io.ByteArrayOutputStream b = new java.io.ByteArrayOutputStream(); byte[] buf = new byte[16384]; int n; while ((n = in.read(buf)) > 0) b.write(buf, 0, n); in.close(); ppBest = new JSONObject(b.toString("UTF-8")).optJSONArray("p"); } catch (Throwable t) { ppBest = new JSONArray(); }
        if (ppPeople == null) { Object o = ppRead("dictionary/people.json"); if (o instanceof JSONObject) ppPeople = (JSONObject) o; }
        if (ppPlaces == null) { Object o = ppRead("maps/places.json"); if (o instanceof JSONObject) ppPlaces = (JSONObject) o; }
        String lg = K.lang();
        if (!lg.equals(ppNamesLang)) { ppNamesLang = lg; ppNames = null; if (!lg.equals("en")) { Object o = ppRead("maps/names-" + lg + ".json"); if (o instanceof JSONObject) ppNames = (JSONObject) o; } }
        if ((ppPeople == null || ppPlaces == null) && !ppAsked && Net.online()) {
            ppAsked = true;
            new Thread(new Runnable() { public void run() {
                String base = Net.site() + "/wp-content/plugins/kjt-local-bible/data/";
                for (String rel : new String[]{"dictionary/people.json", "maps/places.json"}) {
                    try { byte[] b = Net.get(base + rel, null, 30000, true); if (b != null && b.length > 1000) { java.io.File f = Db.get().file("cache/" + rel); f.getParentFile().mkdirs(); java.io.FileOutputStream o = new java.io.FileOutputStream(f); o.write(b); o.close(); } } catch (Throwable t) {}
                }
                m.runOnUiThread(new Runnable() { public void run() { if (root.isAttachedToWindow()) ppBar(); } });
            } }).start();
        }
    }
    List<String[]> chapterNames() {
        String bk = Db.canon(book), key = " " + bk + "." + ch + ".", ckey = " " + bk + "." + ch + " ";
        List<String[]> found = new ArrayList<>();
        java.util.HashSet<String> seen = new java.util.HashSet<>();
        try {
            ppLoad();
            for (int i = 0; i < ppBest.length(); i++) { JSONArray r = ppBest.getJSONArray(i); if ((" " + r.optString(2) + " ").contains(ckey) && seen.add(r.optString(0))) found.add(new String[]{r.optString(0), T.t(r.optString(1)), "👤"}); }
            if (ppPeople != null) { JSONArray P = ppPeople.optJSONArray("p"); for (int i = 0; i < P.length(); i++) { JSONArray r = P.getJSONArray(i); if ((" " + r.optString(5)).contains(key) && seen.add(r.optString(0))) found.add(new String[]{r.optString(0), r.optString(2).length() > 0 ? r.optString(2) : r.optString(1), "👤"}); } }
            if (ppPlaces != null) { JSONArray P = ppPlaces.optJSONArray("p"); for (int i = 0; i < P.length(); i++) { JSONArray r = P.getJSONArray(i); if ((" " + r.optString(6)).contains(key)) { String id = r.optString(7).length() > 0 ? r.optString(7) : "p-" + r.optString(0); if (seen.add(id)) found.add(new String[]{id, ppNames != null && ppNames.optString(r.optString(0)).length() > 0 ? ppNames.optString(r.optString(0)) : T.place(r.optString(1)), "📍"}); } } }
        } catch (Throwable t) {}
        return found;
    }
    static String ppTitle(int np, int nl) {
        String[] w;
        switch (K.lang()) {
            case "fr": w = new String[]{"personne", "personnes", "lieu", "lieux", " et ", " dans ce chapitre"}; break;
            case "es": w = new String[]{"persona", "personas", "lugar", "lugares", " y ", " en este capítulo"}; break;
            case "ar": w = new String[]{"الأشخاص", "الأماكن", "في هذا الأصحاح"}; break;
            case "el": w = new String[]{"Πρόσωπα", "Τόποι", "σε αυτό το κεφάλαιο"}; break;
            case "ru": w = new String[]{"Люди", "Места", "в этой главе"}; break;
            case "hi": w = new String[]{"लोग", "स्थान", "इस अध्याय में"}; break;
            case "tl": w = new String[]{"Mga tao", "Mga lugar", "sa kabanatang ito"}; break;
            case "zh": w = new String[]{"人物", "地点", "本章中"}; break;
            case "pt": w = new String[]{"pessoa", "pessoas", "lugar", "lugares", " e ", " neste capítulo"}; break;
            case "nl": w = new String[]{"persoon", "personen", "plaats", "plaatsen", " en ", " in dit hoofdstuk"}; break;
            case "pl": w = new String[]{"osoba", "osoby", "miejsce", "miejsca", " i ", " w tym rozdziale"}; break;
            case "id": w = new String[]{"orang", "orang", "tempat", "tempat", " dan ", " dalam pasal ini"}; break;
            case "sv": w = new String[]{"person", "personer", "plats", "platser", " och ", " i det här kapitlet"}; break;
            case "bn": w = new String[]{"মানুষ", "মানুষ", "স্থান", "স্থান", " ও ", " এই অধ্যায়ে"}; break;
            case "ur": w = new String[]{"شخص", "لوگ", "جگہ", "جگہیں", " اور ", " اِس باب میں"}; break;
            case "fa": w = new String[]{"شخص", "شخص", "مکان", "مکان", " و ", " در این باب"}; break;
            case "sw": w = new String[]{"mtu", "watu", "mahali", "mahali", " na ", " katika sura hii"}; break;
            case "ro": w = new String[]{"persoană", "persoane", "loc", "locuri", " și ", " în acest capitol"}; break;
            case "uk": w = new String[]{"особа", "осіб", "місце", "місць", " і ", " у цьому розділі"}; break;
            case "ml": w = new String[]{"വ്യക്തി", "വ്യക്തികൾ", "സ്ഥലം", "സ്ഥലങ്ങൾ", ", ", " ഈ അദ്ധ്യായത്തിൽ"}; break;
            case "sr": w = new String[]{"особа", "особа", "место", "места", " и ", " у овој глави"}; break;
            case "tr": w = new String[]{"kişi", "kişi", "yer", "yer", " ve ", " bu bölümde"}; break;
            case "de": w = new String[]{"Person", "Personen", "Ort", "Orte", " und ", " in diesem Kapitel"}; break;
            default: w = new String[]{"person", "people", "place", "places", " & ", " in this chapter"};
        }
        List<String> a = new ArrayList<>();
        if (w.length == 6) {
            if (np > 0) a.add("👤 " + np + " " + (np == 1 ? w[0] : w[1]));
            if (nl > 0) a.add("📍 " + nl + " " + (nl == 1 ? w[2] : w[3]));
            return android.text.TextUtils.join(w[4], a) + w[5];
        }
        if (np > 0) a.add("👤 " + w[0] + ": " + np);
        if (nl > 0) a.add("📍 " + w[1] + ": " + nl);
        return android.text.TextUtils.join(" · ", a) + " — " + w[2];
    }
    LinearLayout ppBox;
    /** the folded line above the text: "👤 10 people & 📍 5 places in this chapter ▸"; open or folded is remembered */
    void ppBar() {
        ppBox.removeAllViews();
        final List<String[]> names = chapterNames();
        boolean missing = ppPeople == null || ppPlaces == null;
        if (names.isEmpty() && !missing) { ppBox.setVisibility(View.GONE); return; }
        if (names.isEmpty() && missing && !Net.online()) { ppBox.setVisibility(View.GONE); return; }
        ppBox.setVisibility(View.VISIBLE);
        int np = 0; for (String[] x : names) if (x[2].equals("👤")) np++;
        final boolean open = "1".equals(K.get("pp_open", "0"));
        final LinearLayout card = new LinearLayout(m); card.setOrientation(LinearLayout.VERTICAL); card.setPaddingRelative(K.dp(14), K.dp(10), K.dp(14), K.dp(open ? 12 : 10));
        card.setBackground(K.round(K.dark() ? 0xff1f1b26 : 0xfffaf8fd, 12));
        String title = names.isEmpty() ? T.t("People and places in this chapter") : ppTitle(np, names.size() - np);
        TextView h = K.text(m, title + (open ? "  ▾" : "  ▸"), 15, K.fg(), true);
        card.addView(h);
        if (open) {
            Flow f = new Flow(m); f.setPaddingRelative(0, K.dp(8), 0, 0);
            for (final String[] x : names) f.addView(K.pill(m, x[2] + " " + x[1], false, new View.OnClickListener() { public void onClick(View v) { m.openDict(x[0]); } }));
            card.addView(f, new LinearLayout.LayoutParams(-1, -2));
            if (missing) card.addView(K.pill(m, Dl.busy ? T.t("📚 Downloading…") : T.t("📚 Show people and places"), false, new View.OnClickListener() { public void onClick(View v) {
                if (!Net.online()) { K.toast("The Bible Dictionary and the maps come with the internet, once"); return; }
                List<String> l = new ArrayList<>(); l.add(K.lang()); Dl.start(new ArrayList<String>(), l, true, false); K.toast(T.t("Keeping the Bible Dictionary and the maps on the phone…"));
            } }));
        }
        card.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { K.put("pp_open", open ? "0" : "1"); ppBar(); } });
        ppBox.addView(card, new LinearLayout.LayoutParams(-1, -2));
        View strip = picturesStrip();
        if (strip != null) { LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(-1, -2); lp.topMargin = K.dp(8); ppBox.addView(strip, lp); }
        T.direction(ppBox);
    }

    // ---------- 4.25: pictures beside the text: a small map of the chapter's places and the icons of its people ----------
    static Path landPath, lakesPath, riversPath; static boolean baseTried;
    View picturesStrip() {
        if (!"1".equals(K.get("pics", "1"))) return null;
        try {
            ppLoad();
            String bk = Db.canon(book), key = " " + bk + "." + ch + ".", ckey = " " + bk + "." + ch + " ";
            final List<String[]> people = new ArrayList<>();
            java.util.HashSet<String> icons = new java.util.HashSet<>();
            try { String[] l = m.getAssets().list("saints"); if (l != null) for (String f : l) if (f.endsWith(".jpg")) icons.add(f.substring(0, f.length() - 4)); } catch (Throwable t) {}
            if (ppBest != null) for (int i = 0; i < ppBest.length(); i++) { JSONArray r = ppBest.getJSONArray(i); if ((" " + r.optString(2) + " ").contains(ckey) && icons.contains(r.optString(0))) people.add(new String[]{r.optString(0), r.optString(1)}); }
            final List<float[]> pts = new ArrayList<>(); final List<String> pnames = new ArrayList<>();
            if (ppPlaces != null) { JSONArray P = ppPlaces.optJSONArray("p"); for (int i = 0; i < P.length(); i++) { JSONArray r = P.getJSONArray(i); if ((" " + r.optString(6)).contains(key)) { pts.add(new float[]{(float) r.optDouble(3), (float) r.optDouble(4)}); String nm = ppNames != null ? ppNames.optString(r.optString(0), "") : ""; pnames.add(nm.length() > 0 ? nm : r.optString(1)); } } }
            if (people.isEmpty() && pts.isEmpty()) return null;
            android.widget.HorizontalScrollView hs = new android.widget.HorizontalScrollView(m); hs.setHorizontalScrollBarEnabled(false);
            LinearLayout row = new LinearLayout(m); row.setGravity(android.view.Gravity.TOP); hs.addView(row);
            if (!pts.isEmpty()) {
                if (!baseTried) { baseTried = true; Object b = ppRead("maps/base.json"); if (b instanceof JSONObject) { JSONObject j = (JSONObject) b; landPath = MapPage.path(j.optString("land"), true); lakesPath = MapPage.path(j.optString("lakes"), true); riversPath = MapPage.path(j.optString("rivers"), false); } }
                View mv = new MiniMap(m, pts, pnames);
                LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(K.dp(150), K.dp(107)); lp.setMarginEnd(K.dp(10));
                mv.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { m.mapChapter(book, ch); } });
                row.addView(mv, lp);
            }
            JSONObject idx = null; try { Object o = ppRead("dictionary/" + K.lang() + "-index.json"); if (o instanceof JSONObject) idx = (JSONObject) o; } catch (Throwable t) {}
            java.util.HashMap<String, String> tn = new java.util.HashMap<>();
            if (idx != null) { JSONArray E = idx.optJSONArray("entries"); if (E != null) for (int i = 0; i < E.length(); i++) { JSONObject e = E.optJSONObject(i); if (e != null) tn.put(e.optString("id"), e.optString("t")); } }
            for (int i = 0; i < people.size() && i < 8; i++) {
                final String pid = people.get(i)[0]; String nm = tn.containsKey(pid) ? tn.get(pid) : people.get(i)[1]; int cut = nm.indexOf(" ("); if (cut > 0) nm = nm.substring(0, cut);
                LinearLayout col = new LinearLayout(m); col.setOrientation(LinearLayout.VERTICAL); col.setGravity(android.view.Gravity.CENTER_HORIZONTAL);
                ImageView iv = new ImageView(m); iv.setScaleType(ImageView.ScaleType.CENTER_CROP);
                try { iv.setImageBitmap(android.graphics.BitmapFactory.decodeStream(m.getAssets().open("saints/" + pid + ".jpg"))); } catch (Throwable t) {}
                android.graphics.drawable.GradientDrawable ring = new android.graphics.drawable.GradientDrawable(); ring.setShape(android.graphics.drawable.GradientDrawable.OVAL); ring.setStroke(K.dp(2), 0xffc9a227);
                iv.setForeground(ring); iv.setPaddingRelative(0, 0, 0, 0);
                iv.setOutlineProvider(new android.view.ViewOutlineProvider() { public void getOutline(View v, android.graphics.Outline o) { o.setOval(0, 0, v.getWidth(), v.getHeight()); } }); iv.setClipToOutline(true);
                col.addView(iv, new LinearLayout.LayoutParams(K.dp(54), K.dp(54)));
                TextView t = K.text(m, nm, 12, K.dark() ? 0xffe9dff0 : 0xff3e093f, true); t.setGravity(android.view.Gravity.CENTER); t.setMaxLines(2); t.setEllipsize(android.text.TextUtils.TruncateAt.END);
                col.addView(t, new LinearLayout.LayoutParams(K.dp(70), -2));
                col.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { m.openDict(pid); } });
                LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(-2, -2); lp.setMarginEnd(K.dp(6));
                row.addView(col, lp);
            }
            return hs;
        } catch (Throwable t) { return null; }
    }
    /** the small map: the land, the lakes and rivers, and the places of the chapter */
    static class MiniMap extends View {
        final List<float[]> pts; final List<String> names; final android.graphics.Paint pa = new android.graphics.Paint(android.graphics.Paint.ANTI_ALIAS_FLAG);
        float vx, vy, w, h;
        MiniMap(android.content.Context c, List<float[]> pts, List<String> names) {
            super(c); this.pts = pts; this.names = names;
            float x0 = 1e9f, x1 = -1e9f, y0 = 1e9f, y1 = -1e9f;
            for (float[] p : pts) { x0 = Math.min(x0, p[0]); x1 = Math.max(x1, p[0]); y0 = Math.min(y0, p[1]); y1 = Math.max(y1, p[1]); }
            float span = Math.max(Math.max(x1 - x0, (y1 - y0) * 1.4f), 60), pad = span * 0.18f;
            w = span + 2 * pad; h = w / 1.4f; vx = (x0 + x1) / 2 - w / 2; vy = (y0 + y1) / 2 - h / 2;
        }
        @Override protected void onDraw(android.graphics.Canvas cv) {
            float W = getWidth(), H = getHeight(), k = W / w;
            android.graphics.RectF r = new android.graphics.RectF(0, 0, W, H); float rad = K.dp(8);
            android.graphics.Path clip = new android.graphics.Path(); clip.addRoundRect(r, rad, rad, android.graphics.Path.Direction.CW);
            cv.save(); cv.clipPath(clip);
            cv.drawColor(0xffd7e6ef);
            cv.save(); cv.scale(k, k); cv.translate(-vx, -vy);
            pa.setStyle(android.graphics.Paint.Style.FILL);
            if (landPath != null) { pa.setColor(0xfff1ead8); cv.drawPath(landPath, pa); pa.setStyle(android.graphics.Paint.Style.STROKE); pa.setStrokeWidth(0.8f / k); pa.setColor(0xffb9ad8f); cv.drawPath(landPath, pa); }
            if (lakesPath != null) { pa.setStyle(android.graphics.Paint.Style.FILL); pa.setColor(0xffd7e6ef); cv.drawPath(lakesPath, pa); }
            if (riversPath != null) { pa.setStyle(android.graphics.Paint.Style.STROKE); pa.setStrokeWidth(1.2f / k); pa.setColor(0xff7fa7c4); cv.drawPath(riversPath, pa); }
            cv.restore();
            // 4.26: places at the same spot are one mark; names never lie on top of each other (a name with no free
            // place beside its mark is left out)
            pa.setTextSize(K.dp(10)); pa.setTypeface(Typeface.DEFAULT_BOLD);
            List<float[]> mk = new ArrayList<>(); List<String> mn = new ArrayList<>();
            for (int i = 0; i < pts.size(); i++) {
                float x = (pts.get(i)[0] - vx) * k, y = (pts.get(i)[1] - vy) * k; boolean dup = false;
                for (float[] q : mk) if (Math.abs(q[0] - x) < K.dp(4) && Math.abs(q[1] - y) < K.dp(4)) { dup = true; break; }
                if (dup) continue;
                mk.add(new float[]{x, y}); mn.add(names.get(i));
                pa.setStyle(android.graphics.Paint.Style.FILL); pa.setColor(0xffb3261e); cv.drawCircle(x, y, K.dp(3), pa);
                pa.setStyle(android.graphics.Paint.Style.STROKE); pa.setStrokeWidth(K.dp(1)); pa.setColor(0xffffffff); cv.drawCircle(x, y, K.dp(3), pa);
            }
            if (mk.size() <= 5) {
                List<android.graphics.RectF> taken = new ArrayList<>();
                for (float[] q : mk) taken.add(new android.graphics.RectF(q[0] - K.dp(4), q[1] - K.dp(4), q[0] + K.dp(4), q[1] + K.dp(4)));
                float th = K.dp(11), g = K.dp(5);
                for (int i = 0; i < mk.size(); i++) {
                    float x = mk.get(i)[0], y = mk.get(i)[1]; String t = mn.get(i); float tw = pa.measureText(t);
                    float[][] c = {{x + g, y - th / 2}, {x - g - tw, y - th / 2}, {x - tw / 2, y - g - th}, {x - tw / 2, y + g}};
                    for (float[] cc : c) {
                        android.graphics.RectF bx = new android.graphics.RectF(cc[0] - 1, cc[1] - 1, cc[0] + tw + 1, cc[1] + th + 1);
                        if (bx.left < 1 || bx.top < 1 || bx.right > W - 1 || bx.bottom > H - 1) continue;
                        boolean hit = false; for (android.graphics.RectF o : taken) if (android.graphics.RectF.intersects(o, bx)) { hit = true; break; }
                        if (hit) continue;
                        taken.add(bx);
                        float by = cc[1] + th - K.dp(2.5f);
                        pa.setStyle(android.graphics.Paint.Style.STROKE); pa.setStrokeWidth(K.dp(2.5f)); pa.setColor(0xffffffff); cv.drawText(t, cc[0], by, pa);
                        pa.setStyle(android.graphics.Paint.Style.FILL); pa.setColor(0xff2a2135); cv.drawText(t, cc[0], by, pa);
                        break;
                    }
                }
            }
            cv.restore();
            pa.setStyle(android.graphics.Paint.Style.STROKE); pa.setStrokeWidth(K.dp(1)); pa.setColor(0xffd8cdb5); r.inset(K.dp(0.5f), K.dp(0.5f)); cv.drawRoundRect(r, rad, rad, pa);
        }
    }

    /** a long press on a verse: everything you can do with it */
    void menu() {
        final String[] items = {T.t("Copy"), T.t("Share"), T.t("Share as a picture"), T.t("Bookmark"), T.t("Highlight…"), T.t("Write a note"), T.t("Put in a Study Pad"), T.t("The Church Fathers on it"), T.t("Cross-references"), T.t("Greek and Hebrew words"), T.t("Compare with another Bible"), T.t("Listen from this verse"), T.t("Places on the map")};
        new Ask(m).setTitle(ref()).setItems(T.all(items), new DialogInterface.OnClickListener() { public void onClick(DialogInterface d, int i) {
            switch (i) {
                case 0: copy(); break;
                case 1: Share.text(m, chosenText() + "\nbiblecorner.com"); break;   // 4.5
                case 2: Share.picture(m, plainText(), ref()); break;   // 4.5
                case 3: mark(null); break;
                case 4: new Ask(m).setTitle(T.t("Highlight")).setItems(T.all(K.COLORS), new DialogInterface.OnClickListener() { public void onClick(DialogInterface d2, int c) { mark(K.COLORS[c]); } }).show(); break;
                case 5: note(); break;
                case 6: pads(); break;
                case 7: fathers(); break;
                case 8: xref(); break;
                case 9: words(); break;
                case 10: chooseBible(true); break;
                case 11: m.listen(tr, book, ch, sel.isEmpty() ? 0 : sel.first()); break;
                default: m.mapChapter(book, ch);
            }
        } }).show();
    }

    /** a panel whose links stay in the app */
    void linkSheet(String title, String html) {
        final Dialog d = new Dialog(m, android.R.style.Theme_DeviceDefault_Light_NoActionBar);
        LinearLayout box = new LinearLayout(m); box.setOrientation(LinearLayout.VERTICAL); box.setBackgroundColor(K.bg());
        html = T.t(html); box.addView(m.bar(m.barTitle(title), m.barButton("ic_close", T.t("Close"), new View.OnClickListener() { public void onClick(View v) { d.dismiss(); } })));
        ScrollView sv = new ScrollView(m);
        TextView t = new TextView(m); t.setPaddingRelative(K.dp(18), K.dp(12), K.dp(18), K.dp(40)); t.setTextColor(K.fg()); K.reading(t, K.strip(html), 18 * size, false);
        SpannableStringBuilder sp = new SpannableStringBuilder(Html.fromHtml(html, Html.FROM_HTML_MODE_COMPACT));
        for (android.text.style.URLSpan u : sp.getSpans(0, sp.length(), android.text.style.URLSpan.class)) {
            final String href = u.getURL(); int a = sp.getSpanStart(u), z = sp.getSpanEnd(u); sp.removeSpan(u);
            sp.setSpan(new ClickableSpan() { public void onClick(View w) {
                if (href.startsWith("strong:")) { d.dismiss(); lexicon(href.substring(7)); return; }
                d.dismiss(); m.link(href);
            } }, a, z, 0);
        }
        t.setText(sp); t.setMovementMethod(LinkMovementMethod.getInstance()); t.setLinkTextColor(K.accent());
        sv.addView(t); box.addView(sv, new LinearLayout.LayoutParams(-1, 0, 1));
        T.direction(box); d.setContentView(box); d.show();
    }

    String[] refText(String ref) {
        java.util.regex.Matcher mm = java.util.regex.Pattern.compile("([1-4A-Z]{3}) (\\d+):(\\d+)(?:-(\\d+))?").matcher(ref);
        if (!mm.find()) return new String[]{ref, "", ""};
        String b = mm.group(1); int c = Integer.parseInt(mm.group(2)), v1 = Integer.parseInt(mm.group(3)), v2 = mm.group(4) != null ? Integer.parseInt(mm.group(4)) : v1;
        String t = Db.get().findBook(tr, b) != null ? tr : null;
        if (t == null) for (String x : Db.get().bibles()) if (Db.get().findBook(x, b) != null) { t = x; break; }
        String sc = Commentary.scheme(t != null ? t : tr); int[] n1 = Commentary.map(sc, b, c, v1), n2 = Commentary.map(sc, b, c, v2);   // 4.68: in this Bible's own numbers
        StringBuilder txt = new StringBuilder();
        if (t != null) for (Object[] r : Db.get().passage(t, b, n1[0], n1[1], n2[0], n2[1])) { if (txt.length() > 0) txt.append(' '); txt.append(K.strip((String) r[2])); }
        return new String[]{K.bookName(b, t != null ? t : tr) + " " + n1[0] + K.cv() + n1[1] + (n2[0] == n1[0] && n2[1] > n1[1] ? "–" + n2[1] : ""), txt.toString(), "#/p/kjva/" + b + "/" + c + "/" + v1};
    }

    void xref() {
        Object o = Db.get().readJson("xref/" + Db.canon(book) + ".json");
        StringBuilder h = new StringBuilder();
        if (!(o instanceof JSONObject)) h.append(T.t("<p>The cross-references are not on this phone yet. Open the menu, then Downloads, and bring everything up to date.</p>"));
        else {
            JSONObject d = (JSONObject) o; String sc = Commentary.scheme(tr), bc = Db.canon(book);
            List<Integer> vs = new ArrayList<>(sel);
            if (vs.isEmpty()) { for (int[] p : vpos) if (d.has(Commentary.back(sc, bc, ch, p[0]))) vs.add(p[0]); h.append(T.t("<p><small>The whole chapter. Choose a verse to see only its own.</small></p>")); }
            for (int v : vs) {
                JSONArray refs = d.optJSONArray(Commentary.back(sc, bc, ch, v));
                h.append("<p><b>v. ").append(v).append("</b></p>");
                if (refs != null) for (int i = 0; i < refs.length(); i++) {
                    String[] x = refText(refs.optString(i)); String tx = x[1].length() > 220 ? x[1].substring(0, 220) + "…" : x[1];
                    h.append("<p><a href=\"").append(x[2]).append("\">").append(K.esc(x[0])).append("</a> <small>").append(K.esc(tx)).append("</small></p>");
                }
            }
        }
        linkSheet(T.t("Cross-references") + " · " + K.bookName(book, tr) + " " + ch, h.toString());
    }

    void words() {
        Object o = Db.get().readJson("words/" + Db.canon(book) + ".json.gz");
        StringBuilder h = new StringBuilder();
        if (!(o instanceof JSONObject)) h.append(T.t("<p>The words of the original are not on this phone yet. Open the menu, then Downloads, and bring everything up to date.</p>"));
        else if (sel.isEmpty()) h.append(T.t("<p>Choose a verse (tap it) to see its words in the original language.</p>"));
        else {
            for (int v : sel) {
                h.append("<p><b>").append(K.esc(K.bookName(book, tr))).append(" ").append(ch).append(":").append(v).append("</b></p>");
                int[] kv = Commentary.kjv(Commentary.scheme(tr), Db.canon(book), ch, v); JSONObject c = ((JSONObject) o).optJSONObject("" + kv[0]);
                JSONArray ws = c != null ? c.optJSONArray("" + kv[1]) : null;
                if (ws == null) { h.append(T.t("<p><small>Not available for this verse.</small></p>")); continue; }
                for (int i = 0; i < ws.length(); i++) {
                    JSONArray w = ws.optJSONArray(i);
                    h.append("<p><b>").append(K.esc(w.optString(0))).append("</b> <i>").append(K.esc(w.optString(1))).append("</i> — ").append(K.esc(w.optString(2)))
                     .append(" <a href=\"strong:").append(K.esc(w.optString(3))).append("\"><small>").append(K.esc(w.optString(3))).append("</small></a></p>");
                }
            }
            h.append(T.t("<p><small>The Greek (Byzantine text) and Hebrew words, with their meanings and Strong's numbers: STEPBible.org (CC BY 4.0). Tap a number for its meaning.</small></p>"));
        }
        linkSheet(T.t("Greek and Hebrew words"), h.toString());
    }

    void lexicon(String num) {
        Object o = Db.get().readJson("words/lexicon.json.gz");
        JSONArray e = o instanceof JSONObject ? ((JSONObject) o).optJSONArray(num) : null;
        String h = e == null ? "<p>" + T.f("%s is not in the lexicon on this phone.", K.esc(num)) + "</p>"
            : "<h2>" + K.esc(e.optString(0)) + "</h2><p><i>" + K.esc(e.optString(1)) + "</i> — <b>" + K.esc(e.optString(2)) + "</b> <small>" + K.esc(num) + "</small></p><p>" + K.esc(e.optString(3)).replace("; ", "<br>") + "</p>" + T.t("<p><small>STEPBible.org brief lexicons (CC BY 4.0).</small></p>");
        linkSheet(num, h);
    }

    void choose(int v) {
        // 4.29: with verses chosen, a tap on another verse chooses everything between (even when the first verse has
        // scrolled out of sight); a tap on the first or last chosen verse lets it go; a tap inside the choice keeps only that verse.
        // To start afresh: ✕ on the bar of the chosen verses, or Back.
        if (sel.isEmpty()) sel.add(v);
        else if (sel.contains(v)) {
            if (v == sel.first() || v == sel.last()) sel.remove(v);
            else { sel.clear(); sel.add(v); }
        } else { int a = Math.min(v, sel.first()), b = Math.max(v, sel.last()); for (int i = a; i <= b; i++) sel.add(i); }
        draw(true, 0);
    }

    // ---------- what to do with the chosen verses ----------
    LinearLayout selectionBar() {
        LinearLayout b = new LinearLayout(m); b.setOrientation(LinearLayout.VERTICAL); b.setBackgroundColor(K.card()); b.setElevation(K.dp(6));
        b.setPaddingRelative(K.dp(10), K.dp(6), K.dp(10), K.dp(6));
        LinearLayout top = new LinearLayout(m); top.setGravity(Gravity.CENTER_VERTICAL);
        selLabel = K.text(m, "", 15, K.brand(), true);
        top.addView(selLabel, new LinearLayout.LayoutParams(0, -2, 1));
        for (int i = 0; i < K.COLORS.length; i++) {
            final String c = K.COLORS[i];
            View d = new View(m); d.setBackground(K.round(K.COLOR_VALUES[i], 13)); d.setContentDescription(T.t("Highlight ") + c);
            d.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { mark(c); } });
            LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(K.dp(26), K.dp(26)); K.margins(lp, K.dp(4), 0, K.dp(4), 0);
            top.addView(d, lp);
        }
        b.addView(top);
        LinearLayout acts = new LinearLayout(m); acts.setGravity(Gravity.CENTER);
        String[][] items = {{"ic_copy", "Copy"}, {"ic_study", "Bookmark"}, {"ic_note", "Note"}, {"ic_tag", "Study Pads"}, {"ic_cross", "Fathers"}, {"ic_route", "Cross-refs"}, {"ic_globe", "Words"}, {"ic_more", "More"}, {"ic_close", "Clear"}};
        for (final String[] it : items) {
            LinearLayout x = new LinearLayout(m); x.setOrientation(LinearLayout.VERTICAL); x.setGravity(Gravity.CENTER);
            android.widget.ImageView im = new android.widget.ImageView(m); im.setImageResource(m.icon(it[0])); im.setImageTintList(ColorStateList.valueOf(K.brand()));
            x.addView(im, new LinearLayout.LayoutParams(K.dp(22), K.dp(22)));
            TextView t = K.text(m, T.t(it[1]), 11, K.dim(), false); t.setGravity(Gravity.CENTER); x.addView(t);
            x.setBackgroundResource(android.R.drawable.list_selector_background);
            x.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { act(it[1]); } });
            acts.addView(x, new LinearLayout.LayoutParams(K.dp(64), K.dp(52)));
        }
        HorizontalScrollView hs = new HorizontalScrollView(m); hs.setHorizontalScrollBarEnabled(false); hs.addView(acts);
        b.addView(hs);
        b.setVisibility(View.GONE);
        return b;
    }

    void updateBar() {
        if (sel.isEmpty()) { selBar.setVisibility(View.GONE); return; }
        selLabel.setText(ref());
        selBar.setVisibility(View.VISIBLE);
    }

    String ref() {
        int a = sel.first(), b = sel.last();
        return K.bookName(book, tr) + " " + ch + K.cv() + a + (b > a ? "–" + b : "");
    }

    void act(String what) {
        switch (what) {
            case "Copy": copy(); break;
            case "Bookmark": mark(null); break;
            case "Note": note(); break;
            case "Study Pads": pads(); break;
            case "Fathers": fathers(); break;
            case "Cross-refs": xref(); break;
            case "Words": words(); break;
            case "More": menu(); break;
            default: sel.clear(); draw(true, 0);
        }
    }

    String plainText() {
        StringBuilder b = new StringBuilder();
        for (Object[] r : Db.get().chapter(tr, book, ch)) { int v = (Integer) r[0]; if (v >= sel.first() && v <= sel.last()) { if (b.length() > 0) b.append(' '); b.append(K.strip((String) r[1])); } }
        return b.toString();
    }

    String chosenText() {
        StringBuilder b = new StringBuilder();
        for (Object[] r : Db.get().chapter(tr, book, ch)) { int v = (Integer) r[0]; if (v >= sel.first() && v <= sel.last()) { if (b.length() > 0) b.append(' '); b.append(K.strip((String) r[1])); } }
        return "“" + b + "”\n— " + ref() + " (" + K.shortBible(tr) + ")";
    }

    void copy() {
        ((ClipboardManager) m.getSystemService(Context.CLIPBOARD_SERVICE)).setPrimaryClip(ClipData.newPlainText(T.t("Bible"), chosenText()));
        K.toast(T.t("Copied"));
    }

    JSONObject mark(String color) {
        int a = sel.first(), b = sel.last();
        JSONObject r = Study.save(tr, book, ch, a, b > a ? b : 0, color);
        K.toast((color != null ? T.t("Highlighted: ") : T.t("Bookmarked: ")) + ref());
        return r;
    }

    JSONObject record() { JSONObject r = Study.inChapter(tr, book, ch).get(sel.first()); return r != null ? r : mark(null); }

    void note() {
        final JSONObject r = record();
        final EditText e = new EditText(m); e.setText(r.optString("note")); e.setMinLines(4); e.setGravity(Gravity.TOP);
        FrameLayout f = new FrameLayout(m); f.setPaddingRelative(K.dp(20), K.dp(6), K.dp(20), 0); f.addView(e);
        new Ask(m).setTitle(T.t("Note") + " · " + ref()).setView(f)
            .setPositiveButton(T.t("Save"), new DialogInterface.OnClickListener() { public void onClick(DialogInterface d, int w) { Study.setNote(r, e.getText().toString().trim()); } })
            .setNegativeButton(T.t("Cancel"), null).show();
    }

    void pads() {
        final JSONObject r = record();
        LinearLayout box = new LinearLayout(m); box.setOrientation(LinearLayout.VERTICAL); box.setPaddingRelative(K.dp(20), K.dp(6), K.dp(20), 0);
        final List<CheckBox> checks = new ArrayList<>();
        List<String> mine = Study.tags(r);
        for (JSONObject p : Db.get().pads()) {
            String tag = p.optString("tag");
            CheckBox c = new CheckBox(m); c.setTag(tag); c.setText(Study.padLabel(tag)); c.setChecked(mine.contains(tag));
            c.setButtonTintList(ColorStateList.valueOf(Study.padColor(tag))); c.setTextColor(K.fg());
            box.addView(c); checks.add(c);
        }
        final EditText e = new EditText(m); e.setHint(T.t("New Study Pad (its name)")); e.setSingleLine(true); box.addView(e);
        ScrollView sv = new ScrollView(m); sv.addView(box);
        new Ask(m).setTitle(T.t("Study Pads · ") + ref()).setView(sv)
            .setPositiveButton(T.t("Save"), new DialogInterface.OnClickListener() { public void onClick(DialogInterface d, int w) {
                List<String> t = new ArrayList<>(); for (CheckBox c : checks) if (c.isChecked()) t.add((String) c.getTag());
                String n = e.getText().toString().trim();
                if (n.length() > 0) t.add(Study.newPad(n));
                Study.setTags(r, t);
            } })
            .setNegativeButton(T.t("Cancel"), null).show();
    }

    // ---------- choosing a Bible, a book, a chapter ----------
    void chooseBible(final boolean compare) {
        final List<String> have = Db.get().bibles();
        final List<String> names = new ArrayList<>();
        if (compare) names.add(T.t("No comparison"));
        for (String t : have) names.add(K.bibleName(t));
        names.add("🌐 " + T.t("More Bibles…"));   // 4.47: every Bible of the website, read here natively
        new Ask(m).setTitle(compare ? T.t("Compare with") : T.t("The Bible")).setItems(names.toArray(new String[0]), new DialogInterface.OnClickListener() {
            public void onClick(DialogInterface d, int i) {
                if (i == names.size() - 1) { moreBibles(compare); return; }
                if (compare) { tr2 = i == 0 ? "" : have.get(i - 1); K.put("tr2", tr2); draw(true, 0); return; }
                tr = have.get(i); K.put("tr", tr);
                String b = Db.get().findBook(tr, book);
                List<String[]> bk = Db.get().books(tr);
                go(b != null ? b : (bk.isEmpty() ? book : bk.get(0)[0]), ch, 0);
            } }).show();
    }

    /** 4.47: all the Bibles of the website, by language (the reader's language first); one is read from the website
        book by book, natively, and each book opened stays on the phone. Downloads keeps a whole Bible. */
    void moreBibles(final boolean compare) {
        final List<String> trs = new ArrayList<>(); final List<String> names = new ArrayList<>();
        try {
            JSONObject v = K.info().optJSONObject("versions"); final String ui = K.lang();
            List<String> keys = new ArrayList<>(); java.util.Iterator<String> it = v.keys(); while (it.hasNext()) keys.add(it.next());
            final JSONObject vv = v; final String mine = Db.get().bibleLang(tr);
            java.util.Collections.sort(keys, new java.util.Comparator<String>() { public int compare(String a, String b) {
                String la = vv.optJSONArray(a).optString(0), lb = vv.optJSONArray(b).optString(0);
                int ra = Db.get().bibleLang(a).equals(mine) ? 0 : 1, rb = Db.get().bibleLang(b).equals(mine) ? 0 : 1;
                if (ra != rb) return ra - rb; int c = la.compareTo(lb); return c != 0 ? c : vv.optJSONArray(a).optString(1).compareTo(vv.optJSONArray(b).optString(1)); } });
            for (String k : keys) { trs.add(k); names.add(v.optJSONArray(k).optString(1).split(" · ")[0] + " · " + T.t(v.optJSONArray(k).optString(0))); }
        } catch (Throwable t) {}
        if (trs.isEmpty()) { K.toast(T.t("The list of Bibles comes with the internet.")); return; }
        new Ask(m).setTitle(T.t("More Bibles…")).setItems(names.toArray(new String[0]), new DialogInterface.OnClickListener() {
            public void onClick(DialogInterface d, int i) {
                String t = trs.get(i);
                if (!Db.get().bibles().contains(t) && !Net.online()) { K.toast(T.t("This Bible opens from the website the first time: please connect to the internet.")); return; }
                if (compare) { tr2 = t; K.put("tr2", tr2); Online.ensure(t, Db.get().findBook(t, book) != null ? Db.get().findBook(t, book) : book, new Runnable() { public void run() { draw(true, 0); } }); draw(true, 0); return; }
                tr = t; K.put("tr", tr);
                String b = Db.get().findBook(tr, book);
                go(b != null ? b : book, ch, 0);
            } }).show();
    }

    static String fold(String s) { return Normalizer.normalize(s == null ? "" : s, Normalizer.Form.NFD).replaceAll("\\p{M}", "").toLowerCase(java.util.Locale.ROOT).replace('ı', 'i'); }

    void pickBook() {
        final Dialog d = new Dialog(m, android.R.style.Theme_DeviceDefault_Light_NoActionBar);
        if (K.dark()) d.getContext().setTheme(android.R.style.Theme_DeviceDefault_NoActionBar);
        LinearLayout box = new LinearLayout(m); box.setOrientation(LinearLayout.VERTICAL); box.setBackgroundColor(K.bg());
        final EditText q = new EditText(m); q.setHint(T.t("Type a book…")); q.setSingleLine(true); q.setImeOptions(EditorInfo.IME_ACTION_GO);
        LinearLayout head = new LinearLayout(m); head.setGravity(Gravity.CENTER_VERTICAL); head.setPaddingRelative(K.dp(8), K.dp(4), K.dp(8), 0);
        ImageButton close = new ImageButton(m); close.setImageResource(m.icon("ic_close")); close.setImageTintList(ColorStateList.valueOf(K.brand()));
        close.setBackgroundResource(android.R.drawable.list_selector_background);
        close.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { d.dismiss(); } });
        head.addView(q, new LinearLayout.LayoutParams(0, -2, 1)); head.addView(close, new LinearLayout.LayoutParams(K.dp(48), K.dp(48)));
        box.addView(head);
        // 4.28: which Bible, at the top of the chooser
        TextView bib = K.text(m, T.t("Bible") + ": " + K.shortBible(tr) + "  ▾", 16, K.brand(), true);
        bib.setPaddingRelative(K.dp(16), K.dp(10), K.dp(16), K.dp(10)); bib.setBackgroundResource(android.R.drawable.list_selector_background);
        bib.setContentDescription(T.t("Choose the Bible"));
        bib.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { d.dismiss(); chooseBible(false); } });
        box.addView(bib);
        final ScrollView sv = new ScrollView(m);
        final LinearLayout list = new LinearLayout(m); list.setOrientation(LinearLayout.VERTICAL); list.setPaddingRelative(K.dp(10), 0, K.dp(10), K.dp(20));
        sv.addView(list); box.addView(sv, new LinearLayout.LayoutParams(-1, 0, 1));
        final List<Object[]> buttons = new ArrayList<>();
        List<String[]> bks = Db.get().books(tr);
        GridLayout legend = new GridLayout(m); legend.setColumnCount(2); legend.setPaddingRelative(K.dp(4), K.dp(4), 0, K.dp(4));
        java.util.HashSet<String> present = new java.util.HashSet<>(); for (String[] b : bks) present.add(cat(b[0])[0]);
        for (String[] k : CATS) {
            if (!present.contains(k[0])) continue;
            SpannableStringBuilder l = new SpannableStringBuilder("■ " + T.t(k[1])); l.setSpan(new ForegroundColorSpan(android.graphics.Color.parseColor(k[3])), 0, 1, 0);
            TextView lt = K.text(m, "", 12, K.dim(), false); lt.setText(l); lt.setPaddingRelative(0, 0, K.dp(12), K.dp(2)); legend.addView(lt);
        }
        list.addView(legend);
        for (int part = 0; part < 2; part++) {
            GridLayout g = new GridLayout(m); g.setColumnCount(3);
            int n = 0;
            for (final String[] b : bks) {
                if (K.nt(Db.canon(b[0])) != (part == 1)) continue;
                n++;
                String nm = K.bookName(b[0], tr);
                Button x = K.button(m, nm, false); x.setTextSize(13); x.setSingleLine(true); x.setEllipsize(android.text.TextUtils.TruncateAt.END);
                String[] k = cat(b[0]);
                android.graphics.drawable.GradientDrawable bg = K.round(K.dark() ? (android.graphics.Color.parseColor(k[3]) & 0x00ffffff) | 0x33000000 : android.graphics.Color.parseColor(k[4]), 10);
                bg.setStroke(K.dp(b[0].equals(book) ? 2.5f : 1.2f), android.graphics.Color.parseColor(b[0].equals(book) ? "#3e093f" : k[3]));
                x.setBackground(bg); x.setTextColor(K.dark() ? 0xfff2eaf4 : android.graphics.Color.parseColor(k[5]));
                x.setPaddingRelative(K.dp(4), 0, K.dp(4), 0);
                x.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { chapters(d, list, b[0]); } });
                GridLayout.LayoutParams lp = new GridLayout.LayoutParams(GridLayout.spec(GridLayout.UNDEFINED), GridLayout.spec(GridLayout.UNDEFINED, 1f));
                lp.width = 0; K.margins(lp, K.dp(3), K.dp(3), K.dp(3), K.dp(3));
                g.addView(x, lp);
                buttons.add(new Object[]{fold(nm + " " + b[1] + " " + b[0]), x, b[0]});
            }
            if (n > 0) {
                TextView h = K.text(m, part == 0 ? T.t("Old Testament") : T.t("New Testament"), 15, K.brand(), true); h.setPaddingRelative(K.dp(4), K.dp(12), 0, K.dp(4));
                list.addView(h); list.addView(g);
            }
        }
        if (bks.isEmpty()) {   /* 4.47: its books from the website */
            if (Online.can(tr, "")) { list.addView(K.text(m, T.t("Opening this Bible from the website…"), 15, K.fg(), false)); Online.ensure(tr, "", new Runnable() { public void run() { if (d.isShowing()) { d.dismiss(); pickBook(); } } }); }
            else list.addView(K.text(m, T.t("This Bible is not on this phone yet. With the internet it opens from the website; or open the menu, then Downloads."), 15, K.fg(), false));
        }
        q.addTextChangedListener(new TextWatcher() {
            public void beforeTextChanged(CharSequence s, int a, int b, int c) {}
            public void onTextChanged(CharSequence s, int a, int b, int c) {}
            public void afterTextChanged(Editable e) { String t = fold(e.toString().trim()); for (Object[] o : buttons) ((View) o[1]).setVisibility(t.isEmpty() || ((String) o[0]).contains(t) ? View.VISIBLE : View.GONE); }
        });
        q.setOnEditorActionListener(new TextView.OnEditorActionListener() { public boolean onEditorAction(TextView v, int a, android.view.KeyEvent e) {
            for (Object[] o : buttons) if (((View) o[1]).getVisibility() == View.VISIBLE) { chapters(d, list, (String) o[2]); return true; }
            return true;
        } });
        T.direction(box); d.setContentView(box);
        d.show();
    }

    void chapters(final Dialog d, final LinearLayout list, final String b) {
        List<Integer> chs = Db.get().chapters(tr, b);
        if (chs.isEmpty() && Online.can(tr, b)) {   /* 4.47: the book from the website, then its chapters */
            list.removeAllViews(); list.addView(K.text(m, T.t("Opening this book from the website…"), 15, K.fg(), false));
            Online.ensure(tr, b, new Runnable() { public void run() { if (d.isShowing()) chapters(d, list, b); } });
            return;
        }
        if (chs.size() == 1) { verses(d, list, b, chs.get(0)); return; }
        list.removeAllViews();
        TextView h = K.text(m, K.bookName(b, tr), 20, K.brand(), true); h.setPaddingRelative(K.dp(4), K.dp(12), 0, K.dp(8)); list.addView(h);
        GridLayout g = new GridLayout(m); g.setColumnCount(6);
        for (final int c : chs) {
            Button x = K.button(m, "" + c, b.equals(book) && c == ch); x.setPaddingRelative(0, 0, 0, 0); x.setTextSize(15);
            x.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { verses(d, list, b, c); } });
            GridLayout.LayoutParams lp = new GridLayout.LayoutParams(GridLayout.spec(GridLayout.UNDEFINED), GridLayout.spec(GridLayout.UNDEFINED, 1f));
            lp.width = 0; K.margins(lp, K.dp(3), K.dp(3), K.dp(3), K.dp(3));
            g.addView(x, lp);
        }
        list.addView(g);
    }

    void verses(final Dialog d, LinearLayout list, final String b, final int c) {
        list.removeAllViews();
        TextView h = K.text(m, K.bookName(b, tr) + " " + c, 20, K.brand(), true); h.setPaddingRelative(K.dp(4), K.dp(12), 0, K.dp(8)); list.addView(h);
        Button whole = K.button(m, T.t("The whole chapter"), true);
        whole.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { d.dismiss(); go(b, c, 0); } });
        list.addView(whole);
        TextView t = K.text(m, T.t("Or go to a verse:"), 14, K.dim(), false); t.setPaddingRelative(K.dp(4), K.dp(12), 0, K.dp(4)); list.addView(t);
        GridLayout g = new GridLayout(m); g.setColumnCount(6);
        for (Object[] r : Db.get().chapter(tr, b, c)) {
            final int v = (Integer) r[0];
            Button x = K.button(m, "" + v, false); x.setPaddingRelative(0, 0, 0, 0); x.setTextSize(15);
            x.setOnClickListener(new View.OnClickListener() { public void onClick(View w) { d.dismiss(); go(b, c, v); } });
            GridLayout.LayoutParams lp = new GridLayout.LayoutParams(GridLayout.spec(GridLayout.UNDEFINED), GridLayout.spec(GridLayout.UNDEFINED, 1f));
            lp.width = 0; K.margins(lp, K.dp(3), K.dp(3), K.dp(3), K.dp(3));
            g.addView(x, lp);
        }
        list.addView(g);
    }

    /** 4.28: the tools of this chapter, shown at the top of the menu when it is opened from the Bible */
    Object[][] chapterTools() {
        return new Object[][]{
            {"ic_cross", T.t("Church Fathers"), new Runnable() { public void run() { m.show("bible", false); fathers(); } }},
            {"ic_map", T.t("Map"), new Runnable() { public void run() { m.mapChapter(book, ch); } }},
            {"ic_compare", T.t("Compare"), new Runnable() { public void run() { m.show("bible", false); chooseBible(true); } }},
            {"ic_listen", T.t("Listen"), new Runnable() { public void run() { m.show("bible", false); m.listen(tr, book, ch); } }},
            {"ic_minus", "A−", new Runnable() { public void run() { textSize(1 / 1.12f); } }},
            {"ic_plus", "A+", new Runnable() { public void run() { textSize(1.12f); } }},
        };
    }
    boolean picsOn() { return "1".equals(K.get("pics", "1")); }
    void setCont(boolean on) { K.put("cont", on ? "1" : "0"); draw(true, 0); }
    void setFathersMarks(boolean on) { K.put("fathersMarks", on ? "1" : "0"); draw(true, 0); }
    void setPics(boolean on) { K.put("pics", on ? "1" : "0"); ppBar(); }
    void textSize(float f) { size = Math.max(0.7f, Math.min(2.4f, size * f)); K.putf("size", size); draw(true, 0); }

    void more() {
        String[] items = {T.t("Compare with another Bible…"), T.t("Map of this chapter"), T.t("Larger text"), T.t("Smaller text"), T.t("Usual text size"),
            (contOn() ? "☑ " : "☐ ") + T.t("Continuous reading"), ("1".equals(K.get("pics", "1")) ? "☑ " : "☐ ") + T.t("Pictures beside the text")};
        new Ask(m).setItems(T.all(items), new DialogInterface.OnClickListener() { public void onClick(DialogInterface d, int i) {
            if (i == 5) { K.put("cont", contOn() ? "0" : "1"); draw(true, 0); return; }
            if (i == 6) { K.put("pics", "1".equals(K.get("pics", "1")) ? "0" : "1"); ppBar(); return; }
            if (i == 0) chooseBible(true);
            else if (i == 1) m.mapChapter(book, ch);
            else { size = i == 4 ? 1f : Math.max(0.7f, Math.min(2.4f, size * (i == 2 ? 1.12f : 1 / 1.12f))); K.putf("size", size); draw(true, 0); }
        } }).show();
    }

    // ---------- the Church Fathers on this chapter ----------
    void fathers() { fathers(book, ch, 0); }
    /** only > 0: what they say on that one verse (4.64) */
    void fathers(String book, int ch, int only) {
        StringBuilder h = new StringBuilder();
        Object o = Db.get().readJson("fathers/" + Db.canon(book) + ".json.gz");
        JSONObject names = K.info().optJSONObject("fathers");
        if (!(o instanceof JSONObject)) h.append(T.t("<p>The Church Fathers' commentary is not on this phone yet. Open the menu, then Downloads.</p>"));
        else try {
            JSONObject d = (JSONObject) o;
            JSONArray au = d.getJSONArray("a"), src = d.getJSONArray("s");
            List<Object[]> rows = new ArrayList<>();
            for (Object[] x : Commentary.sayings(d, tr, Db.canon(book), ch)) {
                int v1 = (Integer) x[0], v2 = (Integer) x[1];
                boolean ok = only > 0 ? only >= v1 && only <= v2 && v1 > 0 : sel.isEmpty() || v1 == 0;
                if (only == 0) for (int w : sel) if (w >= v1 && w <= v2) ok = true;
                if (ok) rows.add(x);
            }
            if (rows.isEmpty()) h.append("<p>").append(T.t(only == 0 && sel.isEmpty() ? "Nothing from the Fathers on this chapter in the writings we have." : "The Fathers say nothing on this verse in the writings we have.")).append("</p>");
            else if (only == 0 && !sel.isEmpty()) h.append(T.t("<p><small>On the verses you chose.</small></p>"));
            for (Object[] x : rows) {
                JSONArray r = (JSONArray) x[2];
                String a = au.optString(r.getInt(2)); JSONArray nm = names != null ? names.optJSONArray(a) : null;
                int v1 = (Integer) x[0], v2 = (Integer) x[1];
                String s = src.optString(r.getInt(3)); if (s.contains("Catena Aurea")) s = T.t("from the Catena Aurea");
                h.append("<h3>").append(K.esc(T.t(nm != null ? nm.optString(0) : a))).append("</h3><p><small>")
                 .append(nm != null && nm.optString(1).length() > 0 ? K.esc(nm.optString(1)) + " · " : "")
                 .append(v1 > 0 ? "v. " + v1 + (v2 > v1 ? "–" + v2 : "") : T.t("the chapter")).append("</small></p><blockquote><i>")
                 .append(K.esc(r.getString(4).replaceFirst("^\\(in loco\\.?\\)\\s*", ""))).append("</i></blockquote><p><small>").append(K.esc(s)).append("</small></p>");
            }
        } catch (Throwable t) { h.append(T.t("<p>Could not read the commentary.</p>")); }
        sheet(T.t("The Church Fathers") + " · " + K.bookName(book, tr) + " " + ch + (only > 0 ? K.cv() + only : ""), h.toString());
    }

    /** a panel that slides up with a text */
    void sheet(String title, String html) {
        final Dialog d = new Dialog(m, android.R.style.Theme_DeviceDefault_Light_NoActionBar);
        LinearLayout box = new LinearLayout(m); box.setOrientation(LinearLayout.VERTICAL); box.setBackgroundColor(K.bg());
        html = T.t(html); ImageButton close = m.barButton("ic_close", T.t("Close"), new View.OnClickListener() { public void onClick(View v) { d.dismiss(); } });
        box.addView(m.bar(m.barTitle(title), close));
        ScrollView sv = new ScrollView(m);
        TextView t = new TextView(m); t.setPaddingRelative(K.dp(18), K.dp(12), K.dp(18), K.dp(40)); t.setTextColor(K.fg()); K.reading(t, K.strip(html), 18 * size, false);
        t.setText(K.cx(Html.fromHtml(html, Html.FROM_HTML_MODE_COMPACT))); t.setTextIsSelectable(true);
        sv.addView(t); box.addView(sv, new LinearLayout.LayoutParams(-1, 0, 1));
        T.direction(box); d.setContentView(box); d.show();
    }

    // ---------- search ----------
    /* 4.15: the Bible search answers while you type (on the phone, nothing is asked of the website).
       A reference ("John 3:16", "Ps 23", "Jean 3") shows "Go to …" at once; words show the verses after a short pause,
       the words marked; Enter still lists everything (up to 400). A search overtaken by more typing is dropped. */
    int searchGen;
    Object[] refOf(String s) {
        s = s.trim();
        java.util.regex.Matcher mm = java.util.regex.Pattern.compile("^([1-4]?\\s*\\p{L}[\\p{L}\\p{M}\\s.]*?)\\.?\\s+(\\d{1,3})(?:\\s*[:.,]\\s*(\\d{1,3})(?:\\s*[-–—]\\s*(\\d{1,3}))?)?$").matcher(s);
        if (!mm.find()) return null;
        String n = fold(mm.group(1)).replaceAll("[^\\p{L}\\p{N}]", "");
        if (n.length() < 2) return null;
        String best = null; int bl = 999;
        for (String[] b : Db.get().books(tr)) for (String lab : new String[]{K.bookName(b[0], tr), b[1], b[0]}) {
            String x = fold(lab).replaceAll("[^\\p{L}\\p{N}]", ""); if (x.isEmpty()) continue;
            if (x.equals(n)) { best = b[0]; bl = 0; }
            else if (bl > 0 && x.startsWith(n) && x.length() < bl) { best = b[0]; bl = x.length(); }
        }
        if (best == null) return null;
        int c = Integer.parseInt(mm.group(2)), v = mm.group(3) != null ? Integer.parseInt(mm.group(3)) : 0;
        if (!Db.get().chapters(tr, best).contains(c)) return null;
        return new Object[]{best, c, v};
    }
    /** 4.33: the words the smarter search found, marked (every form, compared without accents or marks) */
    static CharSequence marked(String text, java.util.Set<String> marks) {
        String t = K.strip(text); SpannableStringBuilder sb = new SpannableStringBuilder(t);
        for (int[] sp : Search.spans(t, marks)) sb.setSpan(new BackgroundColorSpan(K.dark() ? 0x88806010 : 0xffffe9a8), sp[0], sp[1], Spanned.SPAN_EXCLUSIVE_EXCLUSIVE);
        return sb;
    }
    static CharSequence marked(String text, String q) {
        String t = K.strip(text); SpannableStringBuilder sb = new SpannableStringBuilder(t);
        String ft = fold(t);
        if (ft.length() == t.length()) for (String w : q.trim().split("\\s+")) {
            String fw = fold(w); if (fw.length() < 2) continue;
            int i = 0; while ((i = ft.indexOf(fw, i)) >= 0) { sb.setSpan(new BackgroundColorSpan(K.dark() ? 0x88806010 : 0xffffe9a8), i, i + fw.length(), Spanned.SPAN_EXCLUSIVE_EXCLUSIVE); i += fw.length(); }
        }
        return sb;
    }
    // ---------- 4.18: a smarter search, as on the website: chosen verses on a topic, and the Church Fathers ----------
    static org.json.JSONArray topics;
    JSONObject topicOf(String q) {
        try {
            if (topics == null) { java.io.InputStream in = m.getAssets().open("search-topics.json"); java.io.ByteArrayOutputStream b = new java.io.ByteArrayOutputStream(); byte[] buf = new byte[16384]; int k; while ((k = in.read(buf)) > 0) b.write(buf, 0, k); in.close(); topics = new org.json.JSONArray(b.toString("UTF-8")); }
        } catch (Throwable t) { topics = new org.json.JSONArray(); }
        String nq = fold(q).replaceAll("[^\\p{L}\\p{N}\\s-]+", " ").trim().replaceAll("\\s+", " ");
        if (nq.isEmpty() || nq.split(" ").length > 5) return null;
        java.util.List<String> qw = java.util.Arrays.asList(nq.split(" "));
        JSONObject best = null; int bs = 0;
        String[] langs = {K.lang(), "en"};
        for (int i = 0; i < topics.length(); i++) {
            JSONObject t = topics.optJSONObject(i); JSONObject kk = t.optJSONObject("k"); if (kk == null) continue;
            for (String l : langs) { org.json.JSONArray ks = kk.optJSONArray(l); if (ks == null) continue;
                for (int j = 0; j < ks.length(); j++) {
                    String k = fold(ks.optString(j)).trim(); if (k.isEmpty()) continue; int sc = 0;
                    if (k.equals(nq)) sc = 3;
                    else if (k.contains(" ") && (" " + nq + " ").contains(" " + k + " ")) sc = 2;
                    else if (!k.contains(" ")) { if (qw.contains(k)) sc = 1; else if (k.length() >= 5 && qw.size() <= 2) for (String w : qw) if (w.length() >= 4 && (w.startsWith(k) || k.startsWith(w))) sc = 1; }
                    if (sc > bs) { bs = sc; best = t; }
                }
            }
        }
        return best;
    }
    void addTopic(LinearLayout list, JSONObject t, final Dialog d) {
        JSONObject n = t.optJSONObject("n"); String name = n != null ? n.optString(K.lang(), n.optString("en")) : t.optString("id");
        TextView h = K.text(m, "📖 " + T.t("Chosen verses") + ": " + name, 13.5f, K.brand(), true); h.setPaddingRelative(K.dp(16), K.dp(12), K.dp(16), K.dp(4)); list.addView(h);
        org.json.JSONArray r = t.optJSONArray("r"); int shown = 0;
        for (int i = 0; r != null && i < r.length() && shown < 4; i++) {
            java.util.regex.Matcher mm = java.util.regex.Pattern.compile("^([0-9A-Z]{3}) (\\d+):(\\d+)(?:-(\\d+))?$").matcher(r.optString(i)); if (!mm.find()) continue;
            final String book = Db.get().findBook(tr, mm.group(1)); if (book == null) continue;
            final int c = Integer.parseInt(mm.group(2)), v1 = Integer.parseInt(mm.group(3)), v2 = mm.group(4) != null ? Integer.parseInt(mm.group(4)) : v1;
            StringBuilder tx = new StringBuilder(); for (Object[] x : Db.get().passage(tr, book, c, v1, c, v2)) tx.append(K.strip((String) x[2])).append(' ');
            if (tx.length() == 0) continue; shown++;
            list.addView(K.row(m, K.ltr(K.bookName(book, tr) + " " + c + K.cv() + v1 + (v2 > v1 ? "–" + v2 : "")), tx.toString().trim(), new View.OnClickListener() { public void onClick(View v) { d.dismiss(); BiblePage.this.go(book, c, v1); } }));
            list.addView(K.divider(m));
        }
    }
    static JSONObject sayingsAll;
    void openFather(String f, String w, int n) {
        if (Db.get().readJson("library/" + f + ".json.gz") instanceof JSONObject) { m.show("fathers", true); Main.Page p = m.page("fathers"); if (p instanceof LibPage) ((LibPage) p).open(f, w, n); }
        else { m.show("fathers", true); K.toast("This writing is not on this phone yet: it can be downloaded in the Library."); }
    }
    void addFathers(final LinearLayout list, final String s, final int gen, final Dialog d) {
        if (s.trim().length() < 3) return;
        final String[] ws = fold(s).split("\\s+");
        final JSONObject names = K.info().optJSONObject("fathers");
        final TextView[] head = new TextView[1];
        final Runnable header = new Runnable() { public void run() { if (head[0] != null) return; head[0] = K.text(m, "☦ " + T.t("Church Fathers"), 13.5f, K.brand(), true); head[0].setPaddingRelative(K.dp(16), K.dp(14), K.dp(16), K.dp(4)); list.addView(head[0]); } };
        /* the sayings (on the phone) */
        try {
            if (sayingsAll == null) { java.io.InputStream in = m.getAssets().open("sayings.json"); java.io.ByteArrayOutputStream b = new java.io.ByteArrayOutputStream(); byte[] buf = new byte[16384]; int k; while ((k = in.read(buf)) > 0) b.write(buf, 0, k); in.close(); sayingsAll = new JSONObject(b.toString("UTF-8")); }
            int found = 0;
            for (java.util.Iterator<String> it = sayingsAll.keys(); it.hasNext() && found < 3; ) {
                final String f = it.next(); org.json.JSONArray th = sayingsAll.optJSONObject(f).optJSONArray("themes");
                org.json.JSONArray nm = names != null ? names.optJSONArray(f) : null; final String who = nm != null ? nm.optString(0) : f;
                for (int i = 0; th != null && i < th.length() && found < 3; i++) { org.json.JSONArray ss = th.optJSONObject(i).optJSONArray("s");
                    for (int j = 0; j < ss.length() && found < 3; j++) { final JSONObject x = ss.optJSONObject(j); String fq = fold(x.optString("q")); boolean all = true; for (String w : ws) if (w.length() > 1 && !fq.contains(w)) all = false;
                        if (!all) continue; found++; header.run();
                        list.addView(K.row(m, "❝ " + who + " · " + x.optString("c"), x.optString("q"), new View.OnClickListener() { public void onClick(View v) { d.dismiss(); if (x.optString("w").length() > 0) openFather(f, x.optString("w"), x.optInt("n")); } }));
                        list.addView(K.divider(m)); } }
            }
        } catch (Throwable t) {}
        /* their writings (asked of the website, when there is a connection) */
        if (!Net.online()) return;
        K.bg(new K.Work<JSONObject>() { public JSONObject run() throws Exception { return gen == searchGen ? Net.ajax("kjtb_data", Net.map("op", "lib_find", "q", s), null) : null; } }, new K.Done<JSONObject>() { public void done(JSONObject j, Throwable e) {
            if (j == null || gen != searchGen || !j.optBoolean("success")) return;
            org.json.JSONArray rows = j.optJSONObject("data") != null ? j.optJSONObject("data").optJSONArray("rows") : null; if (rows == null || rows.length() == 0) return;
            header.run();
            for (int i = 0; i < rows.length() && i < 5; i++) { final JSONObject x = rows.optJSONObject(i);
                list.addView(K.row(m, "📜 " + x.optString("name") + " · " + x.optString("wt"), android.text.Html.fromHtml(x.optString("snip"), android.text.Html.FROM_HTML_MODE_COMPACT), new View.OnClickListener() { public void onClick(View v) { d.dismiss(); openFather(x.optString("f"), x.optString("w"), x.optInt("n")); } }));
                list.addView(K.divider(m)); }
        } });
    }

    void search() {
        Search.ready(tr);   // 4.33: made ready while the words are typed
        final Dialog d = new Dialog(m, android.R.style.Theme_DeviceDefault_Light_NoActionBar);
        LinearLayout box = new LinearLayout(m); box.setOrientation(LinearLayout.VERTICAL); box.setBackgroundColor(K.bg());
        final EditText q = new EditText(m); q.setHint(T.t("Search words in ") + K.shortBible(tr)); q.setSingleLine(true); q.setImeOptions(EditorInfo.IME_ACTION_SEARCH);
        LinearLayout head = new LinearLayout(m); head.setGravity(Gravity.CENTER_VERTICAL); head.setPaddingRelative(K.dp(8), K.dp(4), K.dp(8), 0);
        ImageButton close = new ImageButton(m); close.setImageResource(m.icon("ic_close")); close.setImageTintList(ColorStateList.valueOf(K.brand()));
        close.setBackgroundResource(android.R.drawable.list_selector_background);
        close.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { d.dismiss(); } });
        head.addView(q, new LinearLayout.LayoutParams(0, -2, 1)); head.addView(close, new LinearLayout.LayoutParams(K.dp(48), K.dp(48)));
        box.addView(head);
        final LinearLayout list = new LinearLayout(m); list.setOrientation(LinearLayout.VERTICAL);
        ScrollView sv = new ScrollView(m); sv.addView(list); box.addView(sv, new LinearLayout.LayoutParams(-1, 0, 1));
        final android.os.Handler h = new android.os.Handler(android.os.Looper.getMainLooper());
        final Runnable[] live = new Runnable[1];
        class Run { void go(final String s, final int limit) {
            final int gen = ++searchGen;
            list.removeAllViews();
            final Object[] r = refOf(s);
            if (r != null) {
                int v = (Integer) r[2];
                list.addView(K.row(m, "📖 " + T.t("Go to") + " " + K.bookName((String) r[0], tr) + " " + r[1] + (v > 0 ? ":" + v : ""), null, new View.OnClickListener() { public void onClick(View x) { d.dismiss(); BiblePage.this.go((String) r[0], (Integer) r[1], (Integer) r[2]); } }));
                list.addView(K.divider(m));
                if (limit < 400) return;
            }
            boolean cjk = s.matches(".*[\\u3400-\\u9fff\\u3040-\\u30ff\\uac00-\\ud7af].*");
            if (s.length() < 3 && !cjk) return;
            final TextView wait = K.text(m, T.t("Searching…"), 14, K.dim(), false); wait.setPaddingRelative(K.dp(16), K.dp(8), 0, K.dp(4)); list.addView(wait);
            K.bg(new K.Work<Search.Result>() { public Search.Result run() {   /* 4.33: the smarter search (spelling forgiven, every form of a word, best first) */
                if (gen != searchGen) return null;
                Search ix = Search.of(tr);
                if (ix != null) return ix.search(s, limit);
                Search.Result r = new Search.Result(); List<Object[]> rows = Db.get().search(tr, s, limit);
                for (Object[] x : rows) { r.rows.add(x); r.every.add(true); }
                r.total = r.full = rows.size(); r.marks.add("\u0000");
                return r;
            } }, new K.Done<Search.Result>() { public void done(Search.Result res, Throwable err) {
                if (gen != searchGen) return;
                list.removeView(wait);
                final List<String[]> ms = Measures.search(s, Db.get().bibleLang(tr));   /* 4.45 */
                if (res != null && !ms.isEmpty() && (!res.fixed.isEmpty() || res.rows.isEmpty())) {   /* 4.46: "denarius": the word this Bible uses ("penny"), never a look-alike ("Darius") */
                    res.rows.clear(); res.every.clear(); res.total = 0; res.fixed.clear();
                    Search ix = Search.of(tr);
                    for (int j = 4; ix != null && j < ms.get(0).length; j++) {
                        String w = ms.get(0)[j]; if (w.trim().contains(" ")) continue;
                        Search.Result r2 = ix.search(w, limit);
                        if (r2 != null && !r2.rows.isEmpty() && r2.fixed.isEmpty()) {
                            res.rows.addAll(r2.rows); res.every.addAll(r2.every); res.total = r2.total; res.marks.clear(); res.marks.addAll(r2.marks);
                            if (!s.trim().contains(" ")) res.fixed.add(new String[]{Search.words(s).isEmpty() ? s : Search.words(s).get(0), w});
                            break;
                        }
                    }
                }
                if (res != null && !res.fixed.isEmpty()) {
                    StringBuilder fx = new StringBuilder();
                    for (String w : Search.words(s)) { String u = w; for (String[] f : res.fixed) if (f[0].equals(w)) u = f[1]; fx.append(fx.length() > 0 ? " " : "").append(u); }
                    TextView sf = K.text(m, T.t("Showing results for") + ": " + fx, 15, K.fg(), true); sf.setPaddingRelative(K.dp(16), K.dp(10), K.dp(16), 0); list.addView(sf);
                }
                final JSONObject topic = topicOf(s); /* 4.18: chosen verses on a topic first, as on the website */
                if (topic != null) addTopic(list, topic, d);
                try {   /* 4.45: a measure, a weight or a coin: its card, and the word this Bible uses for it */
                    for (int i = 0; i < ms.size(); i++) {
                        final String[] x = ms.get(i);
                        if (i == 0) { TextView mh = K.text(m, "📏 " + T.t("Measures & money"), 13.5f, K.brand(), true); mh.setPaddingRelative(K.dp(16), K.dp(12), K.dp(16), K.dp(4)); list.addView(mh); }
                        list.addView(K.row(m, "📏 " + x[1] + " · " + x[2], x[3], new View.OnClickListener() { public void onClick(View v) { Measures.card(m, x[0]); } }));
                        list.addView(K.divider(m));
                        for (int j = 4; j < x.length; j++) {
                            final String w = x[j];
                            list.addView(K.row(m, "🔎 " + w, T.t("Search"), new View.OnClickListener() { public void onClick(View v) { q.setText(w); q.setSelection(w.length()); } }));
                            list.addView(K.divider(m));
                        }
                    }
                } catch (Throwable t) {}
                int total = res == null ? 0 : res.total;
                String cnt = total == 0 ? T.t("Nothing found") : total + (res.marks.contains("\u0000") && total >= limit ? "+ " : " ") + T.t("found");
                if (limit < 400 && res != null && res.rows.size() >= limit) cnt += " · " + T.t("Press Enter for all the results");
                TextView n = K.text(m, cnt, 14, K.dim(), false); n.setPaddingRelative(K.dp(16), K.dp(8), 0, K.dp(4)); list.addView(n);
                boolean most = false;
                if (res != null) for (int i = 0; i < res.rows.size(); i++) {
                    final Object[] x = res.rows.get(i);
                    if (!res.every.get(i) && !most) { most = true; TextView h2 = K.text(m, T.t("Verses with most of the words"), 15, K.brand(), true); h2.setPaddingRelative(K.dp(16), K.dp(14), 0, K.dp(4)); list.addView(h2); }
                    CharSequence body = res.marks.contains("\u0000") ? marked((String) x[3], s) : marked((String) x[3], res.marks);
                    list.addView(K.row(m, K.bookName((String) x[0], tr) + " " + x[1] + K.cv() + x[2], body, new View.OnClickListener() { public void onClick(View v) { d.dismiss(); BiblePage.this.go((String) x[0], (Integer) x[1], (Integer) x[2]); } }));
                    list.addView(K.divider(m));
                }
                addFathers(list, s, gen, d); /* 4.18: what the Church Fathers said (sayings on the phone; their writings online) */
            } });
        } }
        final Run run = new Run();
        q.addTextChangedListener(new TextWatcher() {
            public void beforeTextChanged(CharSequence s, int a, int b, int c) {}
            public void onTextChanged(CharSequence s, int a, int b, int c) {}
            public void afterTextChanged(Editable e) {
                if (live[0] != null) h.removeCallbacks(live[0]);
                final String s = e.toString().trim();
                if (s.isEmpty()) { searchGen++; list.removeAllViews(); return; }
                live[0] = new Runnable() { public void run() { if (q.getText().toString().trim().equals(s)) run.go(s, 60); } };
                h.postDelayed(live[0], refOf(s) != null ? 0 : 350);
            }
        });
        q.setOnEditorActionListener(new TextView.OnEditorActionListener() { public boolean onEditorAction(TextView v, int a, android.view.KeyEvent e) {
            final String s = q.getText().toString().trim(); if (s.isEmpty()) return true;
            if (live[0] != null) h.removeCallbacks(live[0]);
            K.put("last_search", s);
            Object[] r = refOf(s);
            if (r != null) { d.dismiss(); go((String) r[0], (Integer) r[1], (Integer) r[2]); return true; }
            run.go(s, 400);
            return true;
        } });
        d.setOnDismissListener(new DialogInterface.OnDismissListener() { public void onDismiss(DialogInterface x) { searchGen++; if (live[0] != null) h.removeCallbacks(live[0]); } });
        T.direction(box); d.setContentView(box); d.show();
        q.setText(K.get("last_search", "")); q.setSelection(q.getText().length());
        q.requestFocus();
    }

    // ---------- 4.1: the verse being read by the player glows; the page follows it unless you scroll away ----------
    Object readSpan; long awayUntil;
    void reading(int v) { reading(v, true); }
    void reading(int v, boolean follow) {
        CharSequence cs = text.getText();
        if (!(cs instanceof android.text.Spannable)) return;
        android.text.Spannable sp = (android.text.Spannable) cs;
        if (readSpan != null) { sp.removeSpan(readSpan); readSpan = null; }
        if (v <= 0) return;
        for (int[] p : vpos) if (p[0] == v) {
            readSpan = new BackgroundColorSpan(K.dark() ? 0x66c9a227 : 0x55f3c548);
            sp.setSpan(readSpan, p[1], p[2], Spanned.SPAN_EXCLUSIVE_EXCLUSIVE);
            if (follow && K.get("audio_follow", "1").equals("1") && System.currentTimeMillis() > awayUntil && text.getLayout() != null) {
                // 4.26: counted from the top of the page (the people, places and pictures above the text pushed it down,
                // so the page no longer followed the voice)
                int y = text.getTop() + text.getLayout().getLineTop(text.getLayout().getLineForOffset(p[1]));
                if (y < scroll.getScrollY() + K.dp(30) || y > scroll.getScrollY() + scroll.getHeight() * 2 / 3) scroll.smoothScrollTo(0, Math.max(0, y - K.dp(60)));
            }
            return;
        }
    }

    // ---------- 4.2: Bible Study Journey under each chapter ----------
    LinearLayout markBar; long shownAt; boolean autoDone;
    // 4.22: continuous reading: the next chapter under this one
    LinearLayout contBox; List<Object[]> contItems = new ArrayList<>(); String contCurB; int contCurC; boolean contAdding;

    String journeyKey() { String b = Db.canon(book); Journey.init(); return Journey.BY.containsKey(b) ? b + "." + ch : null; }

    void markBar() {
        markBar.removeAllViews();
        // 4.6: the map of this chapter, and the people and places (they need the dictionary and the maps on the phone)
        LinearLayout pp = new LinearLayout(m); pp.setPaddingRelative(0, 0, 0, K.dp(8));
        pp.addView(K.pill(m, T.t("🗺 Map of this chapter"), false, new View.OnClickListener() { public void onClick(View v) { m.mapChapter(book, ch); } }));
        boolean helps = Db.get().file("maps/places.json").exists() && Db.get().file("dictionary/people.json").exists();
        markBar.addView(pp);
        final String k = journeyKey(); if (k == null) return;
        JSONArray r = Journey.read().optJSONArray(k);
        if (r == null) {
            android.widget.Button b = K.button(m, T.t("✓ Mark as read · ") + Journey.label(k), true);
            b.setBackground(K.round(0xff6d1530, 22)); b.setTextColor(0xffffffff);
            b.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { mark(k, "button"); } });
            markBar.addView(b, new LinearLayout.LayoutParams(-2, -2));
        } else {
            int today = Journey.today();
            TextView t = K.text(m, "✓ " + Journey.label(k) + " read" + (r.optInt(2, 1) > 1 ? " " + r.optInt(2) + "×" : "") + " · " + Journey.fmt(r.optInt(1)), 15, K.dark() ? 0xff9fd59a : 0xff2e7d32, true);
            markBar.addView(t);
            LinearLayout row = new LinearLayout(m);
            if (r.optInt(1) == today) row.addView(K.pill(m, "Undo", false, new View.OnClickListener() { public void onClick(View v) { Journey.unmark(k); } }));
            else row.addView(K.pill(m, T.t("I read it again"), false, new View.OnClickListener() { public void onClick(View v) { mark(k, "again"); } }));
            Journey.PlanStatus ps = Journey.planStatus();
            if (ps != null) {
                List<String> all = new ArrayList<>(); for (List<String> x : ps.parts) all.addAll(x);
                final String nx = Journey.nextUnread(all);
                if (nx != null && !nx.equals(k)) row.addView(K.pill(m, "Next in my plan: " + Journey.label(nx) + " →", false, new View.OnClickListener() { public void onClick(View v) { String[] p = nx.split("\\."); go(p[0], Integer.parseInt(p[1]), 0); } }));
            }
            markBar.addView(row);
            if (Journey.note.length() > 0) markBar.addView(K.text(m, Journey.note, 14, K.dim(), false));
        }
    }

    void mark(String k, String how) {
        for (Object[] mi : Journey.mark(k, how)) K.toast(mi[1] + " " + T.t((String) mi[2]) + " · “" + T.t((String) mi[4]) + "” " + T.t((String) mi[5]));
    }

    /** "Mark chapters automatically": at the end of the chapter, after 40 seconds on it */
    void autoMark() {
        if (autoDone || !Journey.settings().optBoolean("auto", false)) return;
        String k = journeyKey(); if (k == null || Journey.isRead(k)) return;
        View c = scroll.getChildAt(0);
        if (c != null && scroll.getScrollY() + scroll.getHeight() >= c.getHeight() - K.dp(140) && System.currentTimeMillis() - shownAt > 40000) { autoDone = true; mark(k, "auto"); }
    }
}
