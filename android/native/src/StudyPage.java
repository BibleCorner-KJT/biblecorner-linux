/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.app.AlertDialog;
import android.content.DialogInterface;
import android.content.Intent;
import android.net.Uri;
import android.text.InputType;
import android.view.Gravity;
import android.view.View;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;

import org.json.JSONArray;
import org.json.JSONObject;

import java.text.DateFormat;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.Date;
import java.util.List;

/** My Study: bookmarks, highlights, notes and Study Pads; and the My KJT account, signed in here in the app. */
final class StudyPage implements Main.Page {
    final Main m;
    final LinearLayout root, box;
    String filter = "";

    StudyPage(Main m) {
        this.m = m;
        box = new LinearLayout(m); box.setOrientation(LinearLayout.VERTICAL); box.setPaddingRelative(0, K.dp(6), 0, K.dp(30));
        root = m.scrollPage(m.bar(m.barTitle(T.t("My Study")),
            m.barButton("ic_refresh", T.t("Bring in step with My KJT now"), new View.OnClickListener() { public void onClick(View v) { sync(); } })), box);
        Study.listeners.add(new Study.Listener() { public void changed() { if (root.isAttachedToWindow()) show(); } });
    }

    public View view() { return root; }
    public boolean back() { if (filter.length() > 0) { filter = ""; show(); return true; } return false; }

    TextView heading(String s) { TextView t = K.text(m, s, 14, K.brand(), true); t.setPaddingRelative(K.dp(16), K.dp(16), K.dp(16), K.dp(6)); box.addView(t); return t; }

    public void show() {
        box.removeAllViews();
        account();
        final List<JSONObject> recs = Db.get().records();
        List<JSONObject> pads = new ArrayList<>(Db.get().pads());
        // 4.5: the Study Pads: a list that folds, sorted by name, by size or by the newest
        final java.util.Map<String, Integer> counts = new java.util.HashMap<>();
        for (JSONObject r : recs) for (String t : Study.tags(r)) counts.put(t, counts.containsKey(t) ? counts.get(t) + 1 : 1);
        if (!pads.isEmpty()) {
            final String ps = K.get("st_pad_sort", "name");
            Collections.sort(pads, new Comparator<JSONObject>() { public int compare(JSONObject a, JSONObject b) {
                String x = a.optString("tag"), y = b.optString("tag");
                if (ps.equals("count")) { int d = (counts.containsKey(y) ? counts.get(y) : 0) - (counts.containsKey(x) ? counts.get(x) : 0); if (d != 0) return d; }
                if (ps.equals("recent")) { int d = Long.compare(b.optLong("updated"), a.optLong("updated")); if (d != 0) return d; }
                return Study.padName(x).compareToIgnoreCase(Study.padName(y)); } });
            final boolean open = K.get("st_open_pads", "1").equals("1");
            fold("🗂 Study Pads (" + pads.size() + ")", open, "st_open_pads");
            if (open) {
                box.addView(choices(new String[][]{{"name", T.t("A–Z")}, {"count", "Most verses"}, {"recent", T.t("Newest")}}, ps, "st_pad_sort"));
                for (final JSONObject p : pads) {
                    final String tag = p.optString("tag"); int n = counts.containsKey(tag) ? counts.get(tag) : 0;
                    android.text.SpannableStringBuilder t = new android.text.SpannableStringBuilder();
                    t.append("● "); t.setSpan(new android.text.style.ForegroundColorSpan(Study.padColor(tag)), 0, 1, 0);
                    t.setSpan(new android.text.style.RelativeSizeSpan(1.3f), 0, 1, 0);
                    t.append(Study.padLabel(tag)); if (tag.equals(filter)) t.append("  ✓");
                    LinearLayout pr = K.row(m, t, n + (n == 1 ? " verse" : " verses"), new View.OnClickListener() { public void onClick(View v) { filter = tag.equals(filter) ? "" : tag; show(); } });
                    if (tag.equals(filter)) pr.setBackgroundColor((Study.padColor(tag) & 0x00ffffff) | (K.dark() ? 0x55000000 : 0x2a000000));
                    pr.setOnLongClickListener(new View.OnLongClickListener() { public boolean onLongClick(View v) { sharePad(tag, recs); return true; } });
                    box.addView(pr); box.addView(K.divider(m));
                }
                TextView hint = K.text(m, T.t("Touch a pad to show its verses · touch and hold to share it."), 12.5f, K.dim(), false); hint.setPaddingRelative(K.dp(16), K.dp(6), K.dp(16), 0); box.addView(hint);
            }
        }
        // 4.5: bookmarks and notes: search, show only some, sort
        final boolean ropen = K.get("st_open_recs", "1").equals("1");
        fold((filter.length() > 0 ? Study.padLabel(filter) : "🔖 Bookmarks and notes") + " (" + recs.size() + ")", ropen, "st_open_recs");
        if (!ropen) return;
        if (recs.isEmpty()) { TextView t = K.text(m, T.t("Nothing yet. In the Bible, touch and hold a verse, then bookmark it, put it in a Study Pad or write a note."), 15, K.dim(), false); t.setPaddingRelative(K.dp(16), 0, K.dp(16), 0); box.addView(t); return; }
        final android.widget.EditText q = new android.widget.EditText(m); q.setHint(T.t("🔎 Search your verses and notes")); q.setSingleLine(true); q.setText(query); q.setTextColor(K.fg());
        LinearLayout.LayoutParams ql = new LinearLayout.LayoutParams(-1, -2); K.margins(ql, K.dp(12), 0, K.dp(12), 0); box.addView(q, ql);
        box.addView(choices(new String[][]{{"all", "All"}, {"notes", "With a note"}, {"pads", "In a pad"}, {"plain", "Bookmarks only"}}, K.get("st_kind", "all"), "st_kind"));
        box.addView(choices(new String[][]{{"new", "Newest"}, {"old", "Oldest"}, {"bible", "Bible order"}}, K.get("st_sort", "new"), "st_sort"));
        if (filter.length() > 0) { TextView f = K.text(m, T.t("✕ Showing only ") + Study.padName(filter) + T.t(" · show all"), 13.5f, K.accent(), true); f.setPaddingRelative(K.dp(16), K.dp(4), K.dp(16), K.dp(4)); f.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { filter = ""; show(); } }); box.addView(f); }
        final LinearLayout list = new LinearLayout(m); list.setOrientation(LinearLayout.VERTICAL); box.addView(list);
        final Runnable draw = new Runnable() { public void run() { drawRecords(list, recs); } };
        q.addTextChangedListener(new android.text.TextWatcher() {
            public void beforeTextChanged(CharSequence a, int b, int c, int d) {}
            public void onTextChanged(CharSequence a, int b, int c, int d) {}
            public void afterTextChanged(android.text.Editable a) { query = a.toString(); draw.run(); }
        });
        draw.run();
    }

    String query = "";

    void fold(String title, final boolean open, final String key) {
        TextView t = K.text(m, (open ? "▾ " : "▸ ") + title, 15.5f, K.brand(), true); t.setPaddingRelative(K.dp(16), K.dp(18), K.dp(16), K.dp(8));
        t.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { K.put(key, open ? "0" : "1"); show(); } });
        box.addView(t);
    }

    View choices(String[][] items, String cur, final String key) {
        android.widget.HorizontalScrollView hs = new android.widget.HorizontalScrollView(m); hs.setHorizontalScrollBarEnabled(false);
        LinearLayout row = new LinearLayout(m); row.setPaddingRelative(K.dp(12), K.dp(4), K.dp(12), K.dp(4));
        for (final String[] it : items) {
            boolean on = it[0].equals(cur);
            TextView c = K.text(m, it[1], 13.5f, on ? 0xffffffff : K.fg(), on); c.setPaddingRelative(K.dp(12), K.dp(6), K.dp(12), K.dp(6)); c.setBackground(K.round(on ? 0xff3e093f : K.card(), 16));
            c.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { K.put(key, it[0]); show(); } });
            LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(-2, -2); K.margins(lp, 0, 0, K.dp(6), 0); row.addView(c, lp);
        }
        hs.addView(row); return hs;
    }

    String textOf(JSONObject r) {
        String tr = r.optString("translation"), book = r.optString("book"); int ch = r.optInt("chapter"), v = Math.max(1, r.optInt("verse")), ve = r.optInt("verse_end");
        StringBuilder txt = new StringBuilder();
        for (Object[] x : Db.get().passage(tr, book, ch, v, ch, ve > v ? ve : v)) { if (txt.length() > 0) txt.append(' '); txt.append(K.strip((String) x[2])); }
        return txt.toString();
    }
    String refOf(JSONObject r) { int v = Math.max(1, r.optInt("verse")), ve = r.optInt("verse_end"); return K.bookName(r.optString("book"), r.optString("translation")) + " " + r.optInt("chapter") + K.cv() + v + (ve > v ? "–" + ve : ""); }

    void drawRecords(LinearLayout list, List<JSONObject> recs) {
        list.removeAllViews();
        /* 4.17: a pad's own texts (notes, and words of the Church Fathers kept in it), above its verses */
        if (filter.length() > 0) try {
            JSONObject pad = Study.pad(filter); JSONArray its = pad != null ? pad.optJSONArray("items") : null;
            if (its != null) for (int i = 0; i < its.length(); i++) {
                JSONObject it = its.optJSONObject(i); if (it == null || !"text".equals(it.optString("t"))) continue;
                TextView tv = new TextView(m); tv.setTextColor(K.fg()); tv.setTextSize(17); tv.setLineSpacing(K.dp(3), T.rtl() ? 1.2f : 1.12f);
                tv.setPaddingRelative(K.dp(16 + 14 * Math.min(4, it.optInt("indent"))), K.dp(10), K.dp(16), K.dp(10));
                tv.setText(K.cx(android.text.Html.fromHtml(it.optString("html"), android.text.Html.FROM_HTML_MODE_COMPACT))); tv.setTextIsSelectable(true);
                tv.setMovementMethod(android.text.method.LinkMovementMethod.getInstance());
                list.addView(tv); list.addView(K.divider(m));
            }
        } catch (Throwable t) {}
        String kind = K.get("st_kind", "all"), sort = K.get("st_sort", "new"), ql = query.toLowerCase(java.util.Locale.ROOT).trim();
        List<JSONObject> shown = new ArrayList<>();
        for (JSONObject r : recs) {
            if (filter.length() > 0 && !Study.tags(r).contains(filter)) continue;
            String note = r.optString("note").trim(); boolean inPad = !Study.tags(r).isEmpty();
            if (kind.equals("notes") && note.isEmpty()) continue;
            if (kind.equals("pads") && !inPad) continue;
            if (kind.equals("plain") && (inPad || note.length() > 0)) continue;
            if (ql.length() > 0) { String hay = (refOf(r) + " " + note + " " + textOf(r)).toLowerCase(java.util.Locale.ROOT); for (String t : Study.tags(r)) hay += " " + Study.padName(t).toLowerCase(java.util.Locale.ROOT); if (!hay.contains(ql)) continue; }
            shown.add(r);
        }
        if (sort.equals("bible")) {
            final java.util.Map<String, Integer> ord = new java.util.HashMap<>(); int i = 0; Journey.init(); for (String[] b : Journey.BOOKS) ord.put(b[0], i++);
            Collections.sort(shown, new Comparator<JSONObject>() { public int compare(JSONObject a, JSONObject b) {
                int x = ord.containsKey(Db.canon(a.optString("book"))) ? ord.get(Db.canon(a.optString("book"))) : 500, y = ord.containsKey(Db.canon(b.optString("book"))) ? ord.get(Db.canon(b.optString("book"))) : 500;
                if (x != y) return x - y; if (a.optInt("chapter") != b.optInt("chapter")) return a.optInt("chapter") - b.optInt("chapter"); return a.optInt("verse") - b.optInt("verse"); } });
        } else {
            final boolean old = sort.equals("old");
            Collections.sort(shown, new Comparator<JSONObject>() { public int compare(JSONObject a, JSONObject b) { int c = Long.compare(b.optLong("updated", b.optLong("created")), a.optLong("updated", a.optLong("created"))); return old ? -c : c; } });
        }
        TextView cnt = K.text(m, shown.size() + (shown.size() == 1 ? " verse" : " verses"), 12.5f, K.dim(), false); cnt.setPaddingRelative(K.dp(16), K.dp(4), K.dp(16), K.dp(2)); list.addView(cnt);
        int count = 0;
        for (final JSONObject r : shown) {
            if (++count > 400) break;
            String note = r.optString("note").trim();
            List<String> tags = Study.tags(r);
            android.text.SpannableStringBuilder head = new android.text.SpannableStringBuilder(refOf(r));
            head.setSpan(new android.text.style.StyleSpan(android.graphics.Typeface.BOLD), 0, head.length(), 0);
            if (!tags.isEmpty()) { head.append("\n"); int a0 = head.length(); head.append(Study.padChips(tags)); head.setSpan(new android.text.style.RelativeSizeSpan(0.82f), a0, head.length(), 0); }
            LinearLayout row = K.row(m, head, note.length() > 0 ? "✎ " + note : textOf(r), new View.OnClickListener() { public void onClick(View x) { m.openPassage(r.optString("book"), r.optInt("chapter"), Math.max(1, r.optInt("verse")), r.optString("translation")); } });
            List<Integer> cols = Study.colorsOf(r);
            if (cols.isEmpty() && r.has("color")) cols.add(K.color(r.optString("color")));
            if (!cols.isEmpty()) {
                LinearLayout bar = new LinearLayout(m);
                for (int c : cols) { View dot = new View(m); dot.setBackground(K.round(c, 3)); LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(K.dp(22), K.dp(5)); K.margins(lp, 0, 0, K.dp(4), K.dp(4)); bar.addView(dot, lp); }
                row.addView(bar, 0);
            }
            row.setOnLongClickListener(new View.OnLongClickListener() { public boolean onLongClick(View x) { actions(r); return true; } });
            list.addView(row); list.addView(K.divider(m));
        }
        TextView t = K.text(m, T.t("Touch and hold a verse to share, copy or remove it."), 13, K.dim(), false); t.setPaddingRelative(K.dp(16), K.dp(10), K.dp(16), 0); list.addView(t);
    }

    /** 4.5: share, copy, picture or remove */
    void actions(final JSONObject r) {
        final String ref = refOf(r), txt = textOf(r), note = r.optString("note").trim();
        final String words = "“" + txt + "”\n— " + ref + " (" + K.shortBible(r.optString("translation")) + ")" + (note.length() > 0 ? "\n\n" + note : "");
        new Ask(m).setTitle(ref).setItems(K.cx(new String[]{T.t("Open in the Bible"), "☦ " + T.t("The Church Fathers on this verse"), T.t("Share"), T.t("Share as a picture"), T.t("Copy"), T.t("Remove")}), new DialogInterface.OnClickListener() { public void onClick(DialogInterface d, int i) {
            switch (i) {
                case 0: m.openPassage(r.optString("book"), r.optInt("chapter"), Math.max(1, r.optInt("verse")), r.optString("translation")); break;
                case 1: Study.fathersOn(m, r.optString("book"), r.optInt("chapter"), r.optInt("verse"), r.optInt("verse_end")); break; /* 4.17 */
                case 2: Share.text(m, words); break;
                case 3: Share.picture(m, txt, ref); break;
                case 4: K.copy(words); break;
                case 5: remove(r); break;
            }
        } }).show();
    }

    void sharePad(String tag, List<JSONObject> recs) {
        StringBuilder b = new StringBuilder("🗂 " + Study.padName(tag) + "\n");
        for (JSONObject r : recs) if (Study.tags(r).contains(tag)) { b.append("\n“").append(textOf(r)).append("”\n— ").append(refOf(r)).append('\n'); String n = r.optString("note").trim(); if (n.length() > 0) b.append("✎ ").append(n).append('\n'); }
        b.append("\nbiblecorner.com");
        Share.text(m, b.toString());
    }

    void remove(final JSONObject r) {
        new Ask(m).setTitle(T.t("Remove this?")).setMessage(K.bookName(r.optString("book"), r.optString("translation")) + " " + r.optInt("chapter") + K.cv() + r.optInt("verse"))
            .setPositiveButton(T.t("Remove"), new DialogInterface.OnClickListener() { public void onClick(DialogInterface d, int w) { Study.delete(r); } })
            .setNegativeButton(T.t("Cancel"), null).show();
    }

    // ---------- the account ----------
    void account() {
        JSONObject u = Study.user();
        LinearLayout c = new LinearLayout(m); c.setOrientation(LinearLayout.VERTICAL); c.setBackground(K.round(K.card(), 14)); c.setElevation(K.dp(1.5f));
        c.setPaddingRelative(K.dp(16), K.dp(14), K.dp(16), K.dp(14));
        LinearLayout.LayoutParams lp = new LinearLayout.LayoutParams(-1, -2); K.margins(lp, K.dp(12), K.dp(6), K.dp(12), K.dp(4));
        box.addView(c, lp);
        if (u != null) {
            c.addView(K.text(m, u.optString("name", "Signed in"), 18, K.brand(), true));
            String when = Db.get().kv("synced");
            String sub = "Kept in step with My KJT";
            try { if (when != null) sub += " · " + DateFormat.getDateTimeInstance(DateFormat.SHORT, DateFormat.SHORT).format(new Date(Long.parseLong(when) * 1000)); } catch (Throwable t) {}
            c.addView(K.text(m, sub, 14, K.dim(), false));
            int waiting = Study.pending().size();
            if (waiting > 0) c.addView(K.text(m, waiting + T.t(" changes wait for the internet; they go by themselves."), 13, K.dim(), false));
            // 4.26: changes the website refused are kept, never lost; a copy kept at sign-out can be put back
            try { String kr = Db.get().kv("study_rejected"); int nk = kr != null ? new org.json.JSONArray(kr).length() : 0;
                if (nk > 0) c.addView(K.text(m, T.t("Changes kept aside") + " · " + nk, 13, K.dim(), false)); } catch (Throwable t) {}
            if (Study.backupOf(Study.account()) != null) {
                android.widget.Button pb = K.button(m, T.t("Put back my study from before signing out"), false);
                pb.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { K.bg.execute(new Runnable() { public void run() { Study.restoreBackup(); K.ui.post(new Runnable() { public void run() { show(); } }); } }); } });
                c.addView(pb);
            }
            android.widget.Button out = K.button(m, T.t("Sign out"), false);
            out.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { signOut(); } });
            LinearLayout.LayoutParams bp = new LinearLayout.LayoutParams(-2, -2); K.margins(bp, 0, K.dp(10), 0, 0); bp.gravity = Gravity.END;
            c.addView(out, bp);
        } else {
            c.addView(K.text(m, T.t("My KJT account"), 18, K.brand(), true));
            c.addView(K.text(m, T.t("Your bookmarks and notes stay on this phone. Sign in to keep them in step with My KJT on the website and your computer."), 14, K.dim(), false));
            android.widget.Button in = K.button(m, T.t("Sign in"), true);
            in.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { signIn(null); } });
            LinearLayout.LayoutParams bp = new LinearLayout.LayoutParams(-2, -2); K.margins(bp, 0, K.dp(10), 0, 0); bp.gravity = Gravity.END;
            c.addView(in, bp);
        }
    }

    /** 4.81: a lost key or a forgotten password: asked for here; a link comes by e-mail */
    void lost(final String what) {
        final boolean key = what.equals("key"); LinearLayout f = new LinearLayout(m); f.setOrientation(LinearLayout.VERTICAL); f.setPaddingRelative(K.dp(22), K.dp(6), K.dp(22), 0);
        f.addView(K.text(m, T.t(key ? "If you added a recovery e-mail, write it here: a link for a new key will come to it. Your study stays as it is." : "Write your name or your e-mail: a link to choose a new password will come by e-mail."), 14, K.dim(), false));
        final EditText e = new EditText(m); e.setSingleLine(true); e.setHint(T.t(key ? "Your email" : "Name or e-mail")); e.setInputType(InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_VARIATION_EMAIL_ADDRESS); f.addView(e);
        new Ask(m).setTitle(T.t(key ? "Lost your study key?" : "Forgot your password?")).setView(f).setNegativeButton(T.t("Cancel"), null).setPositiveButton(T.t("Send"), new DialogInterface.OnClickListener() { public void onClick(DialogInterface d, int w) {
            final String who = e.getText().toString().trim(); if (who.isEmpty()) return; if (!Net.online()) { K.toast("This needs the internet. Try again when you are connected."); return; }
            K.bg(new K.Work<JSONObject>() { public JSONObject run() throws Exception { return Net.ajax("kjtb_app_lost", null, Net.map("what", what, "who", who, "nonce", Net.info(true).optString("nonce_pw"))); } }, new K.Done<JSONObject>() { public void done(JSONObject r, Throwable x) {
                new Ask(m).setMessage(T.t(r != null && r.optBoolean("success") ? "If it was found, an e-mail is on its way. Look in the spam folder too." : tooMany(r) ? "Too many tries. Please wait an hour and try again." : "The website could not be reached.")).setPositiveButton(T.t("OK"), null).show(); } });
        } }).show();
    }
    static boolean tooMany(JSONObject r) { return r != null && r.optJSONObject("data") != null && "limit".equals(r.optJSONObject("data").optString("code")); }
    /** 4.81: a study of one's own, made here: no e-mail; its key opens it on every device */
    void fresh(String error) {
        LinearLayout f = new LinearLayout(m); f.setOrientation(LinearLayout.VERTICAL); f.setPaddingRelative(K.dp(22), K.dp(6), K.dp(22), 0); if (error != null) f.addView(K.text(m, T.t(error), 14, 0xffc0392b, true));
        f.addView(K.text(m, T.t("Your study, notes and progress follow you on all your devices. No password needed."), 14, K.dim(), false));
        final EditText e = new EditText(m); e.setSingleLine(true); e.setHint(T.t("Your name (optional)")); e.setInputType(InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_FLAG_CAP_WORDS); f.addView(e);
        new Ask(m).setTitle(T.t("Create my study key")).setView(f).setNegativeButton(T.t("Cancel"), null).setPositiveButton(T.t("Create my study key"), new DialogInterface.OnClickListener() { public void onClick(DialogInterface d, int w) {
            final String nm = e.getText().toString().trim(); if (!Net.online()) { fresh("This needs the internet. Try again when you are connected."); return; }
            K.bg(new K.Work<JSONObject>() { public JSONObject run() throws Exception { return Net.ajax("kjtb_app_key_new", null, Net.map("name", nm, "nonce", Net.info(true).optString("nonce_pw"))); } }, new K.Done<JSONObject>() { public void done(JSONObject r, Throwable x) {
                JSONObject o = r == null ? null : r.optJSONObject("data"); final String key = r != null && r.optBoolean("success") && o != null ? o.optString("key") : ""; String code = o == null ? "" : o.optString("code");
                if (key.isEmpty()) { fresh(code.equals("limit") ? "Too many tries. Please wait an hour and try again." : code.equals("closed") ? "New study keys cannot be made at the moment. Please try again later." : code.equals("name") ? "Please choose another name." : "The website could not be reached."); return; }
                LinearLayout b = new LinearLayout(m); b.setOrientation(LinearLayout.VERTICAL); b.setPaddingRelative(K.dp(22), K.dp(8), K.dp(22), 0); TextView t = K.text(m, key, 19, K.brand(), true); t.setTypeface(android.graphics.Typeface.MONOSPACE, android.graphics.Typeface.BOLD); t.setTextIsSelectable(true); t.setTextDirection(View.TEXT_DIRECTION_LTR); b.addView(t);
                b.addView(K.text(m, T.t("Keep it private: anyone with this key can open your study. A lost key cannot be recovered."), 14, K.dim(), false));
                new Ask(m).setTitle(T.t("Your private study key")).setView(b).setCancelable(false).setNeutralButton(T.t("Copy"), new DialogInterface.OnClickListener() { public void onClick(DialogInterface d2, int w2) { K.copy(key); open(key); } }).setPositiveButton(T.t("I have kept it"), new DialogInterface.OnClickListener() { public void onClick(DialogInterface d2, int w2) { open(key); } }).show(); } });
        } }).show();
    }
    void open(String key) { Study.signIn("", "", key, new Study.Done() { public void done(String r) { if (!"ok".equals(r)) signIn(r.equals("net") ? "This needs the internet. Try again when you are connected." : "Signing in did not work. Please try again."); else show(); } }); }

    /** 4.20: the study key is back (the app's own sign-in had only the name and password): a study opens with its key,
        as on the website and in the Linux app; or with the name (or e-mail) and password */
    void signIn(String error) {
        LinearLayout f = new LinearLayout(m); f.setOrientation(LinearLayout.VERTICAL); f.setPaddingRelative(K.dp(22), K.dp(6), K.dp(22), 0);
        if (error != null) { TextView e = K.text(m, T.t(error), 14, 0xffc0392b, true); f.addView(e); }
        f.addView(K.text(m, T.t("Open your study with your study key, or with the name (or e-mail) and password of your account on knowingjesus.today."), 13.5f, K.dim(), false));
        final boolean keyFirst = !"pw".equals(K.get("signin_how", "key"));
        LinearLayout tabs = new LinearLayout(m); tabs.setPaddingRelative(0, K.dp(10), 0, K.dp(4));
        final android.widget.Button tKey = K.button(m, T.t("🔑 Study key"), keyFirst), tPw = K.button(m, T.t("Name and password"), !keyFirst);
        tabs.addView(tKey, new LinearLayout.LayoutParams(0, -2, 1)); tabs.addView(tPw, new LinearLayout.LayoutParams(0, -2, 1));
        f.addView(tabs);
        /* the study key */
        final LinearLayout kb = new LinearLayout(m); kb.setOrientation(LinearLayout.VERTICAL);
        final EditText key = new EditText(m); key.setHint(T.t("Your study key  (KJT-XXXX-XXXX-XXXX-XXXX)")); key.setSingleLine(true);
        key.setInputType(InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_FLAG_CAP_CHARACTERS | InputType.TYPE_TEXT_VARIATION_PASSWORD);
        kb.addView(key);
        TextView lost = K.text(m, T.t("Lost your study key?"), 14, K.accent(), false); lost.setPaddingRelative(0, K.dp(10), 0, K.dp(4));
        lost.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { lost("key"); } });
        kb.addView(lost);
        f.addView(kb);
        /* the name and password */
        final LinearLayout pb = new LinearLayout(m); pb.setOrientation(LinearLayout.VERTICAL);
        final EditText login = new EditText(m); login.setHint(T.t("Name or e-mail")); login.setSingleLine(true); login.setText(K.get("last_login", ""));
        login.setInputType(InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_VARIATION_EMAIL_ADDRESS);
        final EditText pw = new EditText(m); pw.setHint(T.t("Password")); pw.setSingleLine(true); pw.setInputType(InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_VARIATION_PASSWORD);
        pb.addView(login); pb.addView(pw);
        TextView forgot = K.text(m, T.t("Forgot your password?"), 14, K.accent(), false); forgot.setPaddingRelative(0, K.dp(10), 0, K.dp(4));
        forgot.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { lost("pw"); } });
        pb.addView(forgot);
        f.addView(pb);
        TextView reg = K.text(m, T.t("No study key yet? Create one: no email, no password."), 14, K.accent(), false); reg.setPaddingRelative(0, K.dp(8), 0, K.dp(4));
        reg.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { fresh(null); } });
        f.addView(reg);
        final boolean[] useKey = { keyFirst };
        final Runnable showPart = new Runnable() { public void run() {
            kb.setVisibility(useKey[0] ? View.VISIBLE : View.GONE); pb.setVisibility(useKey[0] ? View.GONE : View.VISIBLE);
            tKey.setAlpha(useKey[0] ? 1f : 0.55f); tPw.setAlpha(useKey[0] ? 0.55f : 1f);
            K.put("signin_how", useKey[0] ? "key" : "pw");
        } };
        tKey.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { useKey[0] = true; showPart.run(); key.requestFocus(); } });
        tPw.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { useKey[0] = false; showPart.run(); login.requestFocus(); } });
        showPart.run();
        ScrollView sv = new ScrollView(m); sv.addView(f);
        new Ask(m).setTitle(T.t("Sign in to My KJT")).setView(sv)
            .setPositiveButton(T.t("Sign in"), new DialogInterface.OnClickListener() { public void onClick(DialogInterface d, int w) {
                final boolean byKey = useKey[0];
                String k = key.getText().toString().trim(), l = login.getText().toString().trim(), p = pw.getText().toString();
                String raw = k.toUpperCase(java.util.Locale.ROOT).replaceAll("[^A-Z0-9]", "");
                if (byKey && raw.length() != 16 && raw.length() != 19) { signIn("Please write your study key (KJT-XXXX-XXXX-XXXX-XXXX)."); return; }
                if (!byKey && (l.isEmpty() || p.isEmpty())) { signIn("Please write your name (or e-mail) and password."); return; }
                if (!Net.online()) { K.toast("Signing in needs the internet"); return; }
                if (!byKey) K.put("last_login", l);
                K.toast(T.t("Signing in…"));
                Study.signIn(l, p, byKey ? k : null, new Study.Done() { public void done(String r) {
                    if ("ok".equals(r)) { JSONObject u = Study.user(); K.toast(T.t("Welcome") + (u != null ? ", " + u.optString("name") : "") + T.t(". Your study is kept in step with My KJT.")); show(); }
                    else signIn("wrong".equals(r) ? (byKey ? "That study key was not recognised. Check it and try again." : "The name or the password is not right.") : "limit".equals(r) ? "Too many tries. Please wait a few minutes." : "net".equals(r) ? "The website could not be reached." : "Signing in did not work. Please try again.");
                } });
            } })
            .setNegativeButton(T.t("Cancel"), null).show();
    }

    void signOut() {
        new Ask(m).setTitle(T.t("Sign out?")).setMessage(T.t("Your study stays safe in My KJT on the website. This phone forgets it until you sign in again."))
            .setPositiveButton(T.t("Sign out"), new DialogInterface.OnClickListener() { public void onClick(DialogInterface d, int w) {
                K.bg.execute(new Runnable() { public void run() { Study.signOut(new Runnable() { public void run() { K.toast(T.t("Signed out")); show(); } }); } });
            } })
            .setNegativeButton(T.t("Cancel"), null).show();
    }

    void sync() {
        if (Study.user() == null) { signIn(null); return; }
        K.toast(T.t("Bringing in step…"));
        Study.sync(new Study.Done() { public void done(String r) { K.toast("ok".equals(r) ? "In step with My KJT" : "guest".equals(r) ? "Not signed in" : "The website could not be reached"); show(); } });
    }
}
