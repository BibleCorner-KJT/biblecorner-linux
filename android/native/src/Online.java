/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import org.json.JSONArray;
import org.json.JSONObject;

import java.util.Collections;
import java.util.HashSet;
import java.util.Set;

/** 4.47: a Bible that is not on the phone is read all the same, natively: its list of books, then each book when it is
    opened (from the website, once), kept on the phone for the next time. Downloads still keeps the whole Bible. */
final class Online {
    private static final Set<String> busy = Collections.synchronizedSet(new HashSet<String>());
    private static final Set<String> tried = Collections.synchronizedSet(new HashSet<String>());

    /** may it be asked now (online, not already asked and failed in this session) */
    static boolean can(String tr, String book) { return Net.online() && !tried.contains(tr + "|" + book); }

    static void ensure(final String tr, final String book, final Runnable done) {
        final String key = tr + "|" + book;
        if (!Net.online() || tried.contains(key) || !busy.add(key)) return;
        new Thread() { public void run() {
            boolean ok = false, changed = false;
            try {
                Db db = Db.get();
                if (db.webBooks(tr).isEmpty()) {
                    JSONObject r = Net.ajax("kjtb_data", Net.map("op", "books", "tr", tr), null);
                    JSONArray a = r.optBoolean("success") ? r.optJSONArray("data") : null;
                    if (a != null && a.length() > 0) {
                        JSONArray keep = new JSONArray();
                        for (int i = 0; i < a.length(); i++) { JSONObject b = a.getJSONObject(i); keep.put(new JSONArray().put(b.optString("book_code")).put(b.optString("book", b.optString("book_code")))); }
                        db.setWebBooks(tr, keep.toString()); changed = true;
                    }
                }
                ok = !db.webBooks(tr).isEmpty() || !db.books(tr).isEmpty();
                if (book != null && book.length() > 0 && !db.hasBook(tr, book)) {
                    java.util.List<String[]> wb = db.webBooks(tr); int ord = 0; String name = book;
                    for (int i = 0; i < wb.size(); i++) if (Db.canon(wb.get(i)[0]).equals(Db.canon(book))) { ord = i; name = wb.get(i)[1]; break; }
                    JSONObject rr = Net.ajax("kjtb_data", Net.map("op", "offline_book", "tr", tr, "book", book), null);
                    JSONArray rows = rr.optBoolean("success") ? rr.optJSONArray("data") : null;
                    if (rows != null && rows.length() > 0) { db.putBook(tr, book, name, ord, rows); ok = true; changed = true; } else ok = false;
                }
            } catch (Throwable t) { ok = false; }
            if (!ok || !changed) tried.add(key);   // nothing new: not asked again (no loop)
            busy.remove(key);
            if (done != null) K.ui.post(done);
        } }.start();
    }
}
