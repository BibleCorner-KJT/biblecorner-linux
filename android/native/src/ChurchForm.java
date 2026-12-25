/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.app.Dialog;
import android.text.InputType;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.widget.ArrayAdapter;
import android.widget.CheckBox;
import android.widget.EditText;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.Spinner;
import android.widget.TextView;

import org.json.JSONObject;

import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/** 4.2 · "Add a church" and "Error? Fix it here": the form of the website, sent to it (checked there before it shows).
    The place: touch it on the map (Map or Satellite), or paste it from Google Maps, Google Earth or OpenStreetMap,
    in any of their ways of writing it. Canada and the United States: province or state, and postal or ZIP code. */
final class ChurchForm {
    static final String[][] WRONG = {{"name", "The name"}, {"address", "The address"}, {"kind", "Church or monastery, or the jurisdiction"}, {"place", "The place on the map"},
        {"contact", "Website, email or phone"}, {"closed", "It is closed, or not Orthodox"}};
    static final String US = "AL Alabama|AK Alaska|AZ Arizona|AR Arkansas|CA California|CO Colorado|CT Connecticut|DE Delaware|DC District of Columbia|FL Florida|GA Georgia|HI Hawaii|ID Idaho|IL Illinois|IN Indiana|IA Iowa|KS Kansas|KY Kentucky|LA Louisiana|ME Maine|MD Maryland|MA Massachusetts|MI Michigan|MN Minnesota|MS Mississippi|MO Missouri|MT Montana|NE Nebraska|NV Nevada|NH New Hampshire|NJ New Jersey|NM New Mexico|NY New York|NC North Carolina|ND North Dakota|OH Ohio|OK Oklahoma|OR Oregon|PA Pennsylvania|PR Puerto Rico|RI Rhode Island|SC South Carolina|SD South Dakota|TN Tennessee|TX Texas|UT Utah|VT Vermont|VA Virginia|WA Washington|WV West Virginia|WI Wisconsin|WY Wyoming";
    static final String CA = "AB Alberta|BC British Columbia|MB Manitoba|NB New Brunswick|NL Newfoundland and Labrador|NS Nova Scotia|NT Northwest Territories|NU Nunavut|ON Ontario|PE Prince Edward Island|QC Quebec|SK Saskatchewan|YT Yukon";

    // ---------- a position written in any of the usual ways (as the website's pick.js) ----------
    static double[] done(double a, double b) {
        if (Double.isNaN(a) || Double.isNaN(b)) return null;
        if (Math.abs(a) > 90 && Math.abs(b) <= 90) { double t = a; a = b; b = t; }
        if (Math.abs(a) > 90 || Math.abs(b) > 180) return null;
        return new double[]{Math.round(a * 1e6) / 1e6, Math.round(b * 1e6) / 1e6};
    }
    static final String BODY = "(-?\\d+(?:\\.\\d+)?)\\s*(?:°|DEG\\b|D\\b)?\\s*(?:(\\d+(?:\\.\\d+)?)\\s*(?:'|MIN\\b|M\\b))?\\s*(?:(\\d+(?:\\.\\d+)?)\\s*(?:\"|SEC\\b|S\\b(?!\\s*\\d)))?";
    static final Pattern BEFORE = Pattern.compile("([NSEW])\\s*" + BODY), AFTER = Pattern.compile(BODY + "\\s*([NSEW])?");

    static double[] parse(String text) {
        String s = text == null ? "" : text.trim(); if (s.isEmpty()) return null;
        Matcher m;
        String[] links = {"!3d(-?\\d+(?:\\.\\d+)?)!4d(-?\\d+(?:\\.\\d+)?)", "[?&](?:q|ll|query|center|destination|daddr)=(-?\\d+(?:\\.\\d+)?)(?:,|%2C)\\s*\\+?(-?\\d+(?:\\.\\d+)?)", "@(-?\\d+(?:\\.\\d+)?),(-?\\d+(?:\\.\\d+)?)", "#map=\\d+(?:\\.\\d+)?/(-?\\d+(?:\\.\\d+)?)/(-?\\d+(?:\\.\\d+)?)"};
        for (String l : links) { m = Pattern.compile(l, Pattern.CASE_INSENSITIVE).matcher(s); if (m.find()) return done(Double.parseDouble(m.group(1)), Double.parseDouble(m.group(2))); }
        Matcher a = Pattern.compile("mlat=(-?\\d+(?:\\.\\d+)?)").matcher(s), b = Pattern.compile("mlon=(-?\\d+(?:\\.\\d+)?)").matcher(s);
        if (a.find() && b.find()) return done(Double.parseDouble(a.group(1)), Double.parseDouble(b.group(1)));
        if (s.matches("(?i)^https?://.*")) return null;
        s = s.toUpperCase(Locale.ROOT).replaceAll("[′’‘´`]", "'").replaceAll("[″“”]", "\"").replaceAll("[º˚]", "°")
            .replaceAll("\\bNORTH\\b", "N").replaceAll("\\bSOUTH\\b", "S").replaceAll("\\bEAST\\b", "E").replaceAll("\\bWEST\\b", "W").replaceAll("(\\d)\\s*''", "$1\"");
        if (!s.matches("(?s).*[°'\"NSEW].*")) {
            m = Pattern.compile("^(-?\\d+,\\d+)\\s*[;\\s]\\s*(-?\\d+,\\d+)$").matcher(s);
            if (m.find()) return done(Double.parseDouble(m.group(1).replace(',', '.')), Double.parseDouble(m.group(2).replace(',', '.')));
            m = Pattern.compile("-?\\d+(?:\\.\\d+)?").matcher(s); List<Double> n = new ArrayList<>(); while (m.find()) n.add(Double.parseDouble(m.group()));
            return n.size() == 2 ? done(n.get(0), n.get(1)) : null;
        }
        s = s.replaceAll("(\\d),(\\d)", "$1.$2");
        boolean first = s.matches("(?s)^[NSEW].*"); m = (first ? BEFORE : AFTER).matcher(s);
        List<double[]> parts = new ArrayList<>(); List<String> hs = new ArrayList<>();
        while (m.find() && parts.size() < 3) {
            if (m.group().isEmpty()) continue;
            String h = first ? m.group(1) : (m.group(4) == null ? "" : m.group(4)), d = first ? m.group(2) : m.group(1), mi = first ? m.group(3) : m.group(2), se = first ? m.group(4) : m.group(3);
            if (d == null) continue;
            if ((mi != null && Double.parseDouble(mi) >= 60) || (se != null && Double.parseDouble(se) >= 60)) return null;
            double v = Math.abs(Double.parseDouble(d)) + (mi != null ? Double.parseDouble(mi) / 60 : 0) + (se != null ? Double.parseDouble(se) / 3600 : 0);
            if (d.startsWith("-") || h.equals("S") || h.equals("W")) v = -v;
            parts.add(new double[]{v}); hs.add(h);
        }
        if (parts.size() != 2) return null;
        if (hs.get(0).matches("[EW]") || hs.get(1).matches("[NS]")) return done(parts.get(1)[0], parts.get(0)[0]);
        return done(parts.get(0)[0], parts.get(1)[0]);
    }

    /** the postcode as the country writes it, "" for none, null when it can't be one */
    static String postcode(String cc, String v) {
        v = v == null ? "" : v.trim().toUpperCase(Locale.ROOT); if (v.isEmpty()) return "";
        Matcher m;
        if (cc.equals("US")) { m = Pattern.compile("^(\\d{5})(?:[- ]?(\\d{4}))?$").matcher(v); return m.find() ? m.group(1) + (m.group(2) != null ? "-" + m.group(2) : "") : null; }
        if (cc.equals("CA")) { m = Pattern.compile("^([ABCEGHJ-NPRSTVXY]\\d[ABCEGHJ-NPRSTV-Z])(\\d[ABCEGHJ-NPRSTV-Z]\\d)$").matcher(v.replaceAll("\\s+", "")); return m.find() ? m.group(1) + " " + m.group(2) : null; }
        return v;
    }

    static EditText field(Main m, LinearLayout into, String label, String value, int type) {
        into.addView(K.text(m, label, 13.5f, K.brand(), true));
        EditText e = new EditText(m); e.setText(value == null ? "" : value); e.setInputType(type); e.setTextColor(K.fg()); into.addView(e);
        return e;
    }

    static Spinner spinner(Main m, LinearLayout into, String label, List<String> items) {
        into.addView(K.text(m, label, 13.5f, K.brand(), true));
        Spinner s = new Spinner(m); ArrayAdapter<String> a = new ArrayAdapter<>(m, android.R.layout.simple_spinner_dropdown_item, items); s.setAdapter(a); into.addView(s);
        return s;
    }

    static void open(final Main m, final ChurchPage page, final JSONObject r) {
        final Dialog d = new Dialog(m, K.dark() ? android.R.style.Theme_Material_NoActionBar : android.R.style.Theme_Material_Light_NoActionBar);
        LinearLayout outer = new LinearLayout(m); outer.setOrientation(LinearLayout.VERTICAL); outer.setBackgroundColor(K.bg());
        final TextView send = K.text(m, T.t("Send"), 16, 0xfff3c548, true); send.setPaddingRelative(K.dp(14), 0, K.dp(14), 0); send.setGravity(Gravity.CENTER_VERTICAL);
        outer.addView(m.bar(m.barTitle(r != null ? T.t("Error? Fix it here") : T.t("Add a church")), m.barButton("ic_close", T.t("Cancel"), new View.OnClickListener() { public void onClick(View v) { d.dismiss(); } })));
        final LinearLayout box = new LinearLayout(m); box.setOrientation(LinearLayout.VERTICAL); box.setPaddingRelative(K.dp(16), K.dp(8), K.dp(16), K.dp(40));
        ScrollView sv = new ScrollView(m); sv.addView(box); outer.addView(sv, new LinearLayout.LayoutParams(-1, 0, 1));
        final TextView say = K.text(m, "", 15, 0xffb3261e, true); box.addView(say);
        final List<Object[]> checks = new ArrayList<>();
        if (r != null) {
            box.addView(K.text(m, T.t("What is wrong?"), 17, K.fg(), true));
            box.addView(K.para(m, T.t("Correct it in the boxes below, then press Send."), 13.5f, K.dim()));
            for (String[] w : WRONG) { CheckBox c = new CheckBox(m); c.setText(T.t(w[1])); c.setTextColor(K.fg()); box.addView(c); checks.add(new Object[]{w[0], c}); }
        }
        box.addView(K.text(m, T.t("\nThe church"), 17, K.fg(), true));
        final EditText name = field(m, box, "Name of the church or monastery", r != null ? r.optString("name") : "", InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_FLAG_CAP_WORDS);
        final EditText nameEn = field(m, box, "Name in English", r != null ? r.optString("name_en") : "", InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_FLAG_CAP_WORDS);
        List<String> kn = new ArrayList<>(); for (String k : ChurchPage.KIND_NAMES) kn.add(T.t(k));
        final Spinner kind = spinner(m, box, T.t("Kind"), kn);
        final List<String> jk = new ArrayList<>(ChurchPage.JURS.keySet());
        Collections.sort(jk, new Comparator<String>() { public int compare(String a, String b) { if (a.equals("other")) return 1; if (b.equals("other")) return -1; return ChurchPage.JURS.get(a).compareTo(ChurchPage.JURS.get(b)); } });
        List<String> jn = new ArrayList<>(); for (String k : jk) jn.add(ChurchPage.JURS.get(k));
        final Spinner jur = spinner(m, box, T.t("Jurisdiction"), jn);
        box.addView(K.text(m, T.t("\nAddress"), 17, K.fg(), true));
        final List<String[]> cl = new ArrayList<>(); Locale ul = new Locale(K.lang());
        for (String cc : Locale.getISOCountries()) cl.add(new String[]{cc, new Locale("", cc).getDisplayCountry(ul)});
        Collections.sort(cl, new Comparator<String[]>() { public int compare(String[] a, String[] b) { return a[1].compareToIgnoreCase(b[1]); } });
        List<String> cn = new ArrayList<>(); cn.add("—"); for (String[] c : cl) cn.add(c[1]);
        final Spinner ctry = spinner(m, box, T.t("Country"), cn);
        final EditText street = field(m, box, "Street address", r != null ? r.optString("addr") : "", InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_VARIATION_POSTAL_ADDRESS | InputType.TYPE_TEXT_FLAG_CAP_WORDS);
        final EditText city = field(m, box, "Town or city", r != null ? r.optString("city") : "", InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_FLAG_CAP_WORDS);
        final TextView regionLab = K.text(m, T.t("State, province or region"), 13.5f, K.brand(), true); box.addView(regionLab);
        final EditText regionE = new EditText(m); regionE.setTextColor(K.fg()); regionE.setText(r != null ? r.optString("region") : ""); box.addView(regionE);
        final Spinner regionC = new Spinner(m); box.addView(regionC);
        final TextView postLab = K.text(m, T.t("Postcode"), 13.5f, K.brand(), true); box.addView(postLab);
        final EditText post = new EditText(m); post.setTextColor(K.fg()); post.setText(r != null ? r.optString("postcode") : ""); post.setInputType(InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_FLAG_CAP_CHARACTERS); box.addView(post);
        final TextView perr = K.text(m, "", 13, 0xffb3261e, false); box.addView(perr);
        final List<String> rkeys = new ArrayList<>();
        final Runnable[] cc = new Runnable[1];
        cc[0] = new Runnable() { public void run() {
            int i = ctry.getSelectedItemPosition(); String c = i > 0 ? cl.get(i - 1)[0] : "";
            String keep = regionC.getVisibility() == View.VISIBLE && regionC.getSelectedItemPosition() > 0 && regionC.getSelectedItemPosition() - 1 < rkeys.size() ? rkeys.get(regionC.getSelectedItemPosition() - 1) : regionE.getText().toString().trim();
            rkeys.clear();
            if (c.equals("US") || c.equals("CA")) {
                List<String> names = new ArrayList<>(); names.add("—");
                for (String x : (c.equals("US") ? US : CA).split("\\|")) { rkeys.add(x.substring(0, 2)); names.add(x.substring(3)); }
                regionC.setAdapter(new ArrayAdapter<>(m, android.R.layout.simple_spinner_dropdown_item, names));
                int at = 0; for (int k = 0; k < rkeys.size(); k++) if (rkeys.get(k).equalsIgnoreCase(keep) || names.get(k + 1).equalsIgnoreCase(keep)) at = k + 1;
                regionC.setSelection(at);
                regionC.setVisibility(View.VISIBLE); regionE.setVisibility(View.GONE); regionLab.setText(T.t(c.equals("US") ? "State" : "Province or territory"));
            } else { regionC.setVisibility(View.GONE); regionE.setVisibility(View.VISIBLE); regionLab.setText(T.t("State, province or region")); }
            postLab.setText(T.t(c.equals("US") ? "ZIP code" : c.equals("CA") ? "Postal code" : "Postcode"));
        } };
        ctry.setOnItemSelectedListener(new android.widget.AdapterView.OnItemSelectedListener() {
            public void onItemSelected(android.widget.AdapterView<?> p, View v, int i, long id) { cc[0].run(); }
            public void onNothingSelected(android.widget.AdapterView<?> p) {}
        });
        // the place
        box.addView(K.text(m, T.t("\nThe place on the map"), 17, K.fg(), true));
        box.addView(K.para(m, "Touch the church on the map (zoom in; Satellite shows the very building), or paste its position from Google Maps, Google Earth or OpenStreetMap.", 13.5f, K.dim()));
        final double[] pos = {Double.NaN, Double.NaN};
        final TileMap pm = new TileMap(m);
        FrameLayout mf = new FrameLayout(m); mf.addView(pm, new FrameLayout.LayoutParams(-1, -1));
        final TextView layer = K.text(m, pm.sat ? T.t("🗺 Map") : T.t("🛰 Satellite"), 13, K.fg(), true); layer.setPaddingRelative(K.dp(10), K.dp(6), K.dp(10), K.dp(6)); layer.setBackground(K.round(K.card(), 16));
        layer.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { pm.setSat(!pm.sat); layer.setText(pm.sat ? T.t("🗺 Map") : T.t("🛰 Satellite")); } });
        FrameLayout.LayoutParams ll = new FrameLayout.LayoutParams(-2, -2, Gravity.TOP | Gravity.START); K.margins(ll, K.dp(8), K.dp(8), 0, 0); mf.addView(layer, ll);
        box.addView(mf, new LinearLayout.LayoutParams(-1, K.dp(300)));
        final TextView posText = K.text(m, "", 14, K.fg(), true); box.addView(posText);
        final EditText paste = field(m, box, "…or paste the position", "", InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_FLAG_NO_SUGGESTIONS);
        final Runnable showPos = new Runnable() { public void run() {
            if (Double.isNaN(pos[0])) { posText.setText(T.t("No place chosen yet.")); return; }
            posText.setText(String.format(Locale.US, "📍 %.6f, %.6f", pos[0], pos[1]));
        } };
        pm.listener = new TileMap.Listener() {
            public void tapped(double lat, double lon, TileMap.Mark hit) { pos[0] = Math.round(lat * 1e6) / 1e6; pos[1] = Math.round(lon * 1e6) / 1e6; pm.pin = new double[]{pos[0], pos[1]}; pm.invalidate(); showPos.run(); }
            public void moved() {}
        };
        paste.addTextChangedListener(new android.text.TextWatcher() {
            public void beforeTextChanged(CharSequence s, int a, int b, int c) {}
            public void onTextChanged(CharSequence s, int a, int b, int c) {}
            public void afterTextChanged(android.text.Editable s) {
                double[] v = parse(s.toString());
                if (v != null) { pos[0] = v[0]; pos[1] = v[1]; pm.pin = v; pm.center(v[0], v[1], 17); showPos.run(); }
                else if (s.length() > 0) posText.setText(T.t("⚠ This position could not be read. Copy it again from the map, or touch the place on the map."));
            }
        });
        if (r != null && r.optDouble("lat", 0) != 0) { pos[0] = r.optDouble("lat"); pos[1] = r.optDouble("lon"); pm.pin = new double[]{pos[0], pos[1]}; pm.post(new Runnable() { public void run() { pm.center(pos[0], pos[1], 17); } }); }
        else if (page != null && page.here != null) pm.post(new Runnable() { public void run() { pm.center(page.here[0], page.here[1], 15); } });
        else pm.post(new Runnable() { public void run() { pm.center(page != null ? page.map.lat : 30, page != null ? page.map.lon : 10, page != null ? Math.max(page.map.zoom, 3) : 2); } });
        showPos.run();
        // contacts
        box.addView(K.text(m, T.t("\nContact (optional)"), 17, K.fg(), true));
        final EditText web = field(m, box, "Website", r != null ? r.optString("web") : "", InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_VARIATION_URI);
        final EditText cmail = field(m, box, "The church's email", r != null ? r.optString("email") : "", InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_VARIATION_EMAIL_ADDRESS);
        final EditText phone = field(m, box, "Phone", r != null ? r.optString("phone") : "", InputType.TYPE_CLASS_PHONE);
        final EditText note = field(m, box, "Anything else (service times, a note)", "", InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_FLAG_MULTI_LINE | InputType.TYPE_TEXT_FLAG_CAP_SENTENCES);
        note.setMinLines(3); note.setGravity(Gravity.TOP | Gravity.START);
        final EditText you = field(m, box, "Your email (optional, only if we have a question)", "", InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_VARIATION_EMAIL_ADDRESS);
        // the starting values of the church being corrected
        if (r != null) {
            kind.setSelection(ChurchPage.kindIndex(r.optString("kind")));
            int ji = jk.indexOf(r.optString("jur")); jur.setSelection(ji >= 0 ? ji : jk.size() - 1);
            String cname = r.optString("country"); for (int i = 0; i < cl.size(); i++) if (cl.get(i)[0].equalsIgnoreCase(cname) || cl.get(i)[1].equalsIgnoreCase(cname) || new Locale("", cl.get(i)[0]).getDisplayCountry(Locale.ENGLISH).equalsIgnoreCase(cname)) ctry.setSelection(i + 1);
        } else jur.setSelection(jk.size() - 1);
        final android.widget.Button go = K.pill(m, T.t("Send"), true, null);
        box.addView(go);
        go.setOnClickListener(new View.OnClickListener() { public void onClick(View v) {
            int ci = ctry.getSelectedItemPosition(); String c = ci > 0 ? cl.get(ci - 1)[0] : "";
            String pc = postcode(c, post.getText().toString());
            perr.setText(T.t(pc == null ? (c.equals("US") ? "A ZIP code has 5 numbers, like 10001 (or 10001-1234)." : "A Canadian postal code is like K1A 0B1.") : ""));
            String w = name.getText().toString().trim();
            if (w.matches("(?i).*(https?://|www\\.|@).*")) { say.setText(T.t("⚠ The name cannot be a web address or an email.")); scrollTop(box); return; }
            if (w.isEmpty() && r == null) { say.setText(T.t("⚠ Please write the name of the church.")); scrollTop(box); return; }
            if (pc == null) { say.setText(T.t("⚠ Please check the postcode.")); return; }
            if (r == null && Double.isNaN(pos[0])) { say.setText(T.t("⚠ Please choose the place on the map.")); scrollTop(box); return; }
            if (web.getText().toString().trim().length() > 0 && !web.getText().toString().trim().matches("(?i)^(https?://)?[^\\s.]+\\.\\S{2,}$")) { say.setText(T.t("⚠ The website does not look right.")); return; }
            if (you.getText().toString().trim().length() > 0 && !you.getText().toString().trim().matches("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$")) { say.setText(T.t("⚠ Your email does not look right.")); return; }
            final Map<String, String> data = new java.util.LinkedHashMap<>();
            data.put("church", r != null ? ChurchPage.cid(r) : ""); data.put("name", w); data.put("name_en", nameEn.getText().toString().trim());
            data.put("kind", ChurchPage.KINDS[kind.getSelectedItemPosition()]); data.put("jur", jk.get(jur.getSelectedItemPosition()));
            data.put("country", c); data.put("addr", street.getText().toString().trim()); data.put("city", city.getText().toString().trim());
            data.put("region", regionC.getVisibility() == View.VISIBLE && regionC.getSelectedItemPosition() > 0 ? rkeys.get(regionC.getSelectedItemPosition() - 1) : regionE.getText().toString().trim());
            data.put("postcode", pc); data.put("lat", Double.isNaN(pos[0]) ? "" : String.format(Locale.US, "%.6f", pos[0])); data.put("lon", Double.isNaN(pos[1]) ? "" : String.format(Locale.US, "%.6f", pos[1]));
            data.put("web", web.getText().toString().trim()); data.put("cmail", cmail.getText().toString().trim()); data.put("phone", phone.getText().toString().trim());
            data.put("note", note.getText().toString().trim()); data.put("email", you.getText().toString().trim());
            final StringBuilder wrong = new StringBuilder();
            for (Object[] x : checks) if (((CheckBox) x[1]).isChecked()) wrong.append("&wrong%5B%5D=").append(x[0]);
            go.setEnabled(false); say.setTextColor(K.dim()); say.setText(T.t("Sending…")); scrollTop(box);
            K.bg(new K.Work<JSONObject>() { public JSONObject run() throws Exception {
                return new JSONObject(new String(Net.get(Net.site() + "/wp-json/kjt/v1/church-suggest", Net.form(data) + wrong, 40000, false), "UTF-8"));
            } }, new K.Done<JSONObject>() { public void done(JSONObject j, Throwable e) {
                go.setEnabled(true); say.setTextColor(0xffb3261e);
                if (j == null) { say.setText(T.t("⚠ It could not be sent. Please check your connection and try again.")); return; }
                if (j.optBoolean("ok")) { K.toast("✓ " + j.optString("message", "Thank you! We will check it and add it to the directory.")); d.dismiss(); }
                else say.setText("⚠ " + T.t(j.optString("message", "It could not be sent. Please try again.")));
            } });
        } });
        T.direction(outer); d.setContentView(outer);
        d.show();
        cc[0].run();
    }

    static void scrollTop(View box) { View p = (View) box.getParent(); if (p instanceof ScrollView) ((ScrollView) p).smoothScrollTo(0, 0); }
}
