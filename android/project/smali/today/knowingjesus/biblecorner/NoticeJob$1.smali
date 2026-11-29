.class Ltoday/knowingjesus/biblecorner/NoticeJob$1;
.super Ljava/lang/Thread;
.source "NoticeJob.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ltoday/knowingjesus/biblecorner/NoticeJob;->onStartJob(Landroid/app/job/JobParameters;)Z
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Ltoday/knowingjesus/biblecorner/NoticeJob;

.field final synthetic val$p:Landroid/app/job/JobParameters;


# direct methods
.method constructor <init>(Ltoday/knowingjesus/biblecorner/NoticeJob;Landroid/app/job/JobParameters;)V
    .locals 0

    .line 57
    iput-object p1, p0, Ltoday/knowingjesus/biblecorner/NoticeJob$1;->this$0:Ltoday/knowingjesus/biblecorner/NoticeJob;

    iput-object p2, p0, Ltoday/knowingjesus/biblecorner/NoticeJob$1;->val$p:Landroid/app/job/JobParameters;

    invoke-direct {p0}, Ljava/lang/Thread;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 2

    const/4 v0, 0x0

    .line 57
    :try_start_0
    iget-object v1, p0, Ltoday/knowingjesus/biblecorner/NoticeJob$1;->this$0:Ltoday/knowingjesus/biblecorner/NoticeJob;

    invoke-static {v1, v0}, Ltoday/knowingjesus/biblecorner/NoticeJob;->check(Landroid/content/Context;Z)V
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    :catch_0
    iget-object v1, p0, Ltoday/knowingjesus/biblecorner/NoticeJob$1;->this$0:Ltoday/knowingjesus/biblecorner/NoticeJob;

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/NoticeJob$1;->val$p:Landroid/app/job/JobParameters;

    invoke-virtual {v1, p0, v0}, Ltoday/knowingjesus/biblecorner/NoticeJob;->jobFinished(Landroid/app/job/JobParameters;Z)V

    return-void
.end method
