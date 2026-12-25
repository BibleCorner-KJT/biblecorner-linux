/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.app.Service;
import android.content.Context;
import android.content.Intent;
import android.graphics.drawable.Icon;
import android.net.wifi.WifiManager;
import android.os.Build;
import android.os.IBinder;
import android.os.PowerManager;

/** 4.50 \u00b7 While something is downloaded (Dl) or a new version comes that you asked for (Updater): a notification with the
    progress and a Stop button. It keeps the phone's processor and Wi-Fi awake, so the download goes on with the screen off
    or another app open. It ends by itself. (Before, the app's own code never started it: Android froze the download.) */
public class DownloadService extends Service {
    static final String STOP = "today.knowingjesus.biblecorner.DL_STOP";
    static final int ID = 8;
    static volatile boolean on;
    PowerManager.WakeLock wake; WifiManager.WifiLock wifi;
    Dl.Listener ear; long last;

    static boolean work() { return Dl.busy || Updater.asked; }

    /** Android allows this only while the app is on the screen (or just was): else the download runs without it */
    static void show(Context c) {
        if (c == null || on) return;
        try { Intent i = new Intent(c, DownloadService.class); if (Build.VERSION.SDK_INT >= 26) c.startForegroundService(i); else c.startService(i); } catch (Throwable t) {}
    }

    @Override public IBinder onBind(Intent i) { return null; }

    @Override public void onCreate() {
        super.onCreate();
        K.init(this); on = true;
        if (Build.VERSION.SDK_INT >= 26) {
            NotificationChannel ch = new NotificationChannel("downloads", T.t("Downloads"), NotificationManager.IMPORTANCE_LOW); ch.setShowBadge(false);
            ((NotificationManager) getSystemService(NOTIFICATION_SERVICE)).createNotificationChannel(ch);
        }
        try { wake = ((PowerManager) getSystemService(POWER_SERVICE)).newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "BibleCorner:download"); wake.setReferenceCounted(false); wake.acquire(12 * 3600000L); } catch (Throwable t) {}
        try { wifi = ((WifiManager) getApplicationContext().getSystemService(WIFI_SERVICE)).createWifiLock(WifiManager.WIFI_MODE_FULL_HIGH_PERF, "BibleCorner:download"); wifi.setReferenceCounted(false); wifi.acquire(); } catch (Throwable t) {}
        ear = new Dl.Listener() { public void changed() {
            if (!work()) { end(); return; }
            long now = System.currentTimeMillis(); if (now - last < 1000) return; last = now;
            try { ((NotificationManager) getSystemService(NOTIFICATION_SERVICE)).notify(ID, note()); } catch (Throwable t) {}
        } };
        Dl.listeners.add(ear);
    }

    Notification note() {
        Notification.Builder n = Build.VERSION.SDK_INT >= 26 ? new Notification.Builder(this, "downloads") : new Notification.Builder(this);
        int p = Dl.busy ? Dl.percent() : Updater.pct;
        Intent open = new Intent(this, Main.class); open.setFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP | Intent.FLAG_ACTIVITY_CLEAR_TOP | Intent.FLAG_ACTIVITY_NEW_TASK);
        n.setSmallIcon(android.R.drawable.stat_sys_download).setContentTitle(T.t("Downloading") + (p >= 0 ? " \u00b7 " + p + "%" : ""))
         .setContentText(Dl.busy ? Dl.now() : "KJT Bible Corner").setProgress(100, Math.max(0, p), p < 0).setOngoing(true).setOnlyAlertOnce(true).setShowWhen(false)
         .setContentIntent(PendingIntent.getActivity(this, 81, open, PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT));
        if (Dl.busy) {
            Intent st = new Intent(this, DownloadService.class); st.setAction(STOP);
            n.addAction(new Notification.Action.Builder(Icon.createWithResource(this, android.R.drawable.ic_menu_close_clear_cancel), T.t("Stop"),
                PendingIntent.getService(this, 82, st, PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT)).build());
        }
        return n.build();
    }

    @Override public int onStartCommand(Intent i, int flags, int id) {
        try { if (Build.VERSION.SDK_INT >= 29) startForeground(ID, note(), 1 /* data */); else startForeground(ID, note()); } catch (Throwable t) {}
        if (i != null && STOP.equals(i.getAction())) Dl.cancel();
        if (!work()) end();
        return START_NOT_STICKY;
    }

    void end() { try { stopForeground(Service.STOP_FOREGROUND_REMOVE); } catch (Throwable t) {} stopSelf(); }

    @Override public void onDestroy() {
        on = false;
        if (ear != null) Dl.listeners.remove(ear);
        try { if (wake != null && wake.isHeld()) wake.release(); } catch (Throwable t) {}
        try { if (wifi != null && wifi.isHeld()) wifi.release(); } catch (Throwable t) {}
        super.onDestroy();
    }
}
