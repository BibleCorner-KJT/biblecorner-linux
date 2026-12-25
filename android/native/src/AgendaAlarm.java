/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.app.AlarmManager;
import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.net.Uri;
import android.os.Build;

import org.json.JSONArray;
import org.json.JSONObject;

/** 4.9 · the reminders of My Agenda (the Daily Helps): the page gives the coming ones ({id, at, title, body}); they are
    set with the phone's alarm clock, so they come even when the app is closed, and are set again after a restart. */
public class AgendaAlarm extends BroadcastReceiver {
    static final String CH = "agenda", KEY = "agenda_alarms";

    /** all the coming reminders, instead of the ones set before */
    static void set(Context c, String json) {
        try {
            JSONArray old = new JSONArray(prefs(c).getString(KEY, "[]"));
            AlarmManager am = (AlarmManager) c.getSystemService(Context.ALARM_SERVICE);
            for (int i = 0; i < old.length(); i++) am.cancel(pending(c, old.getJSONObject(i), PendingIntent.FLAG_NO_CREATE | PendingIntent.FLAG_IMMUTABLE));
            JSONArray now = json == null ? new JSONArray() : new JSONArray(json), keep = new JSONArray();
            long t = System.currentTimeMillis();
            for (int i = 0; i < now.length() && keep.length() < 60; i++) {
                JSONObject r = now.getJSONObject(i); if (r.optLong("at") <= t) continue;
                PendingIntent pi = pending(c, r, PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
                if (Build.VERSION.SDK_INT >= 23) am.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, r.optLong("at"), pi); else am.set(AlarmManager.RTC_WAKEUP, r.optLong("at"), pi);
                keep.put(r);
            }
            prefs(c).edit().putString(KEY, keep.toString()).apply();
        } catch (Throwable e) {}
    }

    static android.content.SharedPreferences prefs(Context c) { return c.getSharedPreferences("agenda", Context.MODE_PRIVATE); }

    static PendingIntent pending(Context c, JSONObject r, int flags) {
        Intent i = new Intent(c, AgendaAlarm.class).setAction("today.knowingjesus.biblecorner.AGENDA")
            .setData(Uri.parse("kjt-agenda://" + Uri.encode(r.optString("id")) + "/" + r.optLong("at")))
            .putExtra("title", r.optString("title")).putExtra("body", r.optString("body"));
        return PendingIntent.getBroadcast(c, 0, i, flags);
    }

    @Override public void onReceive(Context c, Intent i) {
        String a = i.getAction() == null ? "" : i.getAction();
        if (!a.equals("today.knowingjesus.biblecorner.AGENDA")) { set(c, prefs(c).getString(KEY, "[]")); return; }   // after a restart or an update
        try {
            NotificationManager nm = (NotificationManager) c.getSystemService(Context.NOTIFICATION_SERVICE);
            if (Build.VERSION.SDK_INT >= 26 && nm.getNotificationChannel(CH) == null)
                nm.createNotificationChannel(new NotificationChannel(CH, T.t("My Agenda"), NotificationManager.IMPORTANCE_DEFAULT));
            Intent open = new Intent(c, GameActivity.class).setData(Uri.parse(Net.site() + GameActivity.TOOLS + "tools.html?only=agenda")).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            PendingIntent tap = PendingIntent.getActivity(c, 1, open, PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
            Notification.Builder b = Build.VERSION.SDK_INT >= 26 ? new Notification.Builder(c, CH) : new Notification.Builder(c);
            b.setSmallIcon(c.getResources().getIdentifier("ic_stat", "drawable", c.getPackageName()))
             .setContentTitle(i.getStringExtra("title")).setContentText(i.getStringExtra("body")).setContentIntent(tap).setAutoCancel(true);
            nm.notify(("agenda" + i.getDataString()).hashCode(), b.build());
        } catch (Throwable e) {}
    }
}
