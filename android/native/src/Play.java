/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.app.Activity;
import android.app.AlertDialog;
import android.content.Context;
import android.content.DialogInterface;
import android.content.Intent;
import android.content.SharedPreferences;
import android.content.res.AssetFileDescriptor;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Canvas;
import android.graphics.LinearGradient;
import android.graphics.Matrix;
import android.graphics.Paint;
import android.graphics.Path;
import android.graphics.RadialGradient;
import android.graphics.Rect;
import android.graphics.RectF;
import android.graphics.Shader;
import android.graphics.Typeface;
import android.media.AudioAttributes;
import android.media.MediaPlayer;
import android.media.SoundPool;
import android.net.Uri;
import android.text.InputFilter;
import android.text.InputType;
import android.text.Layout;
import android.text.StaticLayout;
import android.text.TextPaint;
import android.view.Choreographer;
import android.view.KeyEvent;
import android.view.MotionEvent;
import android.view.View;
import android.view.WindowManager;
import android.widget.EditText;
import android.widget.LinearLayout;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.util.ArrayDeque;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.Map;

/** 4.81 · the place where the games, the Daily Helps, the Living Atlas, the alphabet and the measures are drawn: by the
    app itself, on the phone's own canvas. No web page. The games (games.jar) are the same program as in the Linux and
    Mac app, made from one source. */
final class Play extends View implements kg.Pen, Choreographer.FrameCallback {
    interface Host { void over(); void playing(boolean on); void page(String id); }
    static final String DIR = "play/";
    final Activity act; final Host host; kg.App app; final float d; final Sounds snd;
    boolean alive, idle; long last; int quiet; String lang;

    Play(Activity a, Host h) {
        super(a); act = a; host = h; d = a.getResources().getDisplayMetrics().density; snd = new Sounds(a); lang = K.lang();
        setFocusable(true); setFocusableInTouchMode(true); setContentDescription("");
        stroke.setStyle(Paint.Style.STROKE); stroke.setStrokeCap(Paint.Cap.ROUND); stroke.setStrokeJoin(Paint.Join.ROUND); pic.setFilterBitmap(true);
    }

    boolean open(String id, String arg) { if (!counted) { counted = true; opened++; } app = new kg.App(this); fit(); boolean ok = app.open(id, arg); requestFocus(); return ok; }
    int it, ib;   // what the camera's cut-out and the bars take, above and below
    void fit() { if (app != null && getWidth() > 0) { app.size(getWidth() / d, getHeight() / d, it / d, ib / d); invalidate(); } }
    @Override protected void onSizeChanged(int w, int h, int ow, int oh) { fit(); }

    void resume() { if (alive) return; alive = true; last = 0; Choreographer.getInstance().postFrameCallback(this); snd.wake(); }
    void pause() { alive = false; Choreographer.getInstance().removeFrameCallback(this); snd.sleep(); }
    void end() { pause(); if (app != null && app.game != null) app.game.leave(); app = null; snd.close(); layers.clear(); if (counted) { counted = false; if (--opened <= 0) { opened = 0; pics.clear(); } } }
    /** 4.85: the last game that closes lets go of the pictures: they do not pile up in the phone's memory */
    static int opened; boolean counted;

    @Override public void doFrame(long ns) {
        if (!alive || app == null) return; Choreographer.getInstance().postFrameCallback(this);
        double dt = last == 0 ? 1 / 60.0 : Math.min(.1, (ns - last) / 1e9); if (last != 0 && dt < .0125) return; last = ns;
        try { if (app.tick(dt)) invalidate(); } catch (Throwable t) { android.util.Log.e("KJT", "tick", t); }
    }

    @Override protected void onDraw(Canvas canvas) {
        if (app == null) return; c = canvas; int n = canvas.save(); c.scale(d, d); stack.clear(); al = 1; als.clear();
        try { app.draw(); } catch (Throwable t) { android.util.Log.e("KJT", "play", t); }
        canvas.restoreToCount(n); c = canvas;
    }

    // ---------- fingers
    float pd; boolean two;
    @Override public boolean onTouchEvent(MotionEvent e) {
        if (app == null) return false; double x = e.getX() / d, y = e.getY() / d;
        switch (e.getActionMasked()) {
            case MotionEvent.ACTION_DOWN: two = false; app.down(x, y); break;
            case MotionEvent.ACTION_POINTER_DOWN: if (e.getPointerCount() == 2) { two = true; app.move(-999, -999); app.up(-999, -999); pd = dist(e); } break;
            case MotionEvent.ACTION_MOVE:
                if (two) { if (e.getPointerCount() >= 2) { float n = dist(e); if (pd > 10 && n > 10) app.pinch(n / pd, (e.getX(0) + e.getX(1)) / 2 / d, (e.getY(0) + e.getY(1)) / 2 / d); pd = n; } }
                else { for (int i = 0; i < e.getHistorySize(); i++) app.move(e.getHistoricalX(i) / d, e.getHistoricalY(i) / d); app.move(x, y); }
                break;
            case MotionEvent.ACTION_UP: if (!two) app.up(x, y); two = false; break;
            case MotionEvent.ACTION_CANCEL: app.move(-999, -999); app.up(-999, -999); two = false; break;
        }
        invalidate(); return true;
    }
    static float dist(MotionEvent e) { return (float) Math.hypot(e.getX(0) - e.getX(1), e.getY(0) - e.getY(1)); }
    @Override public boolean onGenericMotionEvent(MotionEvent e) {
        if (app != null && e.getActionMasked() == MotionEvent.ACTION_SCROLL) { double v = e.getAxisValue(MotionEvent.AXIS_VSCROLL), x = e.getX() / d, y = e.getY() / d; if (app.wants(x, y)) app.pinch(v > 0 ? 1.12 : 1 / 1.12, x, y); else app.wheel(-v * 60); invalidate(); return true; }
        return super.onGenericMotionEvent(e);
    }
    @Override public boolean onKeyDown(int k, KeyEvent e) {
        if (app == null) return super.onKeyDown(k, e); String s = null;
        switch (k) {
            case KeyEvent.KEYCODE_DPAD_LEFT: s = "ArrowLeft"; break; case KeyEvent.KEYCODE_DPAD_RIGHT: s = "ArrowRight"; break; case KeyEvent.KEYCODE_DPAD_UP: s = "ArrowUp"; break; case KeyEvent.KEYCODE_DPAD_DOWN: s = "ArrowDown"; break;
            case KeyEvent.KEYCODE_ENTER: case KeyEvent.KEYCODE_DPAD_CENTER: s = "Enter"; break; case KeyEvent.KEYCODE_DEL: case KeyEvent.KEYCODE_FORWARD_DEL: s = "Backspace"; break; case KeyEvent.KEYCODE_PAGE_DOWN: s = "PageDown"; break; case KeyEvent.KEYCODE_PAGE_UP: s = "PageUp"; break;
            default: int u = e.getUnicodeChar(); if (u >= 32) s = new String(Character.toChars(u));
        }
        if (s != null && app.key(s)) { invalidate(); return true; }
        return super.onKeyDown(k, e);
    }

    // ---------- drawing
    Canvas c; float al = 1; final ArrayDeque<Float> als = new ArrayDeque<>(); final Path path = new Path(); boolean has; float cx0, cy0;
    final Paint paint = new Paint(Paint.ANTI_ALIAS_FLAG), stroke = new Paint(Paint.ANTI_ALIAS_FLAG), pic = new Paint(Paint.ANTI_ALIAS_FLAG | Paint.FILTER_BITMAP_FLAG | Paint.DITHER_FLAG); final RectF rf = new RectF(); final Rect rs = new Rect();
    int col(int v) { return al >= 1 ? v : (v & 0xffffff) | (Math.round((v >>> 24) * al) << 24); }
    public void save() { c.save(); als.push(al); }
    public void restore() { c.restore(); al = als.isEmpty() ? 1 : als.pop(); }
    public void move(double x, double y) { c.translate((float) x, (float) y); }
    public void turn(double a) { c.rotate((float) Math.toDegrees(a)); }
    public void scale(double x, double y) { c.scale((float) x, (float) y); }
    public void alpha(double a) { al *= Math.max(0, Math.min(1, (float) a)); }
    public void begin() { path.rewind(); has = false; }
    public void to(double x, double y) { path.moveTo((float) x, (float) y); has = true; }
    public void line(double x, double y) { if (!has) to(x, y); else path.lineTo((float) x, (float) y); }
    public void quad(double a, double b, double x, double y) { if (!has) to(a, b); path.quadTo((float) a, (float) b, (float) x, (float) y); }
    public void curve(double a, double b, double e, double f, double x, double y) { if (!has) to(a, b); path.cubicTo((float) a, (float) b, (float) e, (float) f, (float) x, (float) y); }
    public void arc(double x, double y, double rx, double ry, double a0, double a1) {
        if (rx <= 0 || ry <= 0) return; rf.set((float) (x - rx), (float) (y - ry), (float) (x + rx), (float) (y + ry));
        if (Math.abs(a1 - a0) > 6.28) { path.addOval(rf, Path.Direction.CW); has = true; return; }
        path.arcTo(rf, (float) Math.toDegrees(a0), (float) Math.toDegrees(a1 - a0), !has); has = true;
    }
    public void close() { path.close(); }
    public void round(double x, double y, double w, double h, double r) { rf.set((float) x, (float) y, (float) (x + w), (float) (y + h)); float q = (float) Math.min(r, Math.min(w / 2, h / 2)); if (q <= .1f) path.addRect(rf, Path.Direction.CW); else path.addRoundRect(rf, q, q, Path.Direction.CW); has = true; }
    void rule(boolean eo) { path.setFillType(eo ? Path.FillType.EVEN_ODD : Path.FillType.WINDING); }
    public void clip(boolean eo) { rule(eo); c.clipPath(path); }
    public void fill(int v, boolean eo) { rule(eo); paint.setShader(null); paint.setColor(col(v)); c.drawPath(path, paint); }
    public void stroke(int v, double w) { stroke.setColor(col(v)); stroke.setStrokeWidth((float) w); c.drawPath(path, stroke); }
    public void grad(boolean radial, double x0, double y0, double x1, double y1, haxe.root.Array cols, haxe.root.Array stops, boolean eo) {
        int n = cols.length; int[] cc = new int[n]; float[] ss = new float[n]; for (int i = 0; i < n; i++) { cc[i] = ((Number) cols.__get(i)).intValue(); ss[i] = ((Number) stops.__get(i)).floatValue(); }
        paint.setShader(radial ? new RadialGradient((float) x0, (float) y0, Math.max(.01f, (float) x1), cc, ss, Shader.TileMode.CLAMP) : new LinearGradient((float) x0, (float) y0, (float) x1, (float) y1, cc, ss, Shader.TileMode.CLAMP));
        paint.setColor(0xffffffff); paint.setAlpha(Math.round(255 * al)); rule(eo); c.drawPath(path, paint); paint.setShader(null);
    }

    // ---------- words
    final TextPaint tp = new TextPaint(Paint.ANTI_ALIAS_FLAG | Paint.SUBPIXEL_TEXT_FLAG), hp = new TextPaint(Paint.ANTI_ALIAS_FLAG | Paint.SUBPIXEL_TEXT_FLAG);
    static final Typeface BOLD = Typeface.create(Typeface.DEFAULT, Typeface.BOLD);
    TextPaint font(TextPaint p, double size, boolean bold) { p.setTypeface(bold ? BOLD : Typeface.DEFAULT); p.setTextSize((float) size); return p; }
    /** pictures in the words that an older phone does not know: the nearest one it has (4.81) */
    static final String[] NEW = {"🧑‍🦲", "👴", "♟️", "♞", "🥧", "🍞", "🦒", "🐫", "🦓", "🐴", "🦗", "🐜", "🧑", "👤", "🧔", "👨", "🧠", "💭", "🧢", "🎩", "🧥", "👕", "🥳", "🎉", "🥺", "🙏", "🥾", "👞", "🦶", "👣", "🧩", "🔷", "🧭", "🗺️", "🧮", "🔢", "🧰", "🔧", "🧱", "⬜", "🧺", "🍞", "🩺", "💊", "🪓", "🔨", "🪔", "🕯️", "🥷", "👤", "🪙", "💰", "🪜", "📶", "🪟", "🏠", "🪨", "⛰️", "🪵", "🌳", "🫒", "🌿", "🪸", "🌊"};
    static HashMap<String, String> older;
    static String known(String s) {
        boolean any = false; for (int i = 0; i < s.length(); i++) { char c = s.charAt(i); if (c == '\ud83e' || c == '\ud83d' || c == '\u265f') { any = true; break; } } if (!any) return s;
        if (older == null) { older = new java.util.LinkedHashMap<>(); Paint p = new Paint(); for (int i = 0; i < NEW.length; i += 2) if (!p.hasGlyph(NEW[i])) older.put(NEW[i], NEW[i + 1]); }
        for (Map.Entry<String, String> e : older.entrySet()) if (s.contains(e.getKey())) s = s.replace(e.getKey(), e.getValue()); return s;
    }
    static String z(String s) { return known(Hant.z(s)); }
    public void text(String s, double x, double y, double size, int v, boolean bold, int at, int halo, double hw) {
        if (s == null || s.isEmpty() || size < 1) return; s = z(s); TextPaint p = font(tp, size, bold); CharSequence q = K.cx(s); float w = q instanceof String ? p.measureText(s) : Layout.getDesiredWidth(q, p), X = (float) x - (at == 0 ? w / 2 : at > 0 ? w : 0), Y = (float) (y + size * .36);
        if (!(q instanceof String)) { p.setColor(col(v)); StaticLayout l = new StaticLayout(q, p, (int) Math.ceil(w) + 2, Layout.Alignment.ALIGN_NORMAL, 1, 0, false); c.save(); c.translate(X, Y - l.getLineBaseline(0)); l.draw(c); c.restore(); return; }
        if (hw > 0) { font(hp, size, bold); hp.setStyle(Paint.Style.STROKE); hp.setStrokeJoin(Paint.Join.ROUND); hp.setStrokeWidth((float) hw); hp.setColor(col(halo)); c.drawText(s, X, Y, hp); }
        p.setColor(col(v)); c.drawText(s, X, Y, p);
    }
    public double width(String s, double size, boolean bold) { return s == null || s.isEmpty() ? 0 : font(tp, size, bold).measureText(z(s)); }
    final LinkedHashMap<String, StaticLayout> paras = new LinkedHashMap<String, StaticLayout>(200, .75f, true) { protected boolean removeEldestEntry(Map.Entry<String, StaticLayout> e) { return size() > 500; } };
    public double para(String s, double x, double y, double w, double size, int v, boolean bold, int at, boolean show) {
        if (s == null || s.isEmpty()) return 0; int W = Math.max(10, (int) w); String k = W + "|" + size + "|" + bold + "|" + at + "|" + s; StaticLayout l = paras.get(k);
        if (l == null) { TextPaint p = font(new TextPaint(Paint.ANTI_ALIAS_FLAG | Paint.SUBPIXEL_TEXT_FLAG), size, bold); CharSequence q = K.cx(z(s)); l = StaticLayout.Builder.obtain(q, 0, q.length(), p, W).setAlignment(at == 0 ? Layout.Alignment.ALIGN_CENTER : at < 0 ? Layout.Alignment.ALIGN_NORMAL : Layout.Alignment.ALIGN_OPPOSITE).setLineSpacing(0, 1.1f).setIncludePad(false).setTextDirection(android.text.TextDirectionHeuristics.FIRSTSTRONG_LTR).build(); paras.put(k, l); }
        if (show) { l.getPaint().setColor(col(v)); c.save(); c.translate((float) x, (float) y); l.draw(c); c.restore(); }
        return l.getHeight();
    }

    // ---------- pictures
    static final HashMap<String, Bitmap> pics = new HashMap<>(); final HashMap<String, Bitmap> layers = new HashMap<>(); final HashMap<String, Float> lk = new HashMap<>(); final ArrayDeque<Object[]> stack = new ArrayDeque<>();
    Bitmap bmp(String n) {
        Bitmap b = layers.get(n); if (b != null) return b; if (pics.containsKey(n)) return pics.get(n); if (n.indexOf('.') < 0) return null;
        try (InputStream in = K.asset(act, DIR + "art/" + n)) { b = BitmapFactory.decodeStream(in); } catch (OutOfMemoryError t) { pics.clear(); return null; } catch (Throwable t) { b = null; }
        pics.put(n, b); return b;
    }
    float k(String n) { Float f = lk.get(n); return f == null || !layers.containsKey(n) ? 1 : f; }
    public boolean img(String n, double sx, double sy, double sw, double sh, double x, double y, double w, double h) {
        Bitmap b = bmp(n); if (b == null) return false; if (w <= 0 || h <= 0 || sw <= 0 || sh <= 0) return true; float q = k(n);
        rs.set((int) Math.round(sx * q), (int) Math.round(sy * q), (int) Math.round((sx + sw) * q), (int) Math.round((sy + sh) * q)); rf.set((float) x, (float) y, (float) (x + w), (float) (y + h)); pic.setAlpha(Math.round(255 * al)); c.drawBitmap(b, rs, rf, pic); return true;
    }
    public int imgW(String n) { Bitmap b = bmp(n); return b == null ? 0 : (int) (b.getWidth() / k(n)); }
    public int imgH(String n) { Bitmap b = bmp(n); return b == null ? 0 : (int) (b.getHeight() / k(n)); }
    public void layer(String n, int w, int h) {
        float q = Math.min(d, 2600f / Math.max(1, Math.max(w, h))); Bitmap b;
        try { b = Bitmap.createBitmap(Math.max(1, (int) (w * q)), Math.max(1, (int) (h * q)), Bitmap.Config.ARGB_8888); } catch (OutOfMemoryError e) { q /= 2.5f; b = Bitmap.createBitmap(Math.max(1, (int) (w * q)), Math.max(1, (int) (h * q)), Bitmap.Config.ARGB_8888); }
        drop(n); stack.push(new Object[]{c, al, new ArrayDeque<>(als)}); layers.put(n, b); lk.put(n, q); c = new Canvas(b); c.scale(q, q); al = 1; als.clear();
    }
    @SuppressWarnings("unchecked") public void layerEnd() { Object[] o = stack.pop(); c = (Canvas) o[0]; al = (Float) o[1]; als.clear(); als.addAll((ArrayDeque<Float>) o[2]); }
    public void drop(String n) { layers.remove(n); lk.remove(n); }   // the picture itself goes with the phone's own cleaning: it may still be on its way to the screen

    // ---------- sounds
    public void play(String n, double v) { snd.play(n, (float) v); }
    public void loop(String n, double v) { snd.loop(n, (float) v); }
    public void still() { snd.still(); }
    static final class Sounds {
        final Context a; SoundPool pool; final HashMap<String, Integer> ids = new HashMap<>(); final HashMap<Integer, Float> waiting = new HashMap<>(); final HashMap<String, MediaPlayer> loops = new HashMap<>(); final HashMap<String, Float> vols = new HashMap<>();
        Sounds(Context a) {
            this.a = a; pool = new SoundPool.Builder().setMaxStreams(8).setAudioAttributes(new AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_GAME).setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION).build()).build();
            pool.setOnLoadCompleteListener(new SoundPool.OnLoadCompleteListener() { public void onLoadComplete(SoundPool p, int id, int st) { Float v = waiting.remove(id); if (v != null && st == 0) p.play(id, v, v, 1, 0, 1); } });
        }
        void play(String n, float v) {
            try { v = Math.max(0, Math.min(1, v)); Integer id = ids.get(n); if (id == null) { AssetFileDescriptor f = a.getAssets().openFd(DIR + "snd/" + n + ".wav"); id = pool.load(f, 1); f.close(); ids.put(n, id); waiting.put(id, v); } else if (waiting.containsKey(id)) waiting.put(id, v); else pool.play(id, v, v, 1, 0, 1); } catch (Throwable t) {}
        }
        void loop(String n, float v) {
            try { v = Math.max(0, Math.min(1, v)); MediaPlayer m = loops.get(n); if (m == null) { if (v <= 0) return; AssetFileDescriptor f; try { f = a.getAssets().openFd(DIR + "snd/" + n + ".wav"); } catch (Throwable t) { f = a.getAssets().openFd(DIR + "snd/" + n + ".mp3"); }
                    m = new MediaPlayer(); m.setAudioAttributes(new AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_GAME).build()); m.setDataSource(f.getFileDescriptor(), f.getStartOffset(), f.getLength()); f.close(); m.setLooping(true); m.setVolume(v, v); m.prepare(); m.start(); loops.put(n, m); vols.put(n, v); return; }
                if (v <= 0) { loops.remove(n); m.release(); return; } Float o = vols.get(n); if (o == null || Math.abs(o - v) > .03f) { m.setVolume(v, v); vols.put(n, v); } } catch (Throwable t) {}
        }
        void still() { for (MediaPlayer m : loops.values()) try { m.release(); } catch (Throwable t) {} loops.clear(); }
        void sleep() { for (MediaPlayer m : loops.values()) try { m.pause(); } catch (Throwable t) {} pool.autoPause(); }
        void wake() { for (MediaPlayer m : loops.values()) try { m.start(); } catch (Throwable t) {} }
        void close() { still(); pool.release(); }
    }

    // ---------- what is kept, and the words
    static SharedPreferences kept(Context c) { return c.getSharedPreferences("play", Context.MODE_PRIVATE); }
    public String get(String k) { return kept(act).getString(k, ""); }
    public void set(String k, String v) { kept(act).edit().putString(k, v == null ? "" : v).apply(); }
    static JSONObject words; static String wordsOf = "";
    static String word(String s) { String l = K.lang(); if (l.equals("en")) return s; if (words == null || !wordsOf.equals(l)) { wordsOf = l; try { words = new JSONObject(read("lang/" + l + ".json")); } catch (Throwable t) { words = new JSONObject(); } } String w = words.optString(s, ""); return w.isEmpty() ? T.t(s) : w; }
    public String tr(String s) { return word(s); }
    public String lang() { return K.lang(); }
    static String read(String n) { try (InputStream in = K.asset(K.app, DIR + n)) { ByteArrayOutputStream b = new ByteArrayOutputStream(); byte[] buf = new byte[32768]; int r; while ((r = in.read(buf)) > 0) b.write(buf, 0, r); return b.toString("UTF-8"); } catch (Throwable t) { return ""; } }
    public String data(String n) { String s = read("data/" + n + "-" + K.lang() + ".json"); if (s.isEmpty()) s = read("data/" + n + ".json"); return s.isEmpty() ? read("data/" + n) : s; }
    static final String[] BOOKS = ("GEN Genesis|EXO Exodus|LEV Leviticus|NUM Numbers|DEU Deuteronomy|JOS Joshua|JDG Judges|RUT Ruth|1SA 1 Samuel|2SA 2 Samuel|1KI 1 Kings|2KI 2 Kings|1CH 1 Chronicles|2CH 2 Chronicles|EZR Ezra|NEH Nehemiah|EST Esther|JOB Job|PSA Psalms|PSA Psalm|PRO Proverbs|ECC Ecclesiastes|SNG Song of Solomon|ISA Isaiah|JER Jeremiah|LAM Lamentations|EZK Ezekiel|DAN Daniel|HOS Hosea|JOL Joel|AMO Amos|OBA Obadiah|JON Jonah|MIC Micah|NAM Nahum|HAB Habakkuk|ZEP Zephaniah|HAG Haggai|ZEC Zechariah|MAL Malachi|"
        + "MAT Matthew|MRK Mark|LUK Luke|JHN John|ACT Acts|ROM Romans|1CO 1 Corinthians|2CO 2 Corinthians|GAL Galatians|EPH Ephesians|PHP Philippians|COL Colossians|1TH 1 Thessalonians|2TH 2 Thessalonians|1TI 1 Timothy|2TI 2 Timothy|TIT Titus|PHM Philemon|HEB Hebrews|JAS James|1PE 1 Peter|2PE 2 Peter|1JN 1 John|2JN 2 John|3JN 3 John|JUD Jude|REV Revelation").split("\\|");
    /** from the Bible being read, in its own numbers */
    public String verse(String book, int ch, int a, int b) {
        try {
            String code = null; for (String x : BOOKS) if (x.substring(4).equals(book)) code = x.substring(0, 3); if (code == null) return "";
            for (String tr : new String[]{K.get("tr", ""), K.defaultBible(K.lang())}) {
                if (tr.isEmpty() || K.lang().equals("en") && !tr.startsWith("eng")) continue;
                int[] n1 = Commentary.map(Commentary.scheme(tr), code, ch, a), n2 = Commentary.map(Commentary.scheme(tr), code, ch, Math.max(a, b)); StringBuilder s = new StringBuilder(); String bk = Db.get().findBook(tr, code); if (bk == null) continue;
                for (Object[] r : Db.get().passage(tr, bk, n1[0], n1[1], n1[0], n2[0] == n1[0] ? Math.max(n2[1], n1[1]) : n1[1])) { if (s.length() > 0) s.append(' '); s.append(K.bare(K.strip((String) r[2]))); }
                if (s.length() > 0) return s.toString().replace("¶", "").replace("[", "").replace("]", "").trim();
            }
        } catch (Throwable t) {}
        return "";
    }

    // ---------- the phone around the games
    public void exit() { post(new Runnable() { public void run() { host.over(); } }); }
    public void playing(boolean on) { host.playing(on); }
    public void share(String s) { try { act.startActivity(Intent.createChooser(new Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, s), null)); } catch (Throwable t) { K.copy(s); } }
    public void http(final String url, final String body, final kg.Answer done) {
        K.bg(new K.Work<Object[]>() { public Object[] run() throws Exception {
            java.net.HttpURLConnection h = (java.net.HttpURLConnection) new java.net.URL(Net.site() + url).openConnection(); h.setConnectTimeout(15000); h.setReadTimeout(20000); h.setUseCaches(false); h.setRequestProperty("User-Agent", "BibleCornerApp/" + Main.VER + " (Android)");
            if (body != null && !body.isEmpty()) { h.setDoOutput(true); h.setRequestMethod("POST"); h.setRequestProperty("Content-Type", "application/x-www-form-urlencoded; charset=UTF-8"); java.io.OutputStream o = h.getOutputStream(); o.write(body.getBytes("UTF-8")); o.close(); }
            int st = h.getResponseCode(); InputStream in = st >= 400 ? h.getErrorStream() : h.getInputStream(); ByteArrayOutputStream b = new ByteArrayOutputStream(); if (in != null) { byte[] buf = new byte[16384]; int n; while ((n = in.read(buf)) > 0) b.write(buf, 0, n); in.close(); } return new Object[]{st, b.toString("UTF-8")};
        } }, new K.Done<Object[]>() { public void done(Object[] r, Throwable e) { if (app == null) return; done.got(r == null ? 0 : (Integer) r[0], r == null ? "" : (String) r[1]); invalidate(); } });
    }
    public void job(final kg.Job j) { new Thread(null, new Runnable() { public void run() { j.run(); } }, "play", 4L << 20).start(); }
    public void write(String title, String was, int most, boolean multi, final kg.Answer done) {
        final EditText e = new EditText(act); e.setText(was); e.setSelection(e.length()); e.setFilters(new InputFilter[]{new InputFilter.LengthFilter(most)}); e.setInputType(InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_FLAG_CAP_SENTENCES | (multi ? InputType.TYPE_TEXT_FLAG_MULTI_LINE : 0)); if (multi) { e.setMinLines(4); e.setGravity(android.view.Gravity.TOP | android.view.Gravity.START); }
        LinearLayout f = new LinearLayout(act); f.setPaddingRelative(K.dp(20), K.dp(8), K.dp(20), 0); f.addView(e, new LinearLayout.LayoutParams(-1, -2));
        AlertDialog q = new Ask(act).setTitle(title).setView(f).setPositiveButton(T.t("Save"), new DialogInterface.OnClickListener() { public void onClick(DialogInterface x, int w) { if (app != null) { done.got(1, e.getText().toString()); invalidate(); } } }).setNegativeButton(T.t("Cancel"), null).create();
        if (q.getWindow() != null) q.getWindow().setSoftInputMode(WindowManager.LayoutParams.SOFT_INPUT_STATE_ALWAYS_VISIBLE); q.show(); e.requestFocus();
    }
    public String call(String what, String arg) {
        try {
            switch (what) {
                case "dark": return K.dark() ? "1" : "";
                case "textsize": return "" + Math.min(1.6f, act.getResources().getConfiguration().fontScale * (T.rtl() ? 1.12f : 1f));
                case "days": { String[] a = arg.split("\\|"); return Pack.daysJson(K.lang(), a[0], Integer.parseInt(a[1])); }
                case "date": return date(arg);
                case "buzz": { android.os.Vibrator v = (android.os.Vibrator) act.getSystemService(Context.VIBRATOR_SERVICE); if (v != null) v.vibrate(Long.parseLong(arg)); return ""; }
                case "ref": { String[] a = arg.split("[ :]"); String[] v = a[2].split("-"); Intent i = new Intent(act, Main.class).setAction(Intent.ACTION_VIEW).setData(Uri.parse(Net.site() + "/read/#/p/" + (K.get("tr", "").isEmpty() ? K.defaultBible(K.lang()) : K.get("tr", "")) + "/" + a[0] + "/" + a[1] + "/" + v[0])); act.startActivity(i); return ""; }
                case "page": host.page(arg); return "";
                case "web": act.startActivity(new Intent(Intent.ACTION_VIEW, Uri.parse(arg))); return "";
                case "print": Paper.print(act, new JSONObject(arg)); return "";
                case "join": { String j = join; join = ""; return j; }
            }
        } catch (Throwable t) {}
        return "";
    }
    String join = "";
    static String date(String arg) throws Exception {
        String[] a = arg.split("\\|"); java.util.Date x = new java.text.SimpleDateFormat("yyyy-MM-dd", java.util.Locale.US).parse(a[0]); java.util.Locale l = T.locale();
        String sk = a[1].equals("short") ? "EEEdMMM" : a[1].equals("dm") ? "dMMMM" : a[1].equals("dmy") ? "dMMMyyyy" : a[1].equals("weekday") ? "EEEE" : a[1].equals("month") ? "LLLL" : "EEEEdMMMM";
        return new java.text.SimpleDateFormat(android.text.format.DateFormat.getBestDateTimePattern(l, sk), l).format(x);
    }
}
