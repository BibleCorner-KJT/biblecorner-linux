/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.Paint;
import android.graphics.Path;
import android.graphics.RectF;
import android.util.LruCache;
import android.view.GestureDetector;
import android.view.MotionEvent;
import android.view.ScaleGestureDetector;
import android.view.View;

import java.io.File;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

/** 4.2 · a small map of OpenStreetMap's tiles (or satellite photos), for Churches near me: drag, pinch, double-tap,
    the churches as dots (coloured by jurisdiction), clusters with their number, a pin, "you are here" and a route.
    The tiles seen are kept on the phone for a while. */
final class TileMap extends View {
    interface Listener { void tapped(double lat, double lon, Mark hit); void moved(); }
    static final class Mark { double lat, lon; String id, label; int color; Mark(double a, double b, String i, int c, String l) { lat = a; lon = b; id = i; color = c; label = l; } }

    static final int TILE = 256;
    static final String OSM = "https://tile.openstreetmap.org/%d/%d/%d.png";
    static final String SAT = "https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/%d/%d/%d";
    static final String SAT_NAMES = "https://server.arcgisonline.com/ArcGIS/rest/services/Reference/World_Boundaries_and_Places/MapServer/tile/%d/%d/%d";
    static final LruCache<String, Bitmap> cache = new LruCache<String, Bitmap>(24 * 1024 * 1024) { protected int sizeOf(String k, Bitmap b) { return b.getByteCount(); } };
    static final Set<String> loading = new HashSet<>();

    double lat = 30, lon = 10; float zoom = 2;   // zoom may be fractional while pinching
    boolean sat;
    final List<Mark> marks = new ArrayList<>();
    final List<double[]> bubbles = new ArrayList<>();   // [lat, lon, count]
    final List<double[]> route = new ArrayList<>();
    String selected; double[] here, pin; boolean worldNeeded;
    Listener listener;
    final Paint p = new Paint(Paint.ANTI_ALIAS_FLAG), tp = new Paint(Paint.ANTI_ALIAS_FLAG | Paint.FILTER_BITMAP_FLAG);
    final GestureDetector gd; final ScaleGestureDetector sg;
    final float dens;

    TileMap(Context c) {
        super(c);
        dens = c.getResources().getDisplayMetrics().density;
        sat = K.get("ch_layer", "map").equals("sat");
        gd = new GestureDetector(c, new GestureDetector.SimpleOnGestureListener() {
            public boolean onDown(MotionEvent e) { return true; }
            public boolean onScroll(MotionEvent a, MotionEvent b, float dx, float dy) { pan(dx, dy); return true; }
            public boolean onDoubleTap(MotionEvent e) { zoomAt(e.getX(), e.getY(), 1); return true; }
            public boolean onSingleTapConfirmed(MotionEvent e) { tap(e.getX(), e.getY()); return true; }
        });
        sg = new ScaleGestureDetector(c, new ScaleGestureDetector.SimpleOnScaleGestureListener() {
            public boolean onScale(ScaleGestureDetector d) { zoomAt(d.getFocusX(), d.getFocusY(), (float) (Math.log(d.getScaleFactor()) / Math.log(2))); return true; }
            public void onScaleEnd(ScaleGestureDetector d) { settle(); }
        });
    }

    // ---------- the projection (Web Mercator, in pixels at the zoom) ----------
    static double worldPx(double z) { return TILE * Math.pow(2, z); }
    double px(double lo) { return (lo + 180) / 360 * worldPx(zoom); }
    double py(double la) { double s = Math.sin(Math.toRadians(Math.max(-85, Math.min(85, la)))); return (0.5 - Math.log((1 + s) / (1 - s)) / (4 * Math.PI)) * worldPx(zoom); }
    double lonOf(double x) { return x / worldPx(zoom) * 360 - 180; }
    double latOf(double y) { double n = Math.PI - 2 * Math.PI * y / worldPx(zoom); return Math.toDegrees(Math.atan(Math.sinh(n))); }

    float sx(double lo) { return (float) (px(lo) - px(lon) + getWidth() / 2.0); }
    float sy(double la) { return (float) (py(la) - py(lat) + getHeight() / 2.0); }

    void pan(float dx, float dy) {
        double cx = px(lon) + dx, cy = py(lat) + dy, w = worldPx(zoom);
        cx = ((cx % w) + w) % w; cy = Math.max(0, Math.min(w, cy));
        lon = lonOf(cx); lat = latOf(cy); invalidate(); moved();
    }

    void zoomAt(float fx, float fy, float dz) {
        double flon = lonOf(px(lon) + fx - getWidth() / 2.0), flat = latOf(py(lat) + fy - getHeight() / 2.0);
        zoom = Math.max(1.5f, Math.min(19, zoom + dz));
        double nx = px(flon) - (fx - getWidth() / 2.0), ny = py(flat) - (fy - getHeight() / 2.0);
        lon = lonOf(nx); lat = latOf(ny); invalidate();
        if (dz == 1 || dz == -1) settle();
    }

    void settle() { moved(); }
    long movedAt;
    void moved() { if (listener == null) return; final long t = System.currentTimeMillis(); movedAt = t; postDelayed(new Runnable() { public void run() { if (movedAt == t) listener.moved(); } }, 450); }

    void center(double la, double lo, float z) { lat = la; lon = lo; if (z > 0) zoom = z; invalidate(); moved(); }

    /** the view that shows all these places (at most maxz) */
    void fit(List<double[]> pts, float maxz) {
        if (pts.isEmpty() || getWidth() == 0) { if (!pts.isEmpty()) center(pts.get(0)[0], pts.get(0)[1], Math.min(maxz, 12)); return; }
        double s = 90, n = -90, w = 180, e = -180;
        for (double[] q : pts) { s = Math.min(s, q[0]); n = Math.max(n, q[0]); w = Math.min(w, q[1]); e = Math.max(e, q[1]); }
        float z = maxz;
        while (z > 2) { zoom = z; double dx = Math.abs(px(e) - px(w)), dy = Math.abs(py(s) - py(n)); if (dx < getWidth() * 0.8 && dy < getHeight() * 0.8) break; z -= 0.5f; }
        center((s + n) / 2, (w + e) / 2, z);
    }

    double[] bounds() { return new double[]{latOf(py(lat) + getHeight() / 2.0), lonOf(px(lon) - getWidth() / 2.0), latOf(py(lat) - getHeight() / 2.0), lonOf(px(lon) + getWidth() / 2.0)}; }

    void setSat(boolean on) { sat = on; K.put("ch_layer", on ? "sat" : "map"); invalidate(); }

    void tap(float x, float y) {
        Mark hit = null; float best = 22 * dens;
        for (Mark m : marks) { float d = (float) Math.hypot(sx(m.lon) - x, sy(m.lat) - y); if (d < best) { best = d; hit = m; } }
        if (hit == null) for (double[] b : bubbles) { if (Math.hypot(sx(b[1]) - x, sy(b[0]) - y) < 24 * dens) { center(b[0], b[1], Math.min(19, zoom + 2)); return; } }
        if (listener != null) listener.tapped(latOf(py(lat) + y - getHeight() / 2.0), lonOf(px(lon) + x - getWidth() / 2.0), hit);
    }

    @Override public boolean onTouchEvent(MotionEvent e) {
        getParent().requestDisallowInterceptTouchEvent(true);
        sg.onTouchEvent(e); if (!sg.isInProgress()) gd.onTouchEvent(e);
        if (e.getActionMasked() == MotionEvent.ACTION_UP) { performClick(); moved(); }
        return true;
    }
    @Override public boolean performClick() { return super.performClick(); }

    // ---------- tiles ----------
    Bitmap tile(final String url, final String key) {
        Bitmap b = cache.get(key);
        if (b != null) return b;
        synchronized (loading) { if (loading.contains(key)) return null; loading.add(key); }
        K.bg.execute(new Runnable() { public void run() {
            Bitmap got = null;
            try {
                File f = Db.get().file("tiles/" + key + ".img");
                if (f.exists() && System.currentTimeMillis() - f.lastModified() < 30L * 86400000L) got = BitmapFactory.decodeFile(f.getPath());
                if (got == null && Net.online()) {
                    byte[] d = Net.get(url, null, 30000, true);
                    got = BitmapFactory.decodeByteArray(d, 0, d.length);
                    if (got != null) Db.get().writeFile("tiles/" + key + ".img", d);
                } else if (got == null && f.exists()) got = BitmapFactory.decodeFile(f.getPath());
            } catch (Throwable t) {}
            if (got != null) cache.put(key, got);
            synchronized (loading) { loading.remove(key); }
            if (got != null) postInvalidate();
        } });
        return null;
    }

    // ---------- 4.7: without the internet, the world inside the app (land and today's borders, as on the website's maps) ----------
    static Path land, borders; static boolean worldTried;

    static synchronized void loadWorld() {
        if (worldTried) return; worldTried = true;
        try {
            String t = Db.get().readText("maps/world.json"); if (t == null) t = Pack.text("data/maps/world.json"); if (t == null) return;
            org.json.JSONObject w = new org.json.JSONObject(t);
            land = path(w.optString("land")); borders = path(w.optString("borders"));
        } catch (Throwable e) {}
    }

    /** the website's path (x = (lon+10)·100·cos30°, y = (46−lat)·100) → this map's world pixels at zoom 0 */
    static Path path(String d) {
        Path p = new Path(); double x = 0, y = 0, sx = 0, sy = 0; char cmd = 'M';
        java.util.regex.Matcher m = java.util.regex.Pattern.compile("([MmLlZz])|(-?\\d+(?:\\.\\d+)?)").matcher(d);
        Double first = null;
        while (m.find()) {
            if (m.group(1) != null) { cmd = m.group(1).charAt(0); if (cmd == 'Z' || cmd == 'z') { p.close(); x = sx; y = sy; } continue; }
            double v = Double.parseDouble(m.group(2));
            if (first == null) { first = v; continue; }
            double a = first, b = v; first = null;
            if (cmd == 'm' || cmd == 'l') { x += a; y += b; } else { x = a; y = b; }
            double lon = x / 86.60254037844387 - 10, lat = 46 - y / 100.0;
            float X = (float) ((lon + 180) / 360 * TILE), Y; double si = Math.sin(Math.toRadians(Math.max(-85, Math.min(85, lat))));
            Y = (float) ((0.5 - Math.log((1 + si) / (1 - si)) / (4 * Math.PI)) * TILE);
            if (cmd == 'M' || cmd == 'm') { p.moveTo(X, Y); sx = x; sy = y; cmd = cmd == 'M' ? 'L' : 'l'; } else p.lineTo(X, Y);
        }
        return p;
    }

    void drawWorld(Canvas c) {
        loadWorld(); if (land == null) return;
        double s = Math.pow(2, zoom), cx = (lon + 180) / 360 * TILE, si = Math.sin(Math.toRadians(Math.max(-85, Math.min(85, lat))));
        double cy = (0.5 - Math.log((1 + si) / (1 - si)) / (4 * Math.PI)) * TILE;
        c.save(); c.translate((float) (getWidth() / 2.0 - cx * s), (float) (getHeight() / 2.0 - cy * s)); c.scale((float) s, (float) s);
        p.setStyle(Paint.Style.FILL); p.setColor(K.dark() ? 0xff2e3530 : 0xfff2efe6); c.drawPath(land, p);
        if (borders != null) { p.setStyle(Paint.Style.STROKE); p.setStrokeWidth((float) (1.2 * dens / s)); p.setColor(K.dark() ? 0xff5a6058 : 0xffb9ad9a); c.drawPath(borders, p); }
        c.restore();
    }

    @Override protected void onDraw(Canvas c) {
        c.drawColor(K.dark() ? 0xff1d2226 : 0xffe8e4dc);
        boolean drew = false;
        if (!Net.online() || worldNeeded) { c.drawColor(K.dark() ? 0xff16202a : 0xffcfe3ee); drawWorld(c); drew = true; }
        worldNeeded = false;
        int z = Math.max(1, Math.min(19, Math.round(zoom)));
        double scale = Math.pow(2, zoom - z), n = Math.pow(2, z);
        double cx = (lon + 180) / 360 * TILE * n, s = Math.sin(Math.toRadians(Math.max(-85, Math.min(85, lat)))), cy = (0.5 - Math.log((1 + s) / (1 - s)) / (4 * Math.PI)) * TILE * n;
        double x0 = cx - getWidth() / 2.0 / scale, y0 = cy - getHeight() / 2.0 / scale;
        int tx0 = (int) Math.floor(x0 / TILE), ty0 = (int) Math.floor(y0 / TILE), tx1 = (int) Math.floor((x0 + getWidth() / scale) / TILE), ty1 = (int) Math.floor((y0 + getHeight() / scale) / TILE);
        RectF r = new RectF();
        for (int layer = 0; layer < (sat ? 2 : 1); layer++) for (int ty = ty0; ty <= ty1; ty++) {
            if (ty < 0 || ty >= n) continue;
            for (int tx = tx0; tx <= tx1; tx++) {
                int wx = (int) (((tx % n) + n) % n);
                String tmpl = sat ? (layer == 0 ? SAT : SAT_NAMES) : OSM;
                String url = sat ? String.format(tmpl, z, ty, wx) : String.format(tmpl, z, wx, ty);
                Bitmap b = tile(url, (sat ? (layer == 0 ? "s" : "n") : "o") + "/" + z + "/" + wx + "/" + ty);
                float left = (float) ((tx * TILE - x0) * scale), top = (float) ((ty * TILE - y0) * scale);
                r.set(left, top, left + (float) (TILE * scale) + 0.5f, top + (float) (TILE * scale) + 0.5f);
                if (b != null) c.drawBitmap(b, null, r, tp);
                else if (layer == 0) worldNeeded = true;   // the next drawing shows the world under the missing tiles
            }
        }
        if (worldNeeded && !drew) postInvalidate();   // once: the world under the tiles that are still coming
        // the route
        if (route.size() > 1) {
            Path path = new Path(); boolean first = true;
            for (double[] q : route) { if (first) path.moveTo(sx(q[1]), sy(q[0])); else path.lineTo(sx(q[1]), sy(q[0])); first = false; }
            p.setStyle(Paint.Style.STROKE); p.setStrokeWidth(6 * dens); p.setColor(0xcc1e5aa8); p.setStrokeCap(Paint.Cap.ROUND); p.setStrokeJoin(Paint.Join.ROUND); c.drawPath(path, p);
        }
        // clusters
        p.setStyle(Paint.Style.FILL); p.setTextAlign(Paint.Align.CENTER);
        for (double[] b : bubbles) {
            float x = sx(b[1]), y = sy(b[0]), rad = (float) (14 + Math.min(16, Math.log10(Math.max(1, b[2])) * 7)) * dens;
            p.setColor(0xdd7a1f78); c.drawCircle(x, y, rad, p);
            p.setColor(Color.WHITE); p.setTextSize(12 * dens); p.setFakeBoldText(true); c.drawText(b[2] >= 1000 ? String.format("%.1fk", b[2] / 1000) : "" + (int) b[2], x, y + 4 * dens, p);
        }
        // the churches
        for (Mark m : marks) {
            float x = sx(m.lon), y = sy(m.lat); boolean sel = m.id != null && m.id.equals(selected);
            if (x < -30 || y < -30 || x > getWidth() + 30 || y > getHeight() + 30) continue;
            float rad = (sel ? 11 : 7.5f) * dens;
            p.setStyle(Paint.Style.FILL); p.setColor(Color.WHITE); c.drawCircle(x, y, rad + 2 * dens, p);
            p.setColor(m.color); c.drawCircle(x, y, rad, p);
            if (sel && m.label != null) {
                p.setTextSize(13 * dens); p.setFakeBoldText(true); float w = p.measureText(m.label);
                p.setColor(0xee221a26); c.drawRoundRect(new RectF(x - w / 2 - 8 * dens, y - rad - 30 * dens, x + w / 2 + 8 * dens, y - rad - 6 * dens), 8 * dens, 8 * dens, p);
                p.setColor(Color.WHITE); c.drawText(Hant.z(m.label), x, y - rad - 13 * dens, p);
            }
        }
        if (here != null) { float x = sx(here[1]), y = sy(here[0]); p.setColor(0x331e88e5); c.drawCircle(x, y, 20 * dens, p); p.setColor(Color.WHITE); c.drawCircle(x, y, 8 * dens, p); p.setColor(0xff1e88e5); c.drawCircle(x, y, 6 * dens, p); }
        if (pin != null) {
            float x = sx(pin[1]), y = sy(pin[0]); p.setTextAlign(Paint.Align.CENTER); p.setTextSize(30 * dens); p.setColor(Color.BLACK); c.drawText("⛪", x, y, p);
            p.setColor(0xffb3261e); c.drawCircle(x, y, 3 * dens, p);
        }
        // the credit the tiles need
        p.setTextAlign(Paint.Align.RIGHT); p.setTextSize(10 * dens); p.setFakeBoldText(false);
        String credit = sat ? "Satellite: Esri, Maxar, Earthstar Geographics" : "© OpenStreetMap contributors";
        float w = p.measureText(credit); p.setColor(0xccffffff); c.drawRect(getWidth() - w - 10 * dens, getHeight() - 16 * dens, getWidth(), getHeight(), p);
        p.setColor(0xff333333); c.drawText(credit, getWidth() - 5 * dens, getHeight() - 4 * dens, p);
    }
}
