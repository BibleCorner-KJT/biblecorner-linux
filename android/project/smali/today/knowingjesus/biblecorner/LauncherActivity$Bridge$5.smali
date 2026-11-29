.class Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$5;
.super Ljava/lang/Object;
.source "LauncherActivity.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;->andbible(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

.field final synthetic val$u:Landroid/net/Uri;


# direct methods
.method constructor <init>(Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;Landroid/net/Uri;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 614
    iput-object p1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$5;->this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

    iput-object p2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$5;->val$u:Landroid/net/Uri;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 4

    .line 615
    new-instance v0, Landroid/content/Intent;

    sget-object v1, Landroid/content/Intent;->ACTION_VIEW:Ljava/lang/String;

    invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V

    const-string v1, "net.bible.android.activity"

    const-string v2, "net.bible.android.view.activity.installzip.InstallZip"

    .line 616
    invoke-virtual {v0, v1, v2}, Landroid/content/Intent;->setClassName(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;

    .line 617
    iget-object v1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$5;->val$u:Landroid/net/Uri;

    const-string v2, "application/zip"

    invoke-virtual {v0, v1, v2}, Landroid/content/Intent;->setDataAndType(Landroid/net/Uri;Ljava/lang/String;)Landroid/content/Intent;

    .line 618
    sget v1, Landroid/content/Intent;->FLAG_GRANT_READ_URI_PERMISSION:I

    sget v2, Landroid/content/Intent;->FLAG_ACTIVITY_NEW_TASK:I

    or-int/2addr v1, v2

    invoke-virtual {v0, v1}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;

    .line 619
    :try_start_0
    iget-object v1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$5;->this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

    iget-object v1, v1, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    invoke-virtual {v1, v0}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->startActivity(Landroid/content/Intent;)V
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_0

    .line 621
    :catch_0
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$5;->this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

    iget-object v0, v0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    iget-object v1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$5;->this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

    iget-object v1, v1, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    const v2, 0x7f06000a

    invoke-virtual {v1, v2}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->getString(I)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {v0, v1}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->toast(Ljava/lang/String;)V

    .line 622
    :try_start_1
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$5;->this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

    iget-object v0, v0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    new-instance v1, Landroid/content/Intent;

    sget-object v2, Landroid/content/Intent;->ACTION_VIEW:Ljava/lang/String;

    const-string v3, "market://details?id=net.bible.android.activity"

    invoke-static {v3}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object v3

    invoke-direct {v1, v2, v3}, Landroid/content/Intent;-><init>(Ljava/lang/String;Landroid/net/Uri;)V

    sget v2, Landroid/content/Intent;->FLAG_ACTIVITY_NEW_TASK:I

    invoke-virtual {v1, v2}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;

    move-result-object v1

    invoke-virtual {v0, v1}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->startActivity(Landroid/content/Intent;)V
    :try_end_1
    .catch Ljava/lang/Throwable; {:try_start_1 .. :try_end_1} :catch_1

    goto :goto_0

    .line 623
    :catch_1
    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$5;->this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    const-string v0, "https://play.google.com/store/apps/details?id=net.bible.android.activity"

    invoke-static {v0}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object v0

    invoke-virtual {p0, v0}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->outside(Landroid/net/Uri;)Z

    :goto_0
    return-void
.end method
