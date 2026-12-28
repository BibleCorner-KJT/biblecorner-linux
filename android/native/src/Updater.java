/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.pm.PackageInstaller;
import android.net.Uri;
import android.os.Build;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;

/* 2.0: a new version of the app, from the website, installed from inside the app. Android asks the person to
   confirm (and, the first time, to allow Bible Corner to install updates). Only files from Bible Corner's own
   website, signed with the same key as this app, can be installed over it.
   4.14: moved into the app's own code; the download shows how far it has come (a bar in the app with the
   megabytes, and the same in the notifications, so it can be followed with the app closed). */
public class Updater extends BroadcastReceiver {
    static final String DONE = "today.knowingjesus.biblecorner.INSTALLED";
    static final int NID = 63;
    static volatile boolean busy = false, asked = false;   // asked: by you (the download then goes on with the screen off)
    static volatile int pct = -1;
    /** the app's bar: percent (0-100, or -1 while the size is not known), bytes so far, all bytes; "ask", "fail" when it ends */
    interface Watch { void progress(int pct, long got, long len); void end(String how); }
    static volatile Watch watch;
    /** 4.26: the fingerprint (SHA-256) of the new version, from the website, when it gives one */
    static volatile String sha = "";

    static boolean ours(String host) {
        if (host == null) return false;
        host = host.toLowerCase(java.util.Locale.ROOT);
        String site = ""; try { site = Uri.parse(Net.site()).getHost(); } catch (Throwable t) {}
        return host.equals(site) || host.endsWith("knowingjesus.today") || host.endsWith("biblecorner.com") || host.endsWith("mybiblecorner.com");
    }

    static void note(Context c, int pct, long got, long len, String text) {
        try {
            NotificationManager nm = (NotificationManager) c.getSystemService(Context.NOTIFICATION_SERVICE);
            if (Build.VERSION.SDK_INT >= 26) { NotificationChannel ch = new NotificationChannel("update", T.t("Updates"), NotificationManager.IMPORTANCE_LOW); ch.setShowBadge(false); nm.createNotificationChannel(ch); }
            if (text == null && pct > 100) { nm.cancel(NID); return; }
            Notification.Builder n = Build.VERSION.SDK_INT >= 26 ? new Notification.Builder(c, "update") : new Notification.Builder(c);
            n.setSmallIcon(android.R.drawable.stat_sys_download).setContentTitle(T.t("Downloading the new version…")).setOnlyAlertOnce(true).setShowWhen(false);
            if (text != null) { n.setContentTitle(text).setSmallIcon(android.R.drawable.stat_sys_download_done).setOngoing(false).setAutoCancel(true); }
            else { n.setOngoing(true).setProgress(100, Math.max(0, pct), pct < 0).setContentText(mb(got) + (len > 0 ? " / " + mb(len) : "")); }
            Intent open = new Intent(c, Main.class); open.setFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP | Intent.FLAG_ACTIVITY_REORDER_TO_FRONT);
            n.setContentIntent(PendingIntent.getActivity(c, 64, open, PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT));
            nm.notify(NID, n.build());
        } catch (Throwable t) {}
    }
    static String mb(long b) { return String.format(java.util.Locale.US, "%.1f MB", b / 1048576.0); }

    static void tell(final int pct, final long got, final long len, final String end) {
        final Watch w = watch; if (w == null) return;
        K.ui.post(new Runnable() { public void run() { try { if (end != null) w.end(end); else w.progress(pct, got, len); } catch (Throwable t) {} } });
    }

    /** 4.34: as KJT Finance: once Bible Corner installed itself (Android 12 and newer), its next updates need no tap.
        The new version is downloaded quietly and installed when you leave the app (never while you read). */
    static volatile int waiting = -1;
    /** 4.40: the newest version the website offers (Settings › Updates shows it; "Install now") */
    static volatile String availVer = "", availUrl = "";
    static void offer(String ver, String url, String fingerprint) { availVer = ver == null ? "" : ver; availUrl = url == null ? "" : url; sha = fingerprint == null ? "" : fingerprint; }
    static volatile String waitingVer = "";
    @SuppressWarnings("deprecation")
    static boolean silentOk(Context c) {
        if (Build.VERSION.SDK_INT < 31) return false;
        try { return c.getPackageName().equals(c.getPackageManager().getInstallerPackageName(c.getPackageName())); } catch (Throwable t) { return false; }
    }
    /** 4.34: how many of the app's screens are open; none: the app was left (moving between its own screens is not leaving) */
    static volatile int started = 0;
    static boolean watching = false;
    static void watchApp(android.app.Application app) {
        if (watching) return; watching = true;
        app.registerActivityLifecycleCallbacks(new android.app.Application.ActivityLifecycleCallbacks() {
            public void onActivityStarted(android.app.Activity a) { started++; }
            public void onActivityStopped(final android.app.Activity a) {
                started = Math.max(0, started - 1);
                if (started == 0 && waiting >= 0) K.ui.postDelayed(new Runnable() { public void run() { if (started == 0) commitWaiting(a); } }, 1500);
            }
            public void onActivityCreated(android.app.Activity a, android.os.Bundle b) {}
            public void onActivityResumed(android.app.Activity a) {}
            public void onActivityPaused(android.app.Activity a) {}
            public void onActivitySaveInstanceState(android.app.Activity a, android.os.Bundle b) {}
            public void onActivityDestroyed(android.app.Activity a) {}
        });
    }

    /** the app was left: the waiting new version is installed now */
    static void commitWaiting(Context ctx) {
        final int id = waiting; if (id < 0) return;
        waiting = -1;
        final Context c = ctx.getApplicationContext();
        try {
            PackageInstaller.Session s = c.getPackageManager().getPackageInstaller().openSession(id);
            Intent done = new Intent(c, Updater.class); done.setAction(DONE);
            PendingIntent back = PendingIntent.getBroadcast(c, 62, done, (Build.VERSION.SDK_INT >= 31 ? 0x02000000 : 0) | PendingIntent.FLAG_UPDATE_CURRENT);
            s.commit(back.getIntentSender()); s.close();
        } catch (Throwable t) {}
    }

    static volatile String lastVer = "";
    static String waitingVerShown() { return lastVer.length() > 0 ? lastVer : availVer; }
    static void start(final Context ctx, final String url) { start(ctx, url, false, ""); }
    static void start(final Context ctx, final String url, final boolean quiet, final String ver) {
        if (busy || waiting >= 0) return;
        Uri u; try { u = Uri.parse(url); } catch (Throwable t) { return; }
        if (u == null || !"https".equals(u.getScheme()) || !ours(u.getHost()) || u.getPath() == null || !u.getPath().endsWith(".apk")) { tell(0, 0, 0, "fail"); return; }
        busy = true; asked = !quiet; pct = -1;
        final Context c = ctx.getApplicationContext();
        // sessions left from an earlier start (the app was closed before it could install) go away
        try { PackageInstaller pi0 = c.getPackageManager().getPackageInstaller(); for (PackageInstaller.SessionInfo si : pi0.getMySessions()) try { pi0.abandonSession(si.getSessionId()); } catch (Throwable x) {} } catch (Throwable t) {}
        if (!quiet) { note(c, -1, 0, 0, null); tell(-1, 0, 0, null); }
        if (asked) DownloadService.show(c);
        new Thread() { public void run() {
            PackageInstaller.Session s = null; java.io.File tmp = null; boolean bad = false;
            try {
                // 4.26: the file is first kept in the app's own folder and checked: its fingerprint (when the website
                // gives one), that it is Bible Corner (the same name), a newer version, and signed with the same key.
                // 4.50: cut off, it goes on from where it was, now or the next time
                String want = sha == null ? "" : sha.replaceAll("[^0-9a-fA-F]", "").toLowerCase(java.util.Locale.ROOT);
                String mine = "update-" + (want.length() == 64 ? want.substring(0, 16) : Integer.toHexString((url + ver).hashCode())) + ".apk";
                java.io.File[] old = c.getCacheDir().listFiles(); if (old != null) for (java.io.File o : old) if (o.getName().startsWith("update") && o.getName().endsWith(".apk") && !o.getName().equals(mine)) o.delete();
                tmp = new java.io.File(c.getCacheDir(), mine);
                byte[] buf = new byte[65536]; int n; long len = 0; int tries = 0;
                while (true) {
                    long got = tmp.length();
                    try {
                        HttpURLConnection h = (HttpURLConnection) new URL(url).openConnection();
                        h.setConnectTimeout(20000); h.setReadTimeout(30000);
                        h.setRequestProperty("User-Agent", "BibleCornerApp/" + Main.VER);
                        h.setRequestProperty("Accept-Encoding", "identity");
                        if (got > 0) h.setRequestProperty("Range", "bytes=" + got + "-");
                        int code = h.getResponseCode();
                        if (code == 416) { if (want.length() == 64 && tries == 0) { len = got; break; } tmp.delete(); throw new Exception("range"); }
                        if (code != 200 && code != 206) throw new Exception("http " + code);
                        if (code == 200) got = 0;
                        if (code == 206 && !("" + h.getHeaderField("Content-Range")).startsWith("bytes " + got + "-")) { tmp.delete(); throw new Exception("range"); }
                        long more = h.getContentLength(); len = more > 0 ? got + more : 0;
                        InputStream in = h.getInputStream(); OutputStream fo = new java.io.FileOutputStream(tmp, got > 0);
                        int last = -2; long lastAt = 0;
                        try { while ((n = in.read(buf)) > 0) {
                            fo.write(buf, 0, n); got += n;
                            int p = len > 0 ? (int) (got * 100 / len) : -1; long now = System.currentTimeMillis(); pct = p;
                            if (!quiet && (p != last || now - lastAt > 700)) { last = p; lastAt = now; tell(p, got, len, null); note(c, p, got, len, null); }
                        } } finally { try { in.close(); } catch (Throwable x) {} fo.close(); }
                        if (len > 0 && got != len) throw new Exception("incomplete");
                        break;
                    } catch (Exception e) {
                        if (("" + e.getMessage()).startsWith("http 4") || (++tries > (quiet ? 3 : 40))) throw e;
                        Thread.sleep(Math.min(15000, 2000L * tries));
                    }
                }
                bad = true;   // a whole file that does not pass the checks below is thrown away
                java.security.MessageDigest md = java.security.MessageDigest.getInstance("SHA-256");
                InputStream ri = new java.io.FileInputStream(tmp); while ((n = ri.read(buf)) > 0) md.update(buf, 0, n); ri.close();
                StringBuilder hx = new StringBuilder(); for (byte b : md.digest()) hx.append(String.format("%02x", b));
                if (want.length() == 64 && !want.equals(hx.toString())) throw new Exception("fingerprint");
                check(c, tmp);
                PackageInstaller pi = c.getPackageManager().getPackageInstaller();
                PackageInstaller.SessionParams sp = new PackageInstaller.SessionParams(PackageInstaller.SessionParams.MODE_FULL_INSTALL);
                sp.setAppPackageName(c.getPackageName());
                // 4.34: Android 12 and newer: no tap needed once Bible Corner installed itself (USER_ACTION_NOT_REQUIRED)
                if (Build.VERSION.SDK_INT >= 31) try { sp.getClass().getMethod("setRequireUserAction", int.class).invoke(sp, 2); } catch (Throwable x) {}
                int id = pi.createSession(sp);
                s = pi.openSession(id);
                InputStream fi = new java.io.FileInputStream(tmp); OutputStream out = s.openWrite("app.apk", 0, tmp.length());
                while ((n = fi.read(buf)) > 0) out.write(buf, 0, n);
                fi.close(); s.fsync(out); out.close();
                tmp.delete();
                if (quiet) {   // installed when the app is left
                    s.close(); s = null; waiting = id; waitingVer = ver; lastVer = ver; busy = false; asked = false; Dl.tell(true);
                    K.ui.post(new Runnable() { public void run() {
                        if (started == 0) commitWaiting(c);   // the app was already left
                        // 4.40: nothing interrupts the reading: 4.41: the bar at the top says it is ready
                        if (Main.live != null) Main.live.updBar();
                    } });
                    return;
                }
                Intent done = new Intent(c, Updater.class); done.setAction(DONE);
                PendingIntent back = PendingIntent.getBroadcast(c, 62, done, (Build.VERSION.SDK_INT >= 31 ? 0x02000000 : 0) | PendingIntent.FLAG_UPDATE_CURRENT);
                s.commit(back.getIntentSender());
                s.close(); s = null;
                note(c, 101, 0, 0, null); tell(100, len, len, "ask");
            } catch (Throwable t) {
                try { if (s != null) s.abandon(); } catch (Throwable x) {}
                if (bad && tmp != null) try { tmp.delete(); } catch (Throwable x) {}   // 4.50: what came of a good file is kept
                if (!quiet) { note(c, 0, 0, 0, T.t("The new version could not be downloaded")); tell(0, 0, 0, "fail"); }
            }
            busy = false; asked = false; Dl.tell(true); if (Main.live != null) Main.live.updBar();
        } }.start();
    }

    /** the downloaded file must be Bible Corner itself, newer than this one, and signed with the same key */
    @SuppressWarnings("deprecation")
    static void check(Context c, java.io.File f) throws Exception {
        android.content.pm.PackageManager pm = c.getPackageManager();
        int flags = Build.VERSION.SDK_INT >= 28 ? android.content.pm.PackageManager.GET_SIGNING_CERTIFICATES : android.content.pm.PackageManager.GET_SIGNATURES;
        android.content.pm.PackageInfo nw = pm.getPackageArchiveInfo(f.getPath(), flags);
        android.content.pm.PackageInfo me = pm.getPackageInfo(c.getPackageName(), flags);
        if (nw == null || !c.getPackageName().equals(nw.packageName)) throw new Exception("not KJT Bible Corner");
        long nv = Build.VERSION.SDK_INT >= 28 ? nw.getLongVersionCode() : nw.versionCode, mv = Build.VERSION.SDK_INT >= 28 ? me.getLongVersionCode() : me.versionCode;
        if (nv <= mv) throw new Exception("not newer");
        java.util.Set<String> a = sigs(nw), b = sigs(me);
        if (a.isEmpty() || !b.containsAll(a) || !a.containsAll(b)) throw new Exception("another key");
    }
    @SuppressWarnings("deprecation")
    static java.util.Set<String> sigs(android.content.pm.PackageInfo p) {
        java.util.Set<String> out = new java.util.HashSet<>();
        android.content.pm.Signature[] s = null;
        if (Build.VERSION.SDK_INT >= 28 && p.signingInfo != null) s = p.signingInfo.hasMultipleSigners() ? p.signingInfo.getApkContentsSigners() : p.signingInfo.getSigningCertificateHistory();
        if (s == null) s = p.signatures;
        if (s != null) for (android.content.pm.Signature x : s) out.add(x.toCharsString());
        return out;
    }

    @Override
    public void onReceive(Context c, Intent i) {
        int st = i.getIntExtra(PackageInstaller.EXTRA_STATUS, -999);
        if (st == PackageInstaller.STATUS_PENDING_USER_ACTION) {
            Intent confirm = i.getParcelableExtra(Intent.EXTRA_INTENT);
            if (confirm != null) {
                confirm.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                if (started > 0) { try { c.startActivity(confirm); } catch (Throwable t) {} }
                else {   // 4.34: the app was left (the first time Android still asks): a notification to tap
                    try {
                        NotificationManager nm = (NotificationManager) c.getSystemService(Context.NOTIFICATION_SERVICE);
                        if (Build.VERSION.SDK_INT >= 26) { NotificationChannel ch = new NotificationChannel("update", T.t("Updates"), NotificationManager.IMPORTANCE_DEFAULT); nm.createNotificationChannel(ch); }
                        Notification.Builder n = Build.VERSION.SDK_INT >= 26 ? new Notification.Builder(c, "update") : new Notification.Builder(c);
                        n.setSmallIcon(android.R.drawable.stat_sys_download_done).setContentTitle("KJT Bible Corner " + waitingVerShown()).setContentText(T.t("Install now")).setAutoCancel(true)
                         .setContentIntent(PendingIntent.getActivity(c, 65, confirm, PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT));
                        nm.notify(NID, n.build());
                    } catch (Throwable t) {}
                }
            }
        } else if (st != PackageInstaller.STATUS_SUCCESS) { note(c, 0, 0, 0, T.t("The new version could not be installed")); tell(0, 0, 0, "fail"); }
    }
}
