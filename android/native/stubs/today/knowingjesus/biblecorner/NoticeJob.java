package today.knowingjesus.biblecorner;
public class NoticeJob extends android.app.job.JobService { static boolean allowed(android.content.Context c) { return true; } static void schedule(android.content.Context c) {} public boolean onStartJob(android.app.job.JobParameters p) { return false; } public boolean onStopJob(android.app.job.JobParameters p) { return false; } }
