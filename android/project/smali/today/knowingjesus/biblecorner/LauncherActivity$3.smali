.class Ltoday/knowingjesus/biblecorner/LauncherActivity$3;
.super Ljava/lang/Object;
.source "LauncherActivity.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ltoday/knowingjesus/biblecorner/LauncherActivity;->toast(Ljava/lang/String;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

.field final synthetic val$t:Ljava/lang/String;


# direct methods
.method constructor <init>(Ltoday/knowingjesus/biblecorner/LauncherActivity;Ljava/lang/String;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 246
    iput-object p1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$3;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    iput-object p2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$3;->val$t:Ljava/lang/String;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 2

    .line 246
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$3;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$3;->val$t:Ljava/lang/String;

    sget v1, Landroid/widget/Toast;->LENGTH_LONG:I

    invoke-static {v0, p0, v1}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object p0

    invoke-virtual {p0}, Landroid/widget/Toast;->show()V

    return-void
.end method
