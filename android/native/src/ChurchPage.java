/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.Manifest;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.graphics.BitmapFactory;
import android.location.Location;
import android.location.LocationListener;
import android.location.LocationManager;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.text.TextUtils;
import android.view.Gravity;
import android.view.KeyEvent;
import android.view.View;
import android.view.inputmethod.EditorInfo;
import android.widget.Button;
import android.widget.EditText;
import android.widget.FrameLayout;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.File;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;

/** 4.2 · Churches near me, made by the app: the website's directory of Orthodox churches and monasteries
    (from OpenStreetMap, checked on the website), searched by town, postcode or name, or near where you are,
    listed by distance and shown on a map; My churches and Recently viewed; directions; a photo; add a church,
    or correct one ("Error? Fix it here"), sent to the website. The town you type is looked up through the website;
    where you are is asked only when you press Near me, and it stays on the phone. */
final class ChurchPage implements Main.Page {
    final Main m;
    final LinearLayout root, list, favBox, recentBox;
    final TileMap map;
    final EditText entry;
    final TextView status;
    List<JSONObject> found = new ArrayList<>();
    double[] center, here; String label = "", openId;
    JSONArray cells = new JSONArray();
    static final int DETAIL = 9, MAXLIST = 80;
    static final String[] KINDS = {"church", "cathedral", "monastery", "chapel", "mission"};
    static final String[] KIND_NAMES = {"Church", "Cathedral", "Monastery", "Chapel", "Mission"};
    static final String[] KIND_ICON = {"⛪", "⛪", "☦", "✝", "✝"};
    static final Map<String, String> JURS = new java.util.LinkedHashMap<>();
    static final Map<String, Integer> JUR_COL = new HashMap<>();
    static {
        String[] j = {"greek", "Greek Orthodox", "#1e5aa8", "antiochian", "Antiochian Orthodox", "#8e2438", "oca", "Orthodox Church in America (OCA)", "#2e7d6b",
            "russian", "Russian Orthodox (ROCOR or Moscow)", "#b5442c", "serbian", "Serbian Orthodox", "#a8326e", "romanian", "Romanian Orthodox", "#c9a227",
            "bulgarian", "Bulgarian Orthodox", "#3c8a3c", "ukrainian", "Ukrainian Orthodox", "#2b6ab0", "carpatho", "Carpatho-Russian Orthodox (ACROD)", "#6b4c9a",
            "georgian", "Georgian Orthodox", "#9a3c3c", "albanian", "Albanian Orthodox", "#b03030", "jerusalem", "Patriarchate of Jerusalem", "#7a1f78",
            "alexandria", "Patriarchate of Alexandria", "#1f6f78", "constantinople", "Ecumenical Patriarchate of Constantinople", "#6d4c2f", "cyprus", "Church of Cyprus", "#d08a1f",
            "polish", "Polish Orthodox", "#c03c5c", "czech", "Orthodox Church of the Czech Lands and Slovakia", "#4c6b9a",
            "rus-africa", "Russian Orthodox, Exarchate of Africa", "#8a6a3a", "other", "Orthodox (jurisdiction not given)", "#555555"};
        for (int i = 0; i < j.length; i += 3) { JURS.put(j[i], j[i + 1]); JUR_COL.put(j[i], 0xff000000 | Integer.parseInt(j[i + 2].substring(1), 16)); }
    }
    static final String RUS_AFRICA = "The Exarchate of Africa was set up by the Moscow Patriarchate in 2021. The Patriarchate of Alexandria, to which the Orthodox Church in Africa belongs, does not recognise it.";

    ChurchPage(final Main m) {
        this.m = m;
        root = new LinearLayout(m); root.setOrientation(LinearLayout.VERTICAL); root.setBackgroundColor(K.bg());
        root.addView(m.bar(m.barTitle(T.t("Churches near me")),
            m.barButton("ic_plus", T.t("Add a church"), new View.OnClickListener() { public void onClick(View v) { ChurchForm.open(m, ChurchPage.this, null); } })));
        LinearLayout sr = new LinearLayout(m); sr.setGravity(Gravity.CENTER_VERTICAL); sr.setPaddingRelative(K.dp(8), K.dp(6), K.dp(8), K.dp(4));
        entry = new EditText(m); entry.setHint(T.t("Town, postcode or church name")); entry.setSingleLine(true); entry.setTextColor(K.fg()); entry.setImeOptions(EditorInfo.IME_ACTION_SEARCH);
        entry.setOnEditorActionListener(new TextView.OnEditorActionListener() { public boolean onEditorAction(TextView v, int a, KeyEvent e) { search(); return true; } });
        sr.addView(entry, new LinearLayout.LayoutParams(0, -2, 1));
        sr.addView(K.pill(m, "🔎", false, new View.OnClickListener() { public void onClick(View v) { search(); } }));
        sr.addView(K.pill(m, T.t("📍 Near me"), true, new View.OnClickListener() { public void onClick(View v) { nearMe(); } }));
        root.addView(sr);
        FrameLayout mf = new FrameLayout(m);
        map = new TileMap(m);
        mf.addView(map, new FrameLayout.LayoutParams(-1, -1));
        LinearLayout zoom = new LinearLayout(m); zoom.setOrientation(LinearLayout.VERTICAL);
        for (final String[] z : new String[][]{{"+", "1"}, {"−", "-1"}}) {
            TextView b = K.text(m, z[0], 22, K.fg(), true); b.setGravity(Gravity.CENTER); b.setBackground(K.round(K.card(), 8)); b.setElevation(K.dp(3));
            b.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { map.zoomAt(map.getWidth() / 2f, map.getHeight() / 2f, Integer.parseInt(z[1])); } });
            LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(K.dp(40), K.dp(40)); K.margins(lp, 0, 0, 0, K.dp(6)); zoom.addView(b, lp);
        }
        FrameLayout.LayoutParams zl = new FrameLayout.LayoutParams(-2, -2, Gravity.TOP | Gravity.END); K.margins(zl, 0, K.dp(8), K.dp(8), 0); mf.addView(zoom, zl);
        final TextView layer = K.text(m, "", 13, K.fg(), true); layer.setPaddingRelative(K.dp(10), K.dp(6), K.dp(10), K.dp(6)); layer.setBackground(K.round(K.card(), 16)); layer.setElevation(K.dp(3));
        layer.setText(map.sat ? T.t("🗺 Map") : T.t("🛰 Satellite"));
        layer.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { map.setSat(!map.sat); layer.setText(map.sat ? T.t("🗺 Map") : T.t("🛰 Satellite")); } });
        FrameLayout.LayoutParams ll = new FrameLayout.LayoutParams(-2, -2, Gravity.TOP | Gravity.START); K.margins(ll, K.dp(8), K.dp(8), 0, 0); mf.addView(layer, ll);
        int h = m.getResources().getDisplayMetrics().heightPixels;
        root.addView(mf, new LinearLayout.LayoutParams(-1, Math.max(K.dp(220), h * 38 / 100)));
        status = K.text(m, "", 13.5f, K.dim(), false); status.setPaddingRelative(K.dp(12), K.dp(6), K.dp(12), K.dp(4));
        root.addView(status);
        LinearLayout inner = new LinearLayout(m); inner.setOrientation(LinearLayout.VERTICAL); inner.setPaddingRelative(0, 0, 0, K.dp(30));
        favBox = new LinearLayout(m); favBox.setOrientation(LinearLayout.VERTICAL); inner.addView(favBox);
        list = new LinearLayout(m); list.setOrientation(LinearLayout.VERTICAL); inner.addView(list);
        recentBox = new LinearLayout(m); recentBox.setOrientation(LinearLayout.VERTICAL); inner.addView(recentBox);
        ScrollView sv = new ScrollView(m); sv.addView(inner);
        root.addView(sv, new LinearLayout.LayoutParams(-1, 0, 1));
        map.listener = new TileMap.Listener() {
            public void tapped(double lat, double lon, TileMap.Mark hit) { if (hit != null) pick(hit.id); }
            public void moved() { bubbles(); movedMap(); }
        };
    }

    public View view() { return root; }
    public boolean back() { if (openId != null) { openId = null; map.selected = null; map.route.clear(); map.invalidate(); draw(false, null); return true; } return false; }

    boolean loaded;
    public void show() {
        drawFavs(); drawRecent(); favSync();
        if (loaded) return;
        loaded = true;
        loadIndex();
        JSONObject pl = json(K.get("ch_place", "{}"));
        if (pl.has("lat")) { entry.setText(pl.optString("label")); at(pl.optDouble("lat"), pl.optDouble("lon"), pl.optString("label")); }
        else { say(T.t("Type a town, a postcode or a church name, or press Near me.")); map.center(30, 10, 2); }
    }

    static JSONObject json(String s) { try { return new JSONObject(s); } catch (Throwable t) { return new JSONObject(); } }
    void say(String t) { status.setText(T.t(t)); }

    // ---------- a church: [id,name,kind,jur,addr,city,region,postcode,country,lat,lon,web,phone,times,name_en,email,contact,names,pic] ----------
    static JSONObject rowOf(JSONArray r) {
        JSONObject o = new JSONObject();
        try {
            int k = r.optInt(2, 0);
            o.put("id", r.opt(0)).put("name", s(r, 1)).put("kind", k >= 0 && k < KINDS.length ? KINDS[k] : "church").put("jur", s(r, 3).isEmpty() ? "other" : s(r, 3))
             .put("addr", s(r, 4)).put("city", s(r, 5)).put("region", s(r, 6)).put("postcode", s(r, 7)).put("country", s(r, 8))
             .put("lat", r.optDouble(9, 0)).put("lon", r.optDouble(10, 0)).put("web", s(r, 11)).put("phone", s(r, 12)).put("times", s(r, 13)).put("name_en", s(r, 14))
             .put("email", s(r, 15)).put("contact", s(r, 16)).put("names", r.optJSONObject(17) != null ? r.optJSONObject(17) : new JSONObject()).put("pic", r.optBoolean(18) || r.optInt(18) == 1);
        } catch (Throwable t) {}
        return o;
    }
    static String s(JSONArray r, int i) { Object x = r.opt(i); return x == null || x == JSONObject.NULL ? "" : String.valueOf(x); }

    static JSONArray rawOf(JSONObject d) {
        int k = 0; for (int i = 0; i < KINDS.length; i++) if (KINDS[i].equals(d.optString("kind"))) k = i;
        double la = d.optDouble("lat", 0), lo = d.optDouble("lon", 0);
        return new JSONArray().put(d.opt("id")).put(d.optString("name")).put(k).put(d.optString("jur")).put(d.optString("addr")).put(d.optString("city")).put(d.optString("region"))
            .put(d.optString("postcode")).put(d.optString("country")).put(Double.toString(la)).put(Double.toString(lo)).put(d.optString("web")).put(d.optString("phone"))
            .put(d.optString("times")).put(d.optString("name_en")).put(d.optString("email")).put(d.optString("contact")).put(d.optJSONObject("names") != null ? d.optJSONObject("names") : new JSONObject()).put(d.optBoolean("pic") ? 1 : 0);
    }

    static String cid(JSONObject r) { return String.valueOf(r.opt("id")); }
    static int kindIndex(String k) { for (int i = 0; i < KINDS.length; i++) if (KINDS[i].equals(k)) return i; return 0; }

    static String name(JSONObject r) {
        String loc = r.optJSONObject("names") != null ? r.optJSONObject("names").optString(K.lang()) : "";
        if (loc.length() > 0) return loc;
        String n = r.optString("name"), en = r.optString("name_en");
        if (en.length() > 0 && K.lang().equals("en") && !n.matches(".*[A-Za-z].*")) return en;
        return n.length() > 0 ? n : en.length() > 0 ? en : T.t(KIND_NAMES[kindIndex(r.optString("kind"))]);
    }

    static double km(double a, double b, double c, double d) {
        double r = Math.PI / 180, x = Math.pow(Math.sin((c - a) * r / 2), 2) + Math.cos(a * r) * Math.cos(c * r) * Math.pow(Math.sin((d - b) * r / 2), 2);
        return 12742 * Math.asin(Math.sqrt(Math.min(1, x)));
    }
    static String dist(double d) { if (d < 0) return ""; return d < 1 ? Math.round(d * 1000) + " m" : d < 10 ? String.format(java.util.Locale.US, "%.1f km", d) : Math.round(d) + " km"; }

    // ---------- the directory ----------
    String base() {
        JSONObject ch = K.info().optJSONObject("church");
        String b = ch != null ? ch.optString("data") : "";
        return b.length() > 0 ? b : Net.site() + "/wp-content/uploads/kjt-cache/churches/";
    }

    JSONObject index() {
        JSONObject ix = json(Db.get().kv("ch_index") == null ? "{}" : Db.get().kv("ch_index"));
        if (ix.optJSONArray("cells") == null) { String p = Pack.church("index.json"); if (p != null) { ix = json(p); try { ix.put("_t", 0).put("_base", "pack"); } catch (Throwable t) {} } }   // 4.7: the directory inside the app
        if ((ix.optJSONArray("cells") != null && System.currentTimeMillis() - ix.optLong("_t") < 86400000L) || !Net.online()) return ix;
        for (String b : new String[]{base(), "https://biblecorner.com/wp-content/uploads/kjt-cache/churches/"}) {
            try {
                JSONObject j = new JSONObject(new String(Net.get(b + "index.json", null, 40000, true), "UTF-8"));
                j.put("_t", System.currentTimeMillis()).put("_base", b); Db.get().setKv("ch_index", j.toString()); return j;
            } catch (Throwable t) {}
        }
        try {
            JSONObject r = Net.ajax("kjtb_desk", Net.map("op", "church_file", "f", "index"), null);
            JSONObject d = r.optJSONObject("data");
            if (r.optBoolean("success") && d != null && d.optJSONArray("cells") != null) { d.put("_t", System.currentTimeMillis()).put("_base", "ajax"); Db.get().setKv("ch_index", d.toString()); return d; }
        } catch (Throwable t) {}
        return ix;
    }

    JSONArray cell(String key, int ver) {
        JSONObject c = json(Db.get().kv("ch_c_" + key) == null ? "{}" : Db.get().kv("ch_c_" + key));
        if (c.has("c") && c.optInt("v") == ver) return c.optJSONArray("c");
        if (!c.has("c")) { String p = Pack.church("c_" + key + ".json"); if (p != null) { JSONObject pc = json(p); if (pc.optJSONArray("c") != null) { c = new JSONObject(); try { c.put("c", pc.optJSONArray("c")).put("v", -1); } catch (Throwable t) {} } } }   // 4.7: from the pack
        if (!Net.online()) return c.optJSONArray("c") != null ? c.optJSONArray("c") : new JSONArray();
        try {
            String b = json(Db.get().kv("ch_index") == null ? "{}" : Db.get().kv("ch_index")).optString("_base", base());
            JSONObject d = null;
            if (!b.equals("ajax")) try { d = new JSONObject(new String(Net.get(b + "c_" + key + ".json?v=" + ver, null, 40000, true), "UTF-8")); } catch (Throwable t) {}
            if (d == null) { JSONObject r = Net.ajax("kjtb_desk", Net.map("op", "church_file", "f", "c_" + key), null); d = r.optBoolean("success") ? r.optJSONObject("data") : null; }
            if (d == null) throw new Exception("no square");
            JSONArray rows = d.optJSONArray("c") != null ? d.optJSONArray("c") : new JSONArray();
            Db.get().setKv("ch_c_" + key, new JSONObject().put("v", ver).put("c", rows).toString());
            JSONArray kept = json("{\"k\":" + (Db.get().kv("ch_kept") == null ? "[]" : Db.get().kv("ch_kept")) + "}").optJSONArray("k");
            JSONArray nk = new JSONArray(); for (int i = 0; kept != null && i < kept.length(); i++) if (!kept.optString(i).equals(key)) nk.put(kept.optString(i)); nk.put(key);
            while (nk.length() > 200) nk.remove(0);
            Db.get().setKv("ch_kept", nk.toString());
            return rows;
        } catch (Throwable t) { return c.optJSONArray("c") != null ? c.optJSONArray("c") : new JSONArray(); }
    }

    List<JSONObject> around(double lat, double lon, JSONObject ix) {
        Map<String, JSONArray> cs = new HashMap<>(); JSONArray all = ix.optJSONArray("cells");
        for (int i = 0; all != null && i < all.length(); i++) cs.put(all.optJSONArray(i).optString(0), all.optJSONArray(i));
        int a = (int) Math.floor(lat / 2), b = (int) Math.floor(lon / 2);
        List<JSONObject> out = new ArrayList<>();
        for (int ring = 0; ring < 4; ring++) {
            for (int i = a - ring; i <= a + ring; i++) for (int j = b - ring; j <= b + ring; j++) {
                if (Math.max(Math.abs(i - a), Math.abs(j - b)) != ring) continue;
                String k = i + "_" + j; JSONArray c = cs.get(k); if (c == null) continue;
                JSONArray rows = cell(k, c.optInt(4)); for (int x = 0; x < rows.length(); x++) out.add(rowOf(rows.optJSONArray(x)));
            }
            if (out.size() >= 40 && ring >= 1) break;
        }
        for (JSONObject r : out) try { r.put("d", km(lat, lon, r.optDouble("lat"), r.optDouble("lon"))); } catch (Throwable t) {}
        Collections.sort(out, new Comparator<JSONObject>() { public int compare(JSONObject x, JSONObject y) { return Double.compare(x.optDouble("d"), y.optDouble("d")); } });
        return out;
    }

    void loadIndex() {
        K.bg(new K.Work<JSONObject>() { public JSONObject run() { return index(); } }, new K.Done<JSONObject>() { public void done(JSONObject ix, Throwable e) {
            if (ix == null) ix = new JSONObject();
            cells = ix.optJSONArray("cells") != null ? ix.optJSONArray("cells") : new JSONArray();
            if (cells.length() > 0) { if (found.isEmpty()) { int n = ix.optInt("n"); say(T.f("%s Orthodox churches and monasteries in %s countries. Search, press Near me, or zoom in on the map.", String.format(java.util.Locale.US, "%,d", n), ix.optString("countries"))); } }
            else say(T.t("The church directory could not be reached. Check the internet, then try again."));
            bubbles();
        } });
    }

    void bubbles() {
        map.bubbles.clear();
        if (map.zoom >= DETAIL || cells.length() == 0) { map.invalidate(); return; }
        double step = map.zoom <= 3 ? 20 : map.zoom <= 4 ? 10 : map.zoom <= 5 ? 6 : map.zoom <= 6 ? 4 : 2;
        Map<String, double[]> g = new HashMap<>();
        for (int i = 0; i < cells.length(); i++) {
            JSONArray c = cells.optJSONArray(i); int n = c.optInt(1); double la = c.optDouble(2), lo = c.optDouble(3);
            String k = (int) Math.floor(la / step) + "_" + (int) Math.floor(lo / step);
            double[] a = g.get(k); if (a == null) { a = new double[3]; g.put(k, a); } a[0] += n; a[1] += la * n; a[2] += lo * n;
        }
        for (double[] a : g.values()) if (a[0] > 0) map.bubbles.add(new double[]{a[1] / a[0], a[2] / a[0], a[0]});
        map.invalidate();
    }

    long moveSeq;
    void movedMap() {
        if (map.zoom < DETAIL || cells.length() == 0) return;
        final double[] bd = map.bounds(); final double s_ = bd[0], w_ = bd[1], n_ = bd[2], e_ = bd[3];
        final List<JSONArray> keys = new ArrayList<>();
        for (int i = 0; i < cells.length(); i++) { JSONArray c = cells.optJSONArray(i); if (s_ - 2 <= c.optDouble(2) && c.optDouble(2) <= n_ + 2 && w_ - 2 <= c.optDouble(3) && c.optDouble(3) <= e_ + 2) keys.add(c); }
        if (keys.size() > 30) return;
        final double la = map.lat, lo = map.lon; final long seq = ++moveSeq;
        K.bg(new K.Work<List<JSONObject>>() { public List<JSONObject> run() {
            List<JSONObject> inside = new ArrayList<>();
            for (JSONArray c : keys) { JSONArray rows = cell(c.optString(0), c.optInt(4)); for (int i = 0; i < rows.length(); i++) { JSONObject r = rowOf(rows.optJSONArray(i)); if (s_ <= r.optDouble("lat") && r.optDouble("lat") <= n_ && w_ <= r.optDouble("lon") && r.optDouble("lon") <= e_) inside.add(r); } }
            for (JSONObject r : inside) try { r.put("m", km(la, lo, r.optDouble("lat"), r.optDouble("lon"))); r.remove("d"); } catch (Throwable t) {}
            Collections.sort(inside, new Comparator<JSONObject>() { public int compare(JSONObject x, JSONObject y) { return Double.compare(x.optDouble("m"), y.optDouble("m")); } });
            return inside;
        } }, new K.Done<List<JSONObject>>() { public void done(List<JSONObject> inside, Throwable e) {
            if (inside == null || seq != moveSeq) return;
            found = inside; center = null; draw(false, T.t("In this part of the map"));
            if (inside.isEmpty()) say(T.t("No churches in this part of the map. Zoom out to see more."));
        } });
    }

    // ---------- finding ----------
    void search() {
        final String q = entry.getText().toString().trim(); if (q.isEmpty()) return;
        try { ((android.view.inputmethod.InputMethodManager) m.getSystemService(android.content.Context.INPUT_METHOD_SERVICE)).hideSoftInputFromWindow(entry.getWindowToken(), 0); } catch (Throwable t) {}
        say(T.t("Searching…"));
        K.bg(new K.Work<Object[]>() { public Object[] run() throws Exception {
            JSONObject ix = index();
            List<JSONObject> named = new ArrayList<>(); String ql = q.toLowerCase(java.util.Locale.ROOT);
            if (q.length() >= 3) {
                JSONArray kept = json("{\"k\":" + (Db.get().kv("ch_kept") == null ? "[]" : Db.get().kv("ch_kept")) + "}").optJSONArray("k");
                for (int i = 0; kept != null && i < kept.length(); i++) {
                    JSONArray rows = json(Db.get().kv("ch_c_" + kept.optString(i)) == null ? "{}" : Db.get().kv("ch_c_" + kept.optString(i))).optJSONArray("c");
                    for (int j = 0; rows != null && j < rows.length(); j++) { JSONObject r = rowOf(rows.optJSONArray(j)); if (r.optString("name").toLowerCase(java.util.Locale.ROOT).contains(ql) || r.optString("name_en").toLowerCase(java.util.Locale.ROOT).contains(ql)) named.add(r); }
                }
            }
            JSONObject g = new JSONObject();
            if (Net.online()) try { JSONObject r = Net.ajax("kjtb_desk", Net.map("op", "church_geo", "q", q), null); if (r.optBoolean("success") && r.optJSONObject("data") != null) g = r.getJSONObject("data"); } catch (Throwable t) {}
            if (!g.optBoolean("found") && !g.optBoolean("busy") && Net.online()) {
                try {
                    JSONObject ch = K.info().optJSONObject("church"); String u = ch != null && ch.optString("geo").length() > 0 ? ch.optString("geo") : Net.site() + "/wp-json/kjt/v1/church-geocode";
                    JSONObject g2 = new JSONObject(new String(Net.get(u + (u.contains("?") ? "&" : "?") + "q=" + Uri.encode(q), null, 30000, false), "UTF-8"));
                    if (g2.optBoolean("found") || g2.optBoolean("busy")) g = g2;
                } catch (Throwable t) {}
            }
            if (g.optBoolean("found")) return new Object[]{"place", g.optDouble("lat"), g.optDouble("lon"), g.optString("label", q), around(g.optDouble("lat"), g.optDouble("lon"), ix)};
            if (!named.isEmpty()) return new Object[]{"named", named};
            // 4.7: without the website: the town, postcode, region or church name in the whole directory inside the app
            List<JSONObject> town = new ArrayList<>(), byName = new ArrayList<>();
            JSONArray cs = ix.optJSONArray("cells");
            for (int i = 0; cs != null && i < cs.length(); i++) {
                JSONArray rows = cell(cs.optJSONArray(i).optString(0), cs.optJSONArray(i).optInt(4));
                for (int j = 0; j < rows.length(); j++) {
                    JSONArray r = rows.optJSONArray(j); if (r == null) continue;
                    String city = s(r, 5).toLowerCase(java.util.Locale.ROOT), pc = s(r, 7).toLowerCase(java.util.Locale.ROOT).replace(" ", ""), reg = s(r, 6).toLowerCase(java.util.Locale.ROOT);
                    if (city.equals(ql) || (ql.length() >= 3 && pc.startsWith(ql.replace(" ", ""))) || reg.equals(ql)) town.add(rowOf(r));
                    else if (ql.length() >= 3 && (s(r, 1).toLowerCase(java.util.Locale.ROOT).contains(ql) || s(r, 14).toLowerCase(java.util.Locale.ROOT).contains(ql) || city.startsWith(ql))) byName.add(rowOf(r));
                }
            }
            if (!town.isEmpty()) {
                double la = 0, lo = 0; for (JSONObject r : town) { la += r.optDouble("lat"); lo += r.optDouble("lon"); }
                la /= town.size(); lo /= town.size();
                return new Object[]{"place", la, lo, q, around(la, lo, ix)};
            }
            if (!byName.isEmpty()) return new Object[]{"named", byName.size() > 200 ? byName.subList(0, 200) : byName};
            return new Object[]{"none", g.optBoolean("busy")};
        } }, new K.Done<Object[]>() { @SuppressWarnings("unchecked") public void done(Object[] r, Throwable e) {
            if (r == null) { say(T.t("This page needs the internet. Try again when you are connected.")); return; }
            if (r[0].equals("place")) {
                try { K.put("ch_place", new JSONObject().put("lat", r[1]).put("lon", r[2]).put("label", r[3]).toString()); } catch (Throwable t) {}
                found = (List<JSONObject>) r[4]; here = null; map.here = null; center = new double[]{(Double) r[1], (Double) r[2]}; draw(true, (String) r[3]);
            } else if (r[0].equals("named")) { found = (List<JSONObject>) r[1]; center = null; draw(true, q); }
            else say(Boolean.TRUE.equals(r[1]) ? "Too many searches. Wait a minute, then try again." : "No place found by that name. Try a town and its country.");
        } });
    }

    void at(final double lat, final double lon, final String lab) {
        say(T.t("Searching…"));
        K.bg(new K.Work<List<JSONObject>>() { public List<JSONObject> run() { return around(lat, lon, index()); } }, new K.Done<List<JSONObject>>() { public void done(List<JSONObject> r, Throwable e) {
            if (r == null) { say(T.t("This page needs the internet. Try again when you are connected.")); return; }
            found = r; center = new double[]{lat, lon}; draw(true, lab);
        } });
    }

    static final int LOC_ASK = 4207;
    void nearMe() {
        if (Build.VERSION.SDK_INT >= 23 && m.checkSelfPermission(Manifest.permission.ACCESS_COARSE_LOCATION) != PackageManager.PERMISSION_GRANTED) {
            m.requestPermissions(new String[]{Manifest.permission.ACCESS_COARSE_LOCATION, Manifest.permission.ACCESS_FINE_LOCATION}, LOC_ASK); return;
        }
        say(T.t("Finding where you are…"));
        try {
            final LocationManager lm = (LocationManager) m.getSystemService(android.content.Context.LOCATION_SERVICE);
            Location best = null;
            for (String pr : lm.getProviders(true)) { Location l = lm.getLastKnownLocation(pr); if (l != null && (best == null || l.getTime() > best.getTime())) best = l; }
            if (best != null && System.currentTimeMillis() - best.getTime() < 15 * 60000L) { got(best); return; }
            final boolean[] done = {false};
            final LocationListener ll = new LocationListener() {
                public void onLocationChanged(Location l) { if (!done[0]) { done[0] = true; lm.removeUpdates(this); got(l); } }
                public void onStatusChanged(String p, int s, Bundle b) {}
                public void onProviderEnabled(String p) {}
                public void onProviderDisabled(String p) {}
            };
            for (String pr : new String[]{LocationManager.NETWORK_PROVIDER, LocationManager.GPS_PROVIDER}) if (lm.isProviderEnabled(pr)) lm.requestLocationUpdates(pr, 0, 0, ll, android.os.Looper.getMainLooper());
            final Location fallback = best;
            K.ui.postDelayed(new Runnable() { public void run() { if (!done[0]) { done[0] = true; lm.removeUpdates(ll); if (fallback != null) got(fallback); else { say(T.t("Your location is not available. Type your town instead.")); entry.requestFocus(); } } } }, 25000);
        } catch (Throwable t) { say(T.t("Your location is not available. Type your town instead.")); }
    }

    void permission(boolean ok) { if (ok) nearMe(); else say(T.t("Your location is not available. Type your town instead.")); }

    void got(Location l) {
        here = new double[]{l.getLatitude(), l.getLongitude()}; map.here = here;
        entry.setText(""); at(here[0], here[1], T.t("Near me"));
    }

    // ---------- showing ----------
    void draw(boolean fit, String lab) {
        list.removeAllViews();
        if (lab != null) label = lab;
        List<JSONObject> rows = found.size() > MAXLIST ? found.subList(0, MAXLIST) : found;
        int n = rows.size();
        say(n > 0 ? T.t("Churches found") + ": " + n + (label.length() > 0 ? " · " + label : "") : T.t("No churches found here yet. Try a larger town nearby."));
        if (n > 0) {
            boolean mode = T.t("In this part of the map").equals(label);
            list.addView(head((mode ? "🗺 In this area" : center != null ? "📍 Nearest churches" : "🔎 Search results") + " (" + n + ")"));
        }
        for (JSONObject r : rows) list.addView(row(r));
        map.marks.clear(); java.util.Set<String> ids = new java.util.HashSet<>();
        for (JSONObject r : rows) { ids.add(cid(r)); map.marks.add(new TileMap.Mark(r.optDouble("lat"), r.optDouble("lon"), cid(r), JUR_COL.containsKey(r.optString("jur")) ? JUR_COL.get(r.optString("jur")) : 0xff7a1f78, name(r))); }
        for (JSONObject r : favs().values()) if (!ids.contains(cid(r))) map.marks.add(new TileMap.Mark(r.optDouble("lat"), r.optDouble("lon"), cid(r), 0xffd4a017, "★ " + name(r)));
        map.selected = openId; map.invalidate();
        if (fit) {
            final List<double[]> pts = new ArrayList<>();
            double lim = rows.isEmpty() ? 0 : Math.max(25, rows.get(Math.min(4, rows.size() - 1)).optDouble("d", 0)) * 1.2;
            for (JSONObject r : rows) { if (pts.size() >= 12) break; if (!r.has("d") || r.optDouble("d") <= lim) pts.add(new double[]{r.optDouble("lat"), r.optDouble("lon")}); }
            if (center != null) pts.add(center);
            map.post(new Runnable() { public void run() { map.fit(pts, 14); bubbles(); } });
        }
    }

    TextView head(String s) { TextView t = K.text(m, s, 14.5f, K.brand(), true); t.setPaddingRelative(K.dp(14), K.dp(12), K.dp(14), K.dp(4)); return t; }

    final Map<String, LinearLayout> rowsById = new HashMap<>();

    View row(final JSONObject r) {
        final LinearLayout box = new LinearLayout(m); box.setOrientation(LinearLayout.VERTICAL);
        LinearLayout top = new LinearLayout(m); top.setGravity(Gravity.CENTER_VERTICAL); top.setPaddingRelative(K.dp(14), K.dp(10), K.dp(8), K.dp(10));
        top.addView(K.text(m, KIND_ICON[kindIndex(r.optString("kind"))], 22, K.fg(), false));
        LinearLayout col = new LinearLayout(m); col.setOrientation(LinearLayout.VERTICAL); col.setPaddingRelative(K.dp(10), 0, 0, 0);
        col.addView(K.text(m, name(r), 16, K.fg(), true));
        String sub = T.t(KIND_NAMES[kindIndex(r.optString("kind"))]) + " · " + T.t(JURS.containsKey(r.optString("jur")) ? JURS.get(r.optString("jur")) : JURS.get("other"));
        double d = r.has("d") ? r.optDouble("d") : -1; if (d >= 0) sub += " · " + dist(d);
        TextView st = K.text(m, sub, 13, K.dim(), false); st.setMaxLines(2); col.addView(st);
        top.addView(col, new LinearLayout.LayoutParams(0, -2, 1));
        final TextView star = K.text(m, isFav(cid(r)) ? "★" : "☆", 26, 0xffd4a017, false); star.setPaddingRelative(K.dp(10), 0, K.dp(6), 0); star.setContentDescription(T.t("My churches"));
        star.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { boolean on = !isFav(cid(r)); setFav(r, on); star.setText(on ? "★" : "☆"); } });
        top.addView(star);
        box.addView(top);
        final LinearLayout det = new LinearLayout(m); det.setOrientation(LinearLayout.VERTICAL); det.setPaddingRelative(K.dp(16), 0, K.dp(16), K.dp(12)); det.setVisibility(View.GONE);
        box.addView(det);
        top.setBackgroundResource(android.R.drawable.list_selector_background);
        top.setOnClickListener(new View.OnClickListener() { public void onClick(View v) {
            if (det.getVisibility() == View.VISIBLE) { det.setVisibility(View.GONE); return; }
            if (det.getChildCount() == 0) details(r, det);
            det.setVisibility(View.VISIBLE); opened(r);
        } });
        View line = K.divider(m); box.addView(line);
        rowsById.put(cid(r), box);
        return box;
    }

    void details(final JSONObject r, final LinearLayout det) {
        final LinearLayout pic = new LinearLayout(m); pic.setOrientation(LinearLayout.VERTICAL); det.addView(pic); photo(r, pic);
        String other = !name(r).equals(r.optString("name")) ? r.optString("name") : (r.optString("name_en").length() > 0 && !r.optString("name_en").equals(r.optString("name")) ? r.optString("name_en") : "");
        if (other.length() > 0) det.addView(K.text(m, other, 14, K.dim(), false));
        StringBuilder a = new StringBuilder();
        for (String x : new String[]{r.optString("addr"), (r.optString("postcode") + " " + r.optString("city")).trim(), r.optString("region"), r.optString("country")}) if (x.length() > 0) { if (a.length() > 0) a.append(", "); a.append(x); }
        if (a.length() > 0) det.addView(K.para(m, "📍 " + a, 15, K.fg()));
        if (r.optString("times").length() > 0) det.addView(K.para(m, "🕯 " + r.optString("times"), 15, K.fg()));
        if (r.optString("jur").equals("rus-africa")) det.addView(K.para(m, RUS_AFRICA, 12.5f, K.dim()));
        LinearLayout acts = new LinearLayout(m); acts.setOrientation(LinearLayout.VERTICAL);
        final LinearLayout dirBox = new LinearLayout(m); dirBox.setOrientation(LinearLayout.VERTICAL);
        acts.addView(K.pill(m, T.t("🧭 Directions"), true, new View.OnClickListener() { public void onClick(View v) { directions(r, dirBox, "car"); } }));
        if (r.optString("web").length() > 0) acts.addView(link("🌐 Website", r.optString("web").startsWith("http") ? r.optString("web") : "https://" + r.optString("web")));
        if (r.optString("phone").length() > 0) acts.addView(link("📞 " + r.optString("phone"), "tel:" + r.optString("phone").replaceAll("[^\\d+]", "")));
        if (r.optString("email").length() > 0) acts.addView(link("✉ Email", "mailto:" + r.optString("email")));
        if (r.optString("contact").startsWith("http")) acts.addView(link("💬 Contact", r.optString("contact")));
        det.addView(acts); det.addView(dirBox);
        TextView fix = K.text(m, T.t("⚠ Error? Fix it here"), 14, K.accent(), true); fix.setPaddingRelative(0, K.dp(10), 0, 0); fix.setGravity(Gravity.END);
        fix.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { ChurchForm.open(m, ChurchPage.this, r); } });
        det.addView(fix);
    }

    Button link(String label, final String uri) {
        return K.pill(m, label, false, new View.OnClickListener() { public void onClick(View v) {
            if (uri.startsWith("http")) { PageActivity.open(m, uri); return; }   // 4.4: the church's website inside the app
            try { m.startActivity(new Intent(Intent.ACTION_VIEW, Uri.parse(uri))); } catch (Throwable t) { K.toast("No app on this phone can open it"); } } });
    }

    void photo(final JSONObject r, final LinearLayout box) {
        if (!Net.online() && !Db.get().file("church-photos/" + cid(r) + ".img").exists()) return;
        K.bg(new K.Work<Object[]>() { public Object[] run() throws Exception {
            File f = Db.get().file("church-photos/" + cid(r) + ".img"), meta = Db.get().file("church-photos/" + cid(r) + ".json");
            JSONObject j;
            if (f.exists() && meta.exists()) j = new JSONObject(Db.get().readText("church-photos/" + cid(r) + ".json"));
            else {
                j = new JSONObject(new String(Net.get(Net.site() + "/wp-json/kjt/v1/church-photo?id=" + Uri.encode(cid(r)), null, 40000, false), "UTF-8"));
                if (j.optString("src").length() == 0) return null;
                Db.get().writeFile("church-photos/" + cid(r) + ".img", Net.get(j.getString("src"), null, 40000, true));
                Db.get().writeFile("church-photos/" + cid(r) + ".json", j.toString().getBytes("UTF-8"));
            }
            return new Object[]{BitmapFactory.decodeFile(f.getPath()), j};
        } }, new K.Done<Object[]>() { public void done(Object[] x, Throwable e) {
            if (x == null || x[0] == null) return;
            ImageView im = new ImageView(m); im.setImageBitmap((android.graphics.Bitmap) x[0]); im.setScaleType(ImageView.ScaleType.CENTER_CROP); im.setClipToOutline(true); im.setBackground(K.round(K.card(), 12));
            box.addView(im, new LinearLayout.LayoutParams(-1, K.dp(180)));
            JSONObject j = (JSONObject) x[1];
            box.addView(K.text(m, ("street".equals(j.optString("kind")) ? "Street photo beside the church" : "Photo") + ": " + j.optString("credit"), 11.5f, K.dim(), false));
        } });
    }

    void opened(JSONObject r) {
        addRecent(r); openId = cid(r); map.selected = openId;
        map.center(r.optDouble("lat"), r.optDouble("lon"), map.zoom < 13 ? 14 : 0);
    }

    void pick(String id) {
        LinearLayout b = rowsById.get(id);
        if (b == null) return;
        View top = b.getChildAt(0); LinearLayout det = (LinearLayout) b.getChildAt(1);
        if (det.getVisibility() != View.VISIBLE) top.performClick();
        final View target = b;
        target.post(new Runnable() { public void run() { View p = target; int y = 0; while (p != null && !(p instanceof ScrollView)) { y += p.getTop(); p = (View) p.getParent(); } if (p != null) ((ScrollView) p).smoothScrollTo(0, Math.max(0, y - K.dp(10))); } });
    }

    // ---------- directions, worked out by routing.openstreetmap.de as on the website ----------
    static final String[][] ROUTE = {{"car", "🚗 By car", "https://routing.openstreetmap.de/routed-car/route/v1/driving/"}, {"foot", "🚶 On foot", "https://routing.openstreetmap.de/routed-foot/route/v1/foot/"}, {"bike", "🚲 By bike", "https://routing.openstreetmap.de/routed-bike/route/v1/bike/"}};

    void directions(final JSONObject r, final LinearLayout box, final String mode) {
        box.removeAllViews();
        JSONObject pl = json(K.get("ch_place", "{}"));
        final double[] start = here != null ? here : pl.has("lat") ? new double[]{pl.optDouble("lat"), pl.optDouble("lon")} : null;
        LinearLayout modes = new LinearLayout(m);
        String url = null;
        for (final String[] x : ROUTE) {
            Button b = K.pill(m, x[1], x[0].equals(mode), new View.OnClickListener() { public void onClick(View v) { directions(r, box, x[0]); } });
            b.setTextSize(12.5f); modes.addView(b, new LinearLayout.LayoutParams(0, -2, 1));
            if (x[0].equals(mode)) url = x[2];
        }
        box.addView(modes);
        final TextView msg = K.text(m, "", 14, K.dim(), false); box.addView(msg);
        if (start == null) { msg.setText(T.t("Press Near me, or search your town, to start from there.")); return; }
        msg.setText(T.t("Finding the way…"));
        final String u = url + String.format(java.util.Locale.US, "%f,%f;%f,%f?overview=full&geometries=geojson&steps=true", start[1], start[0], r.optDouble("lon"), r.optDouble("lat"));
        K.bg(new K.Work<JSONObject>() { public JSONObject run() throws Exception { return new JSONObject(new String(Net.get(u, null, 40000, true), "UTF-8")); } }, new K.Done<JSONObject>() { public void done(JSONObject j, Throwable e) {
            JSONArray rts = j == null ? null : j.optJSONArray("routes");
            if (j == null || !"Ok".equals(j.optString("code")) || rts == null || rts.length() == 0) { msg.setText(T.t("No way was found. Try another way of travelling.")); return; }
            JSONObject rt = rts.optJSONObject(0);
            map.route.clear(); JSONArray co = rt.optJSONObject("geometry") != null ? rt.optJSONObject("geometry").optJSONArray("coordinates") : null;
            List<double[]> pts = new ArrayList<>();
            for (int i = 0; co != null && i < co.length(); i++) { JSONArray c = co.optJSONArray(i); double[] q = {c.optDouble(1), c.optDouble(0)}; map.route.add(q); if (i % Math.max(1, co.length() / 40) == 0) pts.add(q); }
            if (!map.route.isEmpty()) pts.add(map.route.get(map.route.size() - 1));
            map.fit(pts, 16);
            msg.setText(dist(rt.optDouble("distance") / 1000.0) + " · " + dur(rt.optDouble("duration"))); msg.setTextColor(K.fg()); msg.setTypeface(null, android.graphics.Typeface.BOLD);
            JSONArray legs = rt.optJSONArray("legs");
            for (int i = 0; legs != null && i < legs.length(); i++) {
                JSONArray steps = legs.optJSONObject(i).optJSONArray("steps");
                for (int k = 0; steps != null && k < steps.length(); k++) {
                    JSONObject s = steps.optJSONObject(k); String t = stepText(s);
                    if (t.isEmpty()) continue;
                    LinearLayout row = new LinearLayout(m); row.setPaddingRelative(0, K.dp(3), 0, K.dp(3));
                    row.addView(K.text(m, t, 14, K.fg(), false), new LinearLayout.LayoutParams(0, -2, 1));
                    double dd = s.optDouble("distance"); if (dd > 0) row.addView(K.text(m, dd < 1000 ? Math.round(dd) + " m" : String.format(java.util.Locale.US, "%.1f km", dd / 1000), 13, K.dim(), false));
                    box.addView(row);
                }
            }
            box.addView(K.para(m, T.t("The way is worked out by routing.openstreetmap.de, as on the website. Check the road signs as you go."), 12, K.dim()));
        } });
    }

    static String dur(double sec) { int mi = (int) Math.round(sec / 60); return mi < 60 ? mi + " min" : (mi / 60) + " h " + String.format(java.util.Locale.US, "%02d", mi % 60) + " min"; }

    static String stepText(JSONObject st) {
        JSONObject mv = st.optJSONObject("maneuver"); if (mv == null) mv = new JSONObject();
        String t = mv.optString("type"), mod = mv.optString("modifier"), nm = st.optString("name"), on = nm.length() > 0 ? " · " + nm : "";
        if (t.equals("depart")) return T.t("Head out") + on;
        if (t.equals("arrive")) return T.t("⛪ You have arrived");
        if (t.startsWith("roundabout") || t.startsWith("rotary") || t.startsWith("exit r")) { int n = mv.optInt("exit"); return (n > 0 ? T.f("At the roundabout, take exit %s", n) : T.t("At the roundabout")) + on; }
        if ((t.equals("fork") || t.endsWith("ramp")) && mod.contains("left")) return T.t("Keep left") + on;
        if ((t.equals("fork") || t.endsWith("ramp")) && mod.contains("right")) return T.t("Keep right") + on;
        if (t.equals("new name") || (t.equals("continue") && (mod.equals("straight") || mod.isEmpty()))) return nm.length() > 0 ? T.t("Go straight on") + on : "";
        switch (mod) {
            case "left": return T.t("Turn left") + on; case "right": return T.t("Turn right") + on; case "slight left": return T.t("Turn slightly left") + on; case "slight right": return T.t("Turn slightly right") + on;
            case "sharp left": return T.t("Turn sharp left") + on; case "sharp right": return T.t("Turn sharp right") + on; case "straight": return T.t("Go straight on") + on; case "uturn": return T.t("Make a U-turn") + on;
        }
        return nm.length() > 0 ? T.t("Go straight on") + on : "";
    }

    // ---------- My churches (kept on the account too) and Recently viewed ----------
    Map<String, JSONObject> favs() {
        Map<String, JSONObject> out = new java.util.LinkedHashMap<>(); JSONObject f = json(K.get("ch_fav", "{}"));
        for (Iterator<String> it = f.keys(); it.hasNext(); ) { String k = it.next(); Object v = f.opt(k); JSONObject d = v instanceof JSONArray ? rowOf((JSONArray) v) : v instanceof JSONObject ? (JSONObject) v : null; if (d != null) { try { if (!d.has("id") || d.isNull("id")) d.put("id", k); } catch (Throwable t) {} out.put(k, d); } }
        return out;
    }
    boolean isFav(String id) { return json(K.get("ch_fav", "{}")).has(id); }

    void setFav(JSONObject r, boolean on) {
        try {
            JSONObject f = json(K.get("ch_fav", "{}"));
            JSONObject clean = new JSONObject(r.toString()); clean.remove("d"); clean.remove("m");
            if (on) f.put(cid(r), clean); else f.remove(cid(r));
            K.put("ch_fav", f.toString());
            JSONArray w = waiting(); JSONArray nw = new JSONArray();
            for (int i = 0; i < w.length(); i++) if (!w.optJSONArray(i).optString(0).equals(cid(r))) nw.put(w.optJSONArray(i));
            nw.put(new JSONArray().put(cid(r)).put(on ? rawOf(clean) : JSONObject.NULL));
            K.put("ch_fav_wait", nw.toString());
        } catch (Throwable t) {}
        drawFavs(); draw(false, null); favSync();
    }

    JSONArray waiting() { try { return new JSONArray(K.get("ch_fav_wait", "[]")); } catch (Throwable t) { return new JSONArray(); } }

    boolean syncing;
    /** the account's list, with what is waiting here applied to it (in order) and sent */
    void favSync() {
        if (syncing || Study.user() == null || !Net.online()) return;
        syncing = true;
        K.bg(new K.Work<Object[]>() { public Object[] run() throws Exception {
            JSONObject r = Net.ajax("kjt_ch_fav", null, null);
            if (!r.optBoolean("success")) return null;
            JSONObject acc = r.optJSONObject("data") != null && r.getJSONObject("data").optJSONObject("fav") != null ? r.getJSONObject("data").getJSONObject("fav") : new JSONObject();
            if (K.get("ch_fav_joined", "").isEmpty()) {
                JSONObject loc = json(K.get("ch_fav", "{}")), merged = new JSONObject(acc.toString()); boolean extra = false;
                for (Iterator<String> it = loc.keys(); it.hasNext(); ) { String k = it.next(); if (!acc.has(k)) { Object v = loc.opt(k); merged.put(k, v instanceof JSONObject ? rawOf((JSONObject) v) : v); extra = true; } }
                if (extra) acc = post(Net.map("fav", merged.toString()));
            }
            JSONArray sent = waiting();
            for (int i = 0; i < sent.length(); i++) {
                JSONArray x = sent.optJSONArray(i);
                if (!x.isNull(1)) acc = post(Net.map("op", "add", "id", x.optString(0), "row", x.optJSONArray(1).toString()));
                else acc = post(Net.map("op", "del", "id", x.optString(0)));
            }
            return new Object[]{acc, sent.length()};
        } }, new K.Done<Object[]>() { public void done(Object[] res, Throwable e) {
            syncing = false;
            if (res == null) return;
            JSONObject acc = (JSONObject) res[0]; int n = (Integer) res[1];
            JSONArray w = waiting(), left = new JSONArray(); for (int i = n; i < w.length(); i++) left.put(w.optJSONArray(i));
            JSONObject out = new JSONObject();
            try {
                for (Iterator<String> it = acc.keys(); it.hasNext(); ) { String k = it.next(); Object v = acc.opt(k); if (v instanceof JSONArray) out.put(k, rowOf((JSONArray) v)); }
                for (int i = 0; i < left.length(); i++) { JSONArray x = left.optJSONArray(i); if (x.isNull(1)) out.remove(x.optString(0)); else out.put(x.optString(0), rowOf(x.optJSONArray(1))); }
            } catch (Throwable t) {}
            K.put("ch_fav", out.toString()); K.put("ch_fav_joined", "1"); K.put("ch_fav_wait", left.toString());
            if (left.length() > 0) K.ui.postDelayed(new Runnable() { public void run() { favSync(); } }, 2000);
            if (root.isAttachedToWindow()) { drawFavs(); draw(false, null); }
        } });
    }

    static JSONObject post(Map<String, String> data) throws Exception {
        data.put("action", "kjt_ch_fav");
        JSONObject j = new JSONObject(new String(Net.get(Net.site() + "/wp-admin/admin-ajax.php", Net.form(data), 40000, false), "UTF-8"));
        if (!j.optBoolean("success")) throw new Exception("not saved");
        JSONObject d = j.optJSONObject("data");
        return d != null && d.optJSONObject("fav") != null ? d.optJSONObject("fav") : new JSONObject();
    }

    void drawFavs() {
        favBox.removeAllViews();
        Map<String, JSONObject> f = favs(); if (f.isEmpty()) return;
        final boolean open = !K.get("ch_open_fav", "1").equals("0");
        TextView h = head((open ? "▾ " : "▸ ") + "★ My churches (" + f.size() + ")");
        h.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { K.put("ch_open_fav", open ? "0" : "1"); drawFavs(); } });
        favBox.addView(h);
        if (open) for (JSONObject r : f.values()) { if (center != null) try { r.put("d", km(center[0], center[1], r.optDouble("lat"), r.optDouble("lon"))); } catch (Throwable t) {} favBox.addView(row(r)); }
    }

    void addRecent(JSONObject r) {
        try {
            JSONArray rec = new JSONArray(K.get("ch_recent", "[]")), out = new JSONArray();
            JSONObject clean = new JSONObject(r.toString()); clean.remove("d"); clean.remove("m"); out.put(clean);
            for (int i = 0; i < rec.length() && out.length() < 12; i++) if (!String.valueOf(rec.optJSONObject(i).opt("id")).equals(cid(r))) out.put(rec.optJSONObject(i));
            K.put("ch_recent", out.toString());
        } catch (Throwable t) {}
        drawRecent();
    }

    void drawRecent() {
        recentBox.removeAllViews();
        JSONArray rec; try { rec = new JSONArray(K.get("ch_recent", "[]")); } catch (Throwable t) { return; }
        Map<String, JSONObject> f = favs(); List<JSONObject> rs = new ArrayList<>();
        for (int i = 0; i < rec.length(); i++) { JSONObject r = rec.optJSONObject(i); if (r != null && !f.containsKey(cid(r))) rs.add(r); }
        if (rs.isEmpty()) return;
        final boolean open = !K.get("ch_open_recent", "1").equals("0");
        LinearLayout hr = new LinearLayout(m); hr.setGravity(Gravity.CENTER_VERTICAL);
        TextView h = head((open ? "▾ " : "▸ ") + "🕘 Recently viewed (" + rs.size() + ")");
        h.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { K.put("ch_open_recent", open ? "0" : "1"); drawRecent(); } });
        hr.addView(h, new LinearLayout.LayoutParams(0, -2, 1));
        TextView clr = K.text(m, T.t("Clear"), 13, K.accent(), true); clr.setPaddingRelative(K.dp(10), K.dp(10), K.dp(14), K.dp(4));
        clr.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { K.put("ch_recent", "[]"); drawRecent(); } });
        hr.addView(clr); recentBox.addView(hr);
        if (open) for (JSONObject r : rs) recentBox.addView(row(r));
    }
}
