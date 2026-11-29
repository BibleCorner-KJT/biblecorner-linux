.class Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$9;
.super Ljava/lang/Object;
.source "LauncherActivity.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;->media(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

.field final synthetic val$state:Ljava/lang/String;

.field final synthetic val$title:Ljava/lang/String;


# direct methods
.method constructor <init>(Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;Ljava/lang/String;Ljava/lang/String;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 699
    iput-object p1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$9;->this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

    iput-object p2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$9;->val$state:Ljava/lang/String;

    iput-object p3, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$9;->val$title:Ljava/lang/String;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 4

    .line 701
    :try_start_0
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x21

    if-lt v0, v1, :cond_0

    const-string v0, "play"

    iget-object v1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$9;->val$state:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$9;->this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

    iget-object v0, v0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    const-string v1, "android.permission.POST_NOTIFICATIONS"

    invoke-virtual {v0, v1}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->checkSelfPermission(Ljava/lang/String;)I

    move-result v0

    sget v1, Landroid/content/pm/PackageManager;->PERMISSION_GRANTED:I

    if-eq v0, v1, :cond_0

    .line 702
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$9;->this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

    iget-object v0, v0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    const-string v1, "app"

    sget v2, Landroid/content/Context;->MODE_PRIVATE:I

    invoke-virtual {v0, v1, v2}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    const-string v1, "asked_note"

    const/4 v2, 0x0

    .line 703
    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result v1

    if-nez v1, :cond_0

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    const-string v1, "asked_note"

    const/4 v2, 0x1

    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V

    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$9;->this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

    iget-object v0, v0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    const-string v1, "android.permission.POST_NOTIFICATIONS"

    filled-new-array {v1}, [Ljava/lang/String;

    move-result-object v1

    const/16 v2, 0xd

    invoke-virtual {v0, v1, v2}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->requestPermissions([Ljava/lang/String;I)V

    .line 705
    :cond_0
    new-instance v0, Landroid/content/Intent;

    iget-object v1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$9;->this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

    iget-object v1, v1, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    const-class v2, Ltoday/knowingjesus/biblecorner/MediaService;

    invoke-direct {v0, v1, v2}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V

    const-string v1, "stop"

    .line 706
    iget-object v2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$9;->val$state:Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_1

    const-string v1, "today.knowingjesus.biblecorner.STOP"

    goto :goto_0

    :cond_1
    const-string v1, "today.knowingjesus.biblecorner.SHOW"

    :goto_0
    invoke-virtual {v0, v1}, Landroid/content/Intent;->setAction(Ljava/lang/String;)Landroid/content/Intent;

    const-string v1, "title"

    .line 707
    iget-object v2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$9;->val$title:Ljava/lang/String;

    if-nez v2, :cond_2

    const-string v2, ""

    goto :goto_1

    :cond_2
    iget-object v2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$9;->val$title:Ljava/lang/String;

    :goto_1
    invoke-virtual {v0, v1, v2}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;

    const-string v1, "playing"

    const-string v2, "play"

    .line 708
    iget-object v3, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$9;->val$state:Ljava/lang/String;

    invoke-virtual {v2, v3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    invoke-virtual {v0, v1, v2}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Z)Landroid/content/Intent;

    .line 709
    sget-boolean v1, Ltoday/knowingjesus/biblecorner/MediaService;->running:Z

    if-nez v1, :cond_3

    const-string v1, "play"

    iget-object v2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$9;->val$state:Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_3

    return-void

    :cond_3
    const-string v1, "play"

    .line 710
    iget-object v2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$9;->val$state:Ljava/lang/String;

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_4

    sget-boolean v1, Ltoday/knowingjesus/biblecorner/MediaService;->foreground:Z

    if-nez v1, :cond_4

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$9;->this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    invoke-virtual {p0, v0}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->startForegroundService(Landroid/content/Intent;)Landroid/content/ComponentName;

    goto :goto_2

    .line 711
    :cond_4
    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$9;->this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    invoke-virtual {p0, v0}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->startService(Landroid/content/Intent;)Landroid/content/ComponentName;
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    :catch_0
    :goto_2
    return-void
.end method
