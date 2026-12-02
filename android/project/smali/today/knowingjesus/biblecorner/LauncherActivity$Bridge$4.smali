.class Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$4;
.super Ljava/lang/Thread;
.source "LauncherActivity.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;->testNote(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

.field final synthetic val$text:Ljava/lang/String;

.field final synthetic val$title:Ljava/lang/String;


# direct methods
.method constructor <init>(Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;Ljava/lang/String;Ljava/lang/String;)V
    .locals 0

    .line 578
    iput-object p1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$4;->this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

    iput-object p2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$4;->val$title:Ljava/lang/String;

    iput-object p3, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$4;->val$text:Ljava/lang/String;

    invoke-direct {p0}, Ljava/lang/Thread;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 7

    .line 579
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$4;->this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

    iget-object v1, v0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    const-string v2, "news"

    iget-object v4, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$4;->val$title:Ljava/lang/String;

    iget-object v5, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$4;->val$text:Ljava/lang/String;

    const-string v6, "https://biblecorner.com/read/?kjt_app=1&kjt_appv=4.22"

    const/16 v3, 0x3e7

    invoke-static/range {v1 .. v6}, Ltoday/knowingjesus/biblecorner/NoticeJob;->show(Landroid/content/Context;Ljava/lang/String;ILjava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    .line 580
    :try_start_0
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$4;->this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

    iget-object v0, v0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    const-string v1, "app"

    sget v2, Landroid/content/Context;->MODE_PRIVATE:I

    invoke-virtual {v0, v1, v2}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    const-string v1, "n_vday"

    const-string v2, ""

    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences$Editor;->putString(Ljava/lang/String;Ljava/lang/String;)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$4;->this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    const/4 v0, 0x1

    invoke-static {p0, v0}, Ltoday/knowingjesus/biblecorner/NoticeJob;->check(Landroid/content/Context;Z)V
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    :catch_0
    return-void
.end method
