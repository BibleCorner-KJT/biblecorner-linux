.class Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$2;
.super Ljava/lang/Object;
.source "LauncherActivity.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;->shareImage(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

.field final synthetic val$text:Ljava/lang/String;

.field final synthetic val$u:Landroid/net/Uri;


# direct methods
.method constructor <init>(Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;Landroid/net/Uri;Ljava/lang/String;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 478
    iput-object p1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$2;->this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

    iput-object p2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$2;->val$u:Landroid/net/Uri;

    iput-object p3, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$2;->val$text:Ljava/lang/String;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 3

    .line 479
    new-instance v0, Landroid/content/Intent;

    sget-object v1, Landroid/content/Intent;->ACTION_SEND:Ljava/lang/String;

    invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V

    const-string v1, "image/png"

    .line 480
    invoke-virtual {v0, v1}, Landroid/content/Intent;->setType(Ljava/lang/String;)Landroid/content/Intent;

    .line 481
    sget-object v1, Landroid/content/Intent;->EXTRA_STREAM:Ljava/lang/String;

    iget-object v2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$2;->val$u:Landroid/net/Uri;

    invoke-virtual {v0, v1, v2}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Landroid/os/Parcelable;)Landroid/content/Intent;

    .line 482
    iget-object v1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$2;->val$text:Ljava/lang/String;

    if-eqz v1, :cond_0

    iget-object v1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$2;->val$text:Ljava/lang/String;

    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v1

    if-lez v1, :cond_0

    sget-object v1, Landroid/content/Intent;->EXTRA_TEXT:Ljava/lang/String;

    iget-object v2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$2;->val$text:Ljava/lang/String;

    invoke-virtual {v0, v1, v2}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;

    .line 483
    :cond_0
    sget v1, Landroid/content/Intent;->FLAG_GRANT_READ_URI_PERMISSION:I

    invoke-virtual {v0, v1}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;

    .line 484
    :try_start_0
    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$2;->this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    const/4 v1, 0x0

    invoke-static {v0, v1}, Landroid/content/Intent;->createChooser(Landroid/content/Intent;Ljava/lang/CharSequence;)Landroid/content/Intent;

    move-result-object v0

    invoke-virtual {p0, v0}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->startActivity(Landroid/content/Intent;)V
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    :catch_0
    return-void
.end method
