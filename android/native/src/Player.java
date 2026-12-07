package today.knowingjesus.biblecorner;

import android.app.AlertDialog;
import android.content.DialogInterface;
import android.content.Intent;
import android.content.res.ColorStateList;
import android.media.AudioAttributes;
import android.media.MediaPlayer;
import android.media.PlaybackParams;
import android.os.Build;
import android.os.PowerManager;
import android.text.TextUtils;
import android.view.Gravity;
import android.view.View;
import android.widget.ImageButton;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.SeekBar;
import android.widget.TextView;

import org.json.JSONArray;
import org.json.JSONObject;

import java.io.File;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/** 4.1 · Listening, in the app itself: the recorded chapters, from the phone when kept, else from the website.
    As in the Linux app and on the website: the verse being read glows and the page follows it; previous / next verse
    and chapter; speed; sleep timer; "Keep listening" (the next chapter follows); the recording (with music or
    reading only); keep a chapter on the phone; the notification's buttons; it goes on with the screen off. */
final class Player {
    static Player live;
    final Main m;
    final LinearLayout view;
    final ImageButton play;
    final TextView title, verseLabel, time;
    final SeekBar seek;
    MediaPlayer mp;
    String tr, book, url, track = ""; int ch, verse, wantVerse;
    final List<int[]> times = new ArrayList<>();   // [verse, start in ms]
    final Map<String, JSONArray> tracks = new HashMap<>();
    boolean active, prepared;
    long sleepAt; boolean sleepChapter;
    static final String[] SPEEDS = {"0.75", "0.9", "1", "1.1", "1.25", "1.5"};

    Player(Main m) {
        this.m = m; final Player old = live; live = this;
        view = new LinearLayout(m); view.setOrientation(LinearLayout.VERTICAL);
        view.setBackgroundColor(K.dark() ? 0xff2a2030 : 0xfff6efe0); view.setPadding(K.dp(4), K.dp(2), K.dp(4), K.dp(2)); view.setElevation(K.dp(6));
        LinearLayout row = new LinearLayout(m); row.setGravity(Gravity.CENTER_VERTICAL);
        row.addView(btn("ic_prev", T.t("Previous verse"), new View.OnClickListener() { public void onClick(View v) { stepVerse(-1); } }), new LinearLayout.LayoutParams(K.dp(40), K.dp(44)));
        play = btn("ic_pause", T.t("Play or pause"), new View.OnClickListener() { public void onClick(View v) { toggle(); } });
        play.setBackground(K.round(0xff3e093f, 22)); play.setImageTintList(ColorStateList.valueOf(0xffffffff));
        LinearLayout.LayoutParams pl = new LinearLayout.LayoutParams(K.dp(44), K.dp(44)); pl.setMargins(K.dp(2), 0, K.dp(2), 0);
        row.addView(play, pl);
        row.addView(btn("ic_next", T.t("Next verse"), new View.OnClickListener() { public void onClick(View v) { stepVerse(1); } }), new LinearLayout.LayoutParams(K.dp(40), K.dp(44)));
        LinearLayout names = new LinearLayout(m); names.setOrientation(LinearLayout.VERTICAL); names.setPadding(K.dp(6), 0, 0, 0);
        title = K.text(m, "", 14, K.fg(), true); title.setSingleLine(true); title.setEllipsize(TextUtils.TruncateAt.END);
        verseLabel = K.text(m, "", 12, K.dim(), false); verseLabel.setSingleLine(true);
        names.addView(title); names.addView(verseLabel);
        names.setOnClickListener(new View.OnClickListener() { public void onClick(View v) { backToVerse(); } });
        row.addView(names, new LinearLayout.LayoutParams(0, -2, 1));
        row.addView(btn("ic_more", T.t("More"), new View.OnClickListener() { public void onClick(View v) { more(); } }), new LinearLayout.LayoutParams(K.dp(40), K.dp(44)));
        row.addView(btn("ic_close", T.t("Stop"), new View.OnClickListener() { public void onClick(View v) { stop(); } }), new LinearLayout.LayoutParams(K.dp(40), K.dp(44)));
        view.addView(row);
        LinearLayout row2 = new LinearLayout(m); row2.setGravity(Gravity.CENTER_VERTICAL);
        seek = new SeekBar(m); seek.setMax(1000);
        seek.setOnSeekBarChangeListener(new SeekBar.OnSeekBarChangeListener() {
            public void onProgressChanged(SeekBar s, int p, boolean user) { if (user && mp != null && prepared) try { mp.seekTo((int) ((long) mp.getDuration() * p / 1000)); } catch (Throwable t) {} }
            public void onStartTrackingTouch(SeekBar s) {}
            public void onStopTrackingTouch(SeekBar s) { try { if (mp != null && prepared) state(mp.isPlaying()); } catch (Throwable t) {} }   // 4.14: the lock screen follows
        });
        time = K.text(m, "", 11.5f, K.dim(), false);
        row2.addView(seek, new LinearLayout.LayoutParams(0, -2, 1)); row2.addView(time);
        view.addView(row2);
        view.setVisibility(View.GONE);
        adopt(old);
        tick();
    }

    /** 4.20: the app's screen was made again (turned, or opened again) while a chapter was being read: this player takes
        the recording over, so its buttons, the notification and Stop still reach it */
    void adopt(Player o) {
        if (o == null || o == this || o.mp == null || !o.active) return;
        mp = o.mp; prepared = o.prepared; tr = o.tr; book = o.book; ch = o.ch; verse = o.verse; wantVerse = o.wantVerse;
        track = o.track; url = o.url; times.addAll(o.times); tracks.putAll(o.tracks); sleepAt = o.sleepAt; sleepChapter = o.sleepChapter;
        o.mp = null; o.active = false; active = true;
        mp.setOnCompletionListener(new MediaPlayer.OnCompletionListener() { public void onCompletion(MediaPlayer p) { ended(); } });
        mp.setOnErrorListener(new MediaPlayer.OnErrorListener() { public boolean onError(MediaPlayer p, int a, int b) { K.toast(T.t("The recording could not be played")); stop(); return true; } });
        title.setText(K.bookName(book, tr) + " " + ch); view.setVisibility(View.VISIBLE);
        play.setImageResource(m.icon(playing() ? "ic_pause" : "ic_play"));
    }

    ImageButton btn(String ic, String desc, View.OnClickListener l) {
        ImageButton b = new ImageButton(m); b.setImageResource(m.icon(ic)); b.setImageTintList(ColorStateList.valueOf(K.brand()));
        b.setBackgroundResource(android.R.drawable.list_selector_background); b.setContentDescription(desc); b.setOnClickListener(l);
        b.setScaleType(ImageView.ScaleType.CENTER);
        return b;
    }

    /** the website's recordings belong to its Bibles; the same Bible under another name plays them too */
    static String atr(String tr) {
        if (tr == null) return "";
        if (tr.matches("(?i)eng-kjv2006|kjv|eng-kjva|sw-KJVA?(1769|2006|PCE)?")) return "eng-kjv";
        if (tr.matches("(?i)sw-ara?svd")) return "arb-vd";
        if (tr.matches("(?i)sw-SpaRV(1909)?")) return "spaRV1909";   // 4.12: the Reina-Valera 1909 from CrossWire plays the Spanish recordings
        if (tr.matches("(?i)sw-Fre(Segond|LSG)")) return "fraLSG";      // and the Louis Segond 1910 the French ones
        return tr;
    }

    File local(String tr, String track, String book, int ch) { return Db.get().file("audio/" + atr(tr) + (track.length() > 0 ? "-" + track : "") + "/" + book + "/" + ch + ".mp3"); }

    /** the recordings that have this chapter */
    List<JSONObject> tracksOf(String tr, String book, int ch) {
        List<JSONObject> out = new ArrayList<>();
        JSONArray a = tracks.get(atr(tr)); if (a == null) return out;
        for (int i = 0; i < a.length(); i++) {
            JSONObject t = a.optJSONObject(i); if (t == null) continue;
            JSONObject chs = t.optJSONObject("chapters");
            JSONArray l = chs == null ? null : chs.optJSONArray(Db.canon(book)); if (l == null && chs != null) l = chs.optJSONArray(book);
            if (l == null) continue;
            for (int j = 0; j < l.length(); j++) if (l.optInt(j) == ch) { out.add(t); break; }
        }
        return out;
    }

    void chapter(String tr, String book, int ch) { chapter(tr, book, ch, 0); }

    void chapter(final String tr, final String book, final int ch, final int fromVerse) {
        this.tr = tr; this.book = book; this.ch = ch; this.wantVerse = fromVerse; verse = 0; times.clear(); url = null;
        title.setText(K.bookName(book, tr) + " " + ch); verseLabel.setText("…");
        active = true; view.setVisibility(View.VISIBLE);
        K.bg(new K.Work<JSONObject>() { public JSONObject run() throws Exception {
            String a = atr(tr);
            if (!tracks.containsKey(a) && Net.online()) {
                try { JSONObject r = Net.ajax("kjtb_audio", Net.map("tr", a), null); JSONObject d = r.optJSONObject("data"); JSONArray ta = d != null ? d.optJSONArray("tracks") : null; if (ta != null && ta.length() > 0) tracks.put(a, ta); /* 4.12: "no recordings" is asked again next time (recordings added later are found) */ } catch (Throwable t) {}
            }
            List<JSONObject> ts = tracksOf(tr, book, ch);
            String want = K.get("audio_track", ""); track = ts.isEmpty() ? want : ts.get(0).optString("id");
            for (JSONObject t : ts) if (t.optString("id").equals(want)) track = want;
            File f = local(tr, track, book, ch);
            if (!f.exists()) { File g = local(tr, "", book, ch); if (g.exists()) f = g; }
            if (f.exists()) return new JSONObject().put("file", f.getPath()).put("v", timesOf(new File(f.getPath().replace(".mp3", ".json"))));
            if (!Net.online()) return new JSONObject().put("error", "net");
            JSONObject r = Net.ajax("kjtb_audio", Net.map("tr", a, "book", book, "ch", "" + ch, "track", track), null);
            JSONObject d = r.optJSONObject("data");
            return r.optBoolean("success") && d != null && d.optString("url").length() > 0 ? d : new JSONObject().put("error", "none");
        } }, new K.Done<JSONObject>() { public void done(JSONObject d, Throwable e) {
            if (!tr.equals(Player.this.tr) || !book.equals(Player.this.book) || ch != Player.this.ch) return;
            if (e != null || d == null || "net".equals(d.optString("error"))) { K.toast("Listening needs the internet, or the chapter kept on the phone"); stop(); return; }
            if (d.has("error")) { K.toast("There is no recording of this chapter in this Bible yet"); stop(); return; }
            JSONArray v = d.optJSONArray("v");
            if (v != null) for (int i = 0; i < v.length(); i++) { JSONArray x = v.optJSONArray(i); if (x != null && x.length() > 1) times.add(new int[]{x.optInt(0), (int) (x.optDouble(1) * 1000)}); }
            url = d.optString("url", null);
            start(d.has("file") ? d.optString("file") : url);
        } });
    }

    JSONArray timesOf(File f) {
        try { String s = Db.get().readText(f.getPath().substring(Db.get().files.getPath().length() + 1)); return s == null ? null : new JSONObject(s).optJSONArray("v"); } catch (Throwable t) { return null; }
    }

    void start(String src) {
        try {
            release();
            prepared = false;
            mp = new MediaPlayer(); current = mp;
            mp.setAudioAttributes(new AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_MEDIA).setContentType(AudioAttributes.CONTENT_TYPE_SPEECH).build());
            mp.setWakeMode(m, PowerManager.PARTIAL_WAKE_LOCK);
            mp.setDataSource(src);
            mp.setOnPreparedListener(new MediaPlayer.OnPreparedListener() { public void onPrepared(MediaPlayer p) {
                prepared = true;
                int at = 0;
                if (wantVerse > 1) { for (int[] t : times) if (t[0] == wantVerse) at = t[1]; }
                else { try { JSONObject s = new JSONObject(K.get("listen_place", "{}")); if (s.optString("tr").equals(tr) && s.optString("book").equals(book) && s.optInt("ch") == ch && s.optBoolean("resume")) at = s.optInt("ms"); } catch (Throwable t) {} }
                if (at > 0) p.seekTo(at);
                speed(p);
                p.start(); state(true);
            } });
            mp.setOnCompletionListener(new MediaPlayer.OnCompletionListener() { public void onCompletion(MediaPlayer p) { ended(); } });
            mp.setOnErrorListener(new MediaPlayer.OnErrorListener() { public boolean onError(MediaPlayer p, int a, int b) { K.toast(T.t("The recording could not be played")); stop(); return true; } });
            mp.prepareAsync();
        } catch (Throwable t) { K.toast(T.t("The recording could not be played")); stop(); }
    }

    void speed(MediaPlayer p) {
        if (Build.VERSION.SDK_INT < 23) return;
        try { boolean was = p.isPlaying(); PlaybackParams pp = p.getPlaybackParams(); pp.setSpeed(K.getf("audio_rate", 1f)); pp.setPitch(1f); p.setPlaybackParams(pp); if (!was) p.pause(); } catch (Throwable t) {}
    }

    boolean playing() { try { return mp != null && prepared && mp.isPlaying(); } catch (Throwable t) { return false; } }

    void toggle() {
        if (mp == null || !prepared) { if (tr != null) chapter(tr, book, ch); return; }
        try { if (mp.isPlaying()) { mp.pause(); state(false); keepPlace(true); } else { mp.start(); state(true); } } catch (Throwable t) {}
    }

    /** from the notification and the headset buttons; true when the app's own player took it */
    static boolean control(final String a) {
        final Player p = live;
        if (p == null || !p.active) return false;
        K.ui.post(new Runnable() { public void run() {
            /* 4.20: "play" only plays and "pause" only pauses (both used to toggle: a pause from the notification, the lock
               screen or a headset could start the reading again) */
            if ("toggle".equals(a)) p.toggle();
            else if ("play".equals(a)) { if (!p.playing()) p.toggle(); }
            else if ("pause".equals(a)) { if (p.playing()) p.toggle(); }
            else if ("next".equals(a)) p.stepChapter(1);
            else if ("prev".equals(a)) p.stepChapter(-1);
            else if ("close".equals(a) || "stop".equals(a)) p.stop();
        } });
        return true;
    }

    /** 4.14: the bar on the lock screen and in the notification: go to a moment of the chapter, or 10 seconds back or on */
    static void seekTo(final long ms) {
        final Player p = live; if (p == null || !p.active) return;
        K.ui.post(new Runnable() { public void run() { if (p.mp != null && p.prepared) try { p.mp.seekTo((int) Math.max(0, ms)); p.state(p.mp.isPlaying()); } catch (Throwable t) {} } });
    }
    static void skip(final long d) {
        final Player p = live; if (p == null || !p.active) return;
        K.ui.post(new Runnable() { public void run() { if (p.mp != null && p.prepared) try { seekTo(Math.min(p.mp.getDuration() - 500, p.mp.getCurrentPosition() + d)); } catch (Throwable t) {} } });
    }

    /** where a tap on the notification goes */
    static Class<?> target() { return Main.class; }   // 4.4: always the app

    void stepVerse(int d) {
        if (!prepared || times.isEmpty()) return;
        int idx = 0; for (int i = 0; i < times.size(); i++) if (times.get(i)[0] == verse) idx = i;
        try { if (d < 0 && mp.getCurrentPosition() - times.get(idx)[1] > 2000) d = 0; } catch (Throwable t) {}
        int j = Math.max(0, Math.min(times.size() - 1, idx + d));
        try { mp.seekTo(times.get(j)[1] + 10); state(mp.isPlaying()); } catch (Throwable t) {}
        BiblePage bp = m.bible(); if (bp != null) bp.awayUntil = 0;
    }

    void stepChapter(int d) {
        if (tr == null) return;
        String[] n = nextChapter(d);
        if (n == null) return;
        BiblePage bp = m.bible();
        if (bp != null && bp.book.equals(book) && bp.ch == ch) bp.go(n[0], Integer.parseInt(n[1]), 0);
        chapter(tr, n[0], Integer.parseInt(n[1]));
    }

    String[] nextChapter(int d) {
        List<Integer> chs = Db.get().chapters(tr, book);
        if (chs.contains(ch + d)) return new String[]{book, "" + (ch + d)};
        List<String[]> bks = Db.get().books(tr);
        for (int i = 0; i < bks.size(); i++) if (bks.get(i)[0].equals(book)) {
            int j = i + d; if (j < 0 || j >= bks.size()) return null;
            List<Integer> c = Db.get().chapters(tr, bks.get(j)[0]); if (c.isEmpty()) return null;
            return new String[]{bks.get(j)[0], "" + (d > 0 ? c.get(0) : c.get(c.size() - 1))};
        }
        return null;
    }

    void ended() {
        keepPlace(false);
        if (sleepChapter) { sleepChapter = false; stop(); return; }
        if (!K.get("audio_keep", "1").equals("1")) { state(false); return; }
        stepChapter(1);
    }

    /** the notification with its buttons, which keeps the sound going with the screen off */
    void state(boolean playing) {
        play.setImageResource(m.icon(playing ? "ic_pause" : "ic_play"));
        try {
            Intent it = new Intent(m, MediaService.class);
            it.setAction(MediaService.SHOW); it.putExtra("title", title.getText().toString() + (verse > 0 ? ":" + verse : "")); it.putExtra("playing", playing);
            if (mp != null && prepared) try { it.putExtra("pos", (long) mp.getCurrentPosition()); it.putExtra("dur", (long) mp.getDuration()); it.putExtra("speed", K.getf("audio_rate", 1f)); } catch (Throwable t) {}   // 4.14: the bar on the lock screen
            if (playing && !MediaService.foreground) { if (Build.VERSION.SDK_INT >= 26) m.startForegroundService(it); else m.startService(it); }
            else if (MediaService.running || playing) m.startService(it);
        } catch (Throwable t) {}
    }

    /** 4.20: the one recording that plays, whichever screen started it: a new chapter, Stop, closing the notification or
        closing the app always stops this one (before, a recording started before the app's screen was made again went
        on playing with no player left to stop it) */
    static MediaPlayer current;
    static void stopAll() {
        final Player p = live;
        MediaPlayer c = current;
        if (p != null && p.active && c != null && c == p.mp) { K.ui.post(new Runnable() { public void run() { p.stop(); } }); return; }   // its own Stop keeps the place
        current = null;
        if (c != null) { try { c.stop(); } catch (Throwable t) {} try { c.release(); } catch (Throwable t) {} }
    }
    void release() {
        if (mp != null) { if (current == mp) current = null; try { mp.release(); } catch (Throwable t) {} mp = null; prepared = false; }
        MediaPlayer c = current; current = null;
        if (c != null) { try { c.release(); } catch (Throwable t) {} }
    }

    void stop() {
        if (prepared) keepPlace(true);
        release(); active = false; view.setVisibility(View.GONE); verse = 0; sleepAt = 0; sleepChapter = false;
        BiblePage bp = m.bible(); if (bp != null) bp.reading(0);
        try { Intent it = new Intent(m, MediaService.class); it.setAction(MediaService.STOP); m.startService(it); } catch (Throwable t) {}
    }

    /** "Continue where you stopped" */
    void keepPlace(boolean resume) {
        try { K.put("listen_place", new JSONObject().put("tr", tr).put("book", book).put("ch", ch).put("ms", mp != null && prepared ? mp.getCurrentPosition() : 0).put("resume", resume).toString()); } catch (Throwable t) {}
    }

    void backToVerse() { BiblePage bp = m.bible(); if (bp == null || verse == 0) return; bp.awayUntil = 0; if (!bp.book.equals(book) || bp.ch != ch) bp.go(book, ch, 0); bp.reading(verse); }

    String fmt(int ms) { int s = ms / 1000; return (s / 60) + ":" + (s % 60 < 10 ? "0" : "") + (s % 60); }

    void tick() {
        K.ui.postDelayed(new Runnable() { public void run() {
            try {
                if (mp != null && prepared && active) {
                    int pos = mp.getCurrentPosition(), dur = mp.getDuration();
                    if (dur > 0) { seek.setProgress((int) (1000L * pos / dur)); time.setText(fmt(pos) + " / " + fmt(dur)); }
                    if (!times.isEmpty()) {
                        int v = times.get(0)[0];
                        for (int[] t : times) { if (t[1] <= pos + 150) v = t[0]; else break; }
                        if (v != verse) {
                            verse = v; verseLabel.setText("verse " + v + (sleepAt > 0 ? " · ☾ " + Math.max(1, (sleepAt - System.currentTimeMillis()) / 60000) + " min" : sleepChapter ? " · ☾" : ""));
                            BiblePage bp = m.bible(); if (bp != null && bp.book.equals(book) && bp.ch == ch && bp.tr.equals(tr)) bp.reading(v);
                            if (MediaService.running) state(mp.isPlaying());   // 4.14: the verse and the bar on the lock screen keep up
                        }
                    } else verseLabel.setText(K.bibleName(tr));
                    if (sleepAt > 0 && System.currentTimeMillis() >= sleepAt) { sleepAt = 0; stop(); }
                    if (mp != null && mp.isPlaying() && (System.currentTimeMillis() / 1000) % 5 == 0) keepPlace(true);
                }
            } catch (Throwable t) {}
            tick();
        } }, 300);
    }

    // ---------- more: the recording, speed, sleep timer, keep listening, follow along, keep on the phone ----------
    void more() {
        final List<String> items = new ArrayList<>(); final List<Runnable> acts = new ArrayList<>();
        final List<JSONObject> ts = tracksOf(tr, book, ch);
        if (ts.size() > 1) for (final JSONObject t : ts) {
            items.add((t.optString("id").equals(track) ? "✓ " : "    ") + "Recording: " + t.optString("label"));
            acts.add(new Runnable() { public void run() { K.put("audio_track", t.optString("id")); chapter(tr, book, ch, verse); } });
        }
        items.add("Speed: " + K.getf("audio_rate", 1f) + "×"); acts.add(new Runnable() { public void run() { speedMenu(); } });
        items.add(T.t("Sleep timer") + (sleepAt > 0 || sleepChapter ? " (on)" : "")); acts.add(new Runnable() { public void run() { sleepMenu(); } });
        final boolean keep = K.get("audio_keep", "1").equals("1");
        items.add((keep ? "✓ " : "    ") + "Keep listening (the next chapter follows)"); acts.add(new Runnable() { public void run() { K.put("audio_keep", keep ? "0" : "1"); } });
        final boolean follow = K.get("audio_follow", "1").equals("1");
        items.add((follow ? "✓ " : "    ") + "Follow along in the Bible"); acts.add(new Runnable() { public void run() { K.put("audio_follow", follow ? "0" : "1"); } });
        if (url != null) { items.add("Keep this chapter on the phone"); acts.add(new Runnable() { public void run() { keepChapter(); } }); }
        new AlertDialog.Builder(m).setTitle(title.getText()).setItems(items.toArray(new String[0]), new DialogInterface.OnClickListener() { public void onClick(DialogInterface d, int i) { acts.get(i).run(); } }).show();
    }

    void speedMenu() {
        String[] l = new String[SPEEDS.length]; for (int i = 0; i < l.length; i++) l[i] = SPEEDS[i] + "×";
        new AlertDialog.Builder(m).setTitle(T.t("Speed")).setItems(l, new DialogInterface.OnClickListener() { public void onClick(DialogInterface d, int i) {
            K.putf("audio_rate", Float.parseFloat(SPEEDS[i])); if (mp != null && prepared) { speed(mp); state(mp.isPlaying()); }
        } }).show();
    }

    void sleepMenu() {
        final String[] l = {T.t("Off"), "At the end of this chapter", "15 minutes", "30 minutes", "60 minutes"};
        new AlertDialog.Builder(m).setTitle(T.t("Sleep timer")).setItems(l, new DialogInterface.OnClickListener() { public void onClick(DialogInterface d, int i) {
            sleepAt = 0; sleepChapter = false;
            if (i == 1) sleepChapter = true; else if (i > 1) sleepAt = System.currentTimeMillis() + (i == 2 ? 15 : i == 3 ? 30 : 60) * 60000L;
            verse = -1;   // the label is written again
        } }).show();
    }

    void keepChapter() {
        if (url == null || tr == null) return;
        final String u = url, t = tr, b = book, tk = track; final int c = ch; final List<int[]> tm = new ArrayList<>(times);
        K.toast(T.t("Keeping the recording…"));
        K.bg(new K.Work<Boolean>() { public Boolean run() throws Exception {
            String rel = local(t, tk, b, c).getPath().substring(Db.get().files.getPath().length() + 1);
            // 4.26: the recording and its timing are kept together, or neither (the timing first: the recording is what is looked for)
            byte[] mp3 = Net.get(u, null, 180000, true);
            Dl.good("x.mp3", mp3);
            JSONArray v = new JSONArray(); for (int[] x : tm) v.put(new JSONArray().put(x[0]).put(x[1] / 1000.0));
            Db.get().writeFile(rel.replace(".mp3", ".json"), new JSONObject().put("v", v).toString().getBytes("UTF-8"));
            Db.get().writeFile(rel, mp3);
            return true;
        } }, new K.Done<Boolean>() { public void done(Boolean r, Throwable e) {
            K.toast(e == null ? T.t("Kept on the phone: ") + K.bookName(b, t) + " " + c : T.t("Could not keep the recording"));
        } });
    }
}
