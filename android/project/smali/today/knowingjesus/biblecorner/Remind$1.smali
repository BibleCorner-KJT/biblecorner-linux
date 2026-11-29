.class Ltoday/knowingjesus/biblecorner/Remind$1;
.super Ljava/lang/Thread;
.source "Remind.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ltoday/knowingjesus/biblecorner/Remind;->onReceive(Landroid/content/Context;Landroid/content/Intent;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Ltoday/knowingjesus/biblecorner/Remind;

.field final synthetic val$cc:Landroid/content/Context;

.field final synthetic val$pr:Landroid/content/BroadcastReceiver$PendingResult;


# direct methods
.method constructor <init>(Ltoday/knowingjesus/biblecorner/Remind;Landroid/content/Context;Landroid/content/BroadcastReceiver$PendingResult;)V
    .locals 0

    .line 71
    iput-object p1, p0, Ltoday/knowingjesus/biblecorner/Remind$1;->this$0:Ltoday/knowingjesus/biblecorner/Remind;

    iput-object p2, p0, Ltoday/knowingjesus/biblecorner/Remind$1;->val$cc:Landroid/content/Context;

    iput-object p3, p0, Ltoday/knowingjesus/biblecorner/Remind$1;->val$pr:Landroid/content/BroadcastReceiver$PendingResult;

    invoke-direct {p0}, Ljava/lang/Thread;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 2

    .line 71
    :try_start_0
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/Remind$1;->val$cc:Landroid/content/Context;

    invoke-static {v0}, Ltoday/knowingjesus/biblecorner/NoticeJob;->games(Landroid/content/Context;)Z

    move-result v0
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_0

    :catch_0
    const/4 v0, 0x1

    :goto_0
    iget-object v1, p0, Ltoday/knowingjesus/biblecorner/Remind$1;->val$cc:Landroid/content/Context;

    invoke-static {v1, v0}, Ltoday/knowingjesus/biblecorner/Remind;->game(Landroid/content/Context;Z)V

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/Remind$1;->val$pr:Landroid/content/BroadcastReceiver$PendingResult;

    invoke-virtual {p0}, Landroid/content/BroadcastReceiver$PendingResult;->finish()V

    return-void
.end method
