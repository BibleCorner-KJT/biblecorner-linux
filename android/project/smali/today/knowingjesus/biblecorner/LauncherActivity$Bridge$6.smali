.class Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$6;
.super Ljava/lang/Object;
.source "LauncherActivity.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;->share(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

.field final synthetic val$text:Ljava/lang/String;

.field final synthetic val$title:Ljava/lang/String;

.field final synthetic val$url:Ljava/lang/String;


# direct methods
.method constructor <init>(Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 658
    iput-object p1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$6;->this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

    iput-object p2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$6;->val$text:Ljava/lang/String;

    iput-object p3, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$6;->val$url:Ljava/lang/String;

    iput-object p4, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$6;->val$title:Ljava/lang/String;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 3

    .line 659
    new-instance v0, Landroid/content/Intent;

    sget-object v1, Landroid/content/Intent;->ACTION_SEND:Ljava/lang/String;

    invoke-direct {v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V

    const-string v1, "text/plain"

    .line 660
    invoke-virtual {v0, v1}, Landroid/content/Intent;->setType(Ljava/lang/String;)Landroid/content/Intent;

    .line 661
    iget-object v1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$6;->val$text:Ljava/lang/String;

    if-nez v1, :cond_0

    const-string v1, ""

    goto :goto_0

    :cond_0
    iget-object v1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$6;->val$text:Ljava/lang/String;

    .line 662
    :goto_0
    iget-object v2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$6;->val$url:Ljava/lang/String;

    if-eqz v2, :cond_2

    iget-object v2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$6;->val$url:Ljava/lang/String;

    invoke-virtual {v2}, Ljava/lang/String;->length()I

    move-result v2

    if-lez v2, :cond_2

    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v2

    if-lez v2, :cond_1

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v1, "\n"

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget-object v1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$6;->val$url:Ljava/lang/String;

    invoke-virtual {v2, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    goto :goto_1

    :cond_1
    iget-object v1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$6;->val$url:Ljava/lang/String;

    .line 663
    :cond_2
    :goto_1
    sget-object v2, Landroid/content/Intent;->EXTRA_TEXT:Ljava/lang/String;

    invoke-virtual {v0, v2, v1}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;

    .line 664
    iget-object v1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$6;->val$title:Ljava/lang/String;

    if-eqz v1, :cond_3

    iget-object v1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$6;->val$title:Ljava/lang/String;

    invoke-virtual {v1}, Ljava/lang/String;->length()I

    move-result v1

    if-lez v1, :cond_3

    sget-object v1, Landroid/content/Intent;->EXTRA_SUBJECT:Ljava/lang/String;

    iget-object v2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$6;->val$title:Ljava/lang/String;

    invoke-virtual {v0, v1, v2}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;

    .line 665
    :cond_3
    :try_start_0
    iget-object v1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$6;->this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

    iget-object v1, v1, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$6;->val$title:Ljava/lang/String;

    invoke-static {v0, p0}, Landroid/content/Intent;->createChooser(Landroid/content/Intent;Ljava/lang/CharSequence;)Landroid/content/Intent;

    move-result-object p0

    invoke-virtual {v1, p0}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->startActivity(Landroid/content/Intent;)V
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    :catch_0
    return-void
.end method
