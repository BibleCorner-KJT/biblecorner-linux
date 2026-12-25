/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.app.Service;
import android.content.Intent;
import android.graphics.drawable.Icon;
import android.media.MediaMetadata;
import android.media.session.MediaSession;
import android.media.session.PlaybackState;
import android.os.Build;
import android.os.IBinder;
import android.os.SystemClock;

/* While a recording plays: the player in the notifications and on the lock screen (play, pause, previous and next
   chapter), and the phone keeps the recording playing with the screen off.
   4.14: moved into the app's own code; the lock screen and the notification show how far the chapter has played,
   with a bar you can drag to go back or forward a little. */
public class MediaService extends Service {
    static final String SHOW = "today.knowingjesus.biblecorner.SHOW", STOP = "today.knowingjesus.biblecorner.STOP", ACT = "today.knowingjesus.biblecorner.ACT";
    static boolean running = false, foreground = false;
    static final int ID = 7;
    MediaSession session;
    String title = "";
    boolean playing = false;
    long pos = -1, dur = 0; float speed = 1f;

    String str(String name, String dflt) { if (!name.equals("app_name")) { K.init(this); return T.t(dflt); }   /* 4.48: in the app's own language */ try { int id = getResources().getIdentifier(name, "string", getPackageName()); return id != 0 ? getString(id) : dflt; } catch (Throwable t) { return dflt; } }

    @Override
    public void onCreate() {
        super.onCreate();
        running = true;
        NotificationManager nm = (NotificationManager) getSystemService(NOTIFICATION_SERVICE);
        if (Build.VERSION.SDK_INT >= 26) {
            NotificationChannel ch = new NotificationChannel("player", str("player", "Player"), NotificationManager.IMPORTANCE_LOW);
            ch.setShowBadge(false);
            nm.createNotificationChannel(ch);
        }
        session = new MediaSession(this, "BibleCorner");
        session.setCallback(new MediaSession.Callback() {
            @Override public void onPlay() { LauncherActivity.control("play"); }
            @Override public void onPause() { LauncherActivity.control("pause"); }
            @Override public void onSkipToNext() { LauncherActivity.control("next"); }
            @Override public void onSkipToPrevious() { LauncherActivity.control("prev"); }
            @Override public void onStop() { stopPlaying(); }
            @Override public void onSeekTo(long ms) { Player.seekTo(ms); }        // 4.14: the bar on the lock screen
            @Override public void onFastForward() { Player.skip(10000); }
            @Override public void onRewind() { Player.skip(-10000); }
        });
        session.setActive(true);
    }

    PendingIntent act(String a, int code) {
        Intent i = new Intent(this, MediaService.class); i.setAction(ACT); i.putExtra("a", a);
        return PendingIntent.getService(this, code, i, PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT);
    }

    Notification build() {
        MediaMetadata.Builder mb = new MediaMetadata.Builder();
        mb.putString(MediaMetadata.METADATA_KEY_TITLE, title);
        mb.putString(MediaMetadata.METADATA_KEY_ARTIST, "KJT Bible Corner");
        if (dur > 0) mb.putLong(MediaMetadata.METADATA_KEY_DURATION, dur);   // 4.14: the length of the chapter: the bar
        session.setMetadata(mb.build());
        PlaybackState.Builder pb = new PlaybackState.Builder();
        pb.setActions(PlaybackState.ACTION_PLAY | PlaybackState.ACTION_PAUSE | PlaybackState.ACTION_PLAY_PAUSE | PlaybackState.ACTION_SKIP_TO_NEXT | PlaybackState.ACTION_SKIP_TO_PREVIOUS | PlaybackState.ACTION_STOP
            | PlaybackState.ACTION_SEEK_TO | PlaybackState.ACTION_FAST_FORWARD | PlaybackState.ACTION_REWIND);
        pb.setState(playing ? PlaybackState.STATE_PLAYING : PlaybackState.STATE_PAUSED, pos >= 0 ? pos : PlaybackState.PLAYBACK_POSITION_UNKNOWN, playing ? speed : 0f, SystemClock.elapsedRealtime());
        session.setPlaybackState(pb.build());
        Intent open = new Intent(this, Player.target()); open.setFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP | Intent.FLAG_ACTIVITY_REORDER_TO_FRONT);
        Notification.Builder n = Build.VERSION.SDK_INT >= 26 ? new Notification.Builder(this, "player") : new Notification.Builder(this);
        int icon = getResources().getIdentifier("ic_stat", "drawable", getPackageName());
        n.setSmallIcon(icon != 0 ? icon : android.R.drawable.ic_media_play);
        n.setContentTitle(title.length() > 0 ? title : "KJT Bible Corner");
        n.setContentText(str("app_name", "KJT Bible Corner"));
        n.setContentIntent(PendingIntent.getActivity(this, 1, open, PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT));
        n.setDeleteIntent(act("close", 9));
        n.setVisibility(Notification.VISIBILITY_PUBLIC);
        n.setOngoing(playing);
        n.setShowWhen(false);
        n.addAction(new Notification.Action.Builder(Icon.createWithResource(this, android.R.drawable.ic_media_previous), str("prev", "Previous"), act("prev", 2)).build());
        n.addAction(playing
            ? new Notification.Action.Builder(Icon.createWithResource(this, android.R.drawable.ic_media_pause), str("pause", "Pause"), act("pause", 3)).build()
            : new Notification.Action.Builder(Icon.createWithResource(this, android.R.drawable.ic_media_play), str("play", "Play"), act("play", 4)).build());
        n.addAction(new Notification.Action.Builder(Icon.createWithResource(this, android.R.drawable.ic_media_next), str("next", "Next"), act("next", 5)).build());
        n.setStyle(new Notification.MediaStyle().setMediaSession(session.getSessionToken()).setShowActionsInCompactView(0, 1, 2));
        return n.build();
    }

    @Override
    public int onStartCommand(Intent i, int flags, int id) {
        String a = i == null ? null : i.getAction();
        if (STOP.equals(a)) { finish(); return START_NOT_STICKY; }
        if (ACT.equals(a)) {
            String what = i.getStringExtra("a");
            if ("close".equals(what)) { stopPlaying(); finish(); return START_NOT_STICKY; }   // 4.20: closing the notification stops the reading
            LauncherActivity.control(what);
            return START_NOT_STICKY;
        }
        if (SHOW.equals(a)) {
            String t = i.getStringExtra("title"); if (t != null && t.length() > 0) title = t;
            playing = i.getBooleanExtra("playing", false);
            pos = i.getLongExtra("pos", -1); dur = i.getLongExtra("dur", 0); speed = i.getFloatExtra("speed", 1f);
            Notification n = build();
            if (playing) {
                if (Build.VERSION.SDK_INT >= 29) startForeground(ID, n, 2 /* media playback */); else startForeground(ID, n);
                foreground = true;
            } else {
                if (foreground) { stopForeground(Service.STOP_FOREGROUND_DETACH); foreground = false; }
                ((NotificationManager) getSystemService(NOTIFICATION_SERVICE)).notify(ID, n);
            }
        }
        return START_NOT_STICKY;
    }

    void finish() {
        if (foreground) { stopForeground(Service.STOP_FOREGROUND_REMOVE); foreground = false; }
        ((NotificationManager) getSystemService(NOTIFICATION_SERVICE)).cancel(ID);
        stopSelf();
    }

    /** 4.20: stop the reading for good: the app's own player (and any recording left over), else the website's */
    static void stopPlaying() {
        if (!Player.control("stop")) LauncherActivity.control("pause");
        Player.stopAll();
    }

    @Override
    public void onTaskRemoved(Intent root) { stopPlaying(); finish(); super.onTaskRemoved(root); }   // 4.20: the app closed: the reading stops too

    @Override
    public void onDestroy() { running = false; foreground = false; try { session.release(); } catch (Throwable t) {} super.onDestroy(); }

    @Override
    public IBinder onBind(Intent i) { return null; }
}
