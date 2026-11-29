.class Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$3;
.super Ljava/lang/Object;
.source "LauncherActivity.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;->askNotes(Ljava/lang/String;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;


# direct methods
.method constructor <init>(Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;)V
    .locals 0

    .line 542
    iput-object p1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$3;->this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 5

    .line 543
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0xd

    const/16 v2, 0x21

    if-lt v0, v2, :cond_0

    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$3;->this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

    iget-object v0, v0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    const-string v3, "android.permission.POST_NOTIFICATIONS"

    invoke-virtual {v0, v3}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->checkSelfPermission(Ljava/lang/String;)I

    move-result v0

    sget v3, Landroid/content/pm/PackageManager;->PERMISSION_GRANTED:I

    if-eq v0, v3, :cond_0

    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$3;->this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

    iget-object v0, v0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    const-string v3, "android.permission.POST_NOTIFICATIONS"

    invoke-virtual {v0, v3}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->shouldShowRequestPermissionRationale(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_0

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$3;->this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    const-string v0, "android.permission.POST_NOTIFICATIONS"

    filled-new-array {v0}, [Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p0, v0, v1}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->requestPermissions([Ljava/lang/String;I)V

    return-void

    .line 544
    :cond_0
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/4 v3, 0x1

    if-lt v0, v2, :cond_1

    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$3;->this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

    iget-object v0, v0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    const-string v2, "android.permission.POST_NOTIFICATIONS"

    invoke-virtual {v0, v2}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->checkSelfPermission(Ljava/lang/String;)I

    move-result v0

    sget v2, Landroid/content/pm/PackageManager;->PERMISSION_GRANTED:I

    if-eq v0, v2, :cond_1

    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$3;->this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

    iget-object v0, v0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    const-string v2, "app"

    sget v4, Landroid/content/Context;->MODE_PRIVATE:I

    invoke-virtual {v0, v2, v4}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    const-string v2, "asked_note"

    const/4 v4, 0x0

    invoke-interface {v0, v2, v4}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result v0

    if-nez v0, :cond_1

    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$3;->this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

    iget-object v0, v0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    const-string v2, "app"

    sget v4, Landroid/content/Context;->MODE_PRIVATE:I

    invoke-virtual {v0, v2, v4}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    const-string v2, "asked_note"

    invoke-interface {v0, v2, v3}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$3;->this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    const-string v0, "android.permission.POST_NOTIFICATIONS"

    filled-new-array {v0}, [Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p0, v0, v1}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->requestPermissions([Ljava/lang/String;I)V

    return-void

    .line 545
    :cond_1
    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$3;->this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    invoke-virtual {p0, v3}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->openSettings(Z)V

    return-void
.end method
