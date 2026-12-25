/* Copyright (C) 2026 The KJT team, Knowing Jesus Today. GPL-2.0-or-later: see LICENSE and NOTICE. */
package today.knowingjesus.biblecorner;

import android.app.job.JobInfo;
import android.app.job.JobParameters;
import android.app.job.JobScheduler;
import android.app.job.JobService;
import android.content.ComponentName;
import android.content.Context;

/** 4.50 \u00b7 If the phone closed the app in the middle of a download (or was switched off), Android wakes this up when there
    is internet, about every quarter of an hour, and the download goes on from where it was. Off when nothing is left. */
public class DlJob extends JobService {
    static final int ID = 4500;
    static DlJob live; JobParameters p;

    static void on(Context c) {
        try {
            JobScheduler js = (JobScheduler) c.getSystemService(Context.JOB_SCHEDULER_SERVICE);
            if (js.getPendingJob(ID) != null) return;
            js.schedule(new JobInfo.Builder(ID, new ComponentName(c, DlJob.class)).setRequiredNetworkType(JobInfo.NETWORK_TYPE_ANY).setPeriodic(15 * 60000L).setPersisted(true).build());
        } catch (Throwable t) {}
    }
    static void off(Context c) { try { ((JobScheduler) c.getSystemService(Context.JOB_SCHEDULER_SERVICE)).cancel(ID); } catch (Throwable t) {} }
    /** the run has ended: Android may let the phone sleep */
    static void ended() { DlJob j = live; live = null; if (j != null) try { j.jobFinished(j.p, false); } catch (Throwable t) {} }

    @Override public boolean onStartJob(JobParameters q) {
        K.init(this);
        if (!Dl.left()) { off(this); return false; }
        if (Dl.busy) return false;
        p = q; live = this; Dl.resume();
        return true;
    }
    @Override public boolean onStopJob(JobParameters q) { if (live == this) live = null; return false; }
}
