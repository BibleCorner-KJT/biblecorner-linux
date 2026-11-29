.class Ltoday/knowingjesus/biblecorner/LauncherActivity$5;
.super Ljava/lang/Object;
.source "LauncherActivity.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ltoday/knowingjesus/biblecorner/LauncherActivity;->control(Ljava/lang/String;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$a:Ltoday/knowingjesus/biblecorner/LauncherActivity;

.field final synthetic val$action:Ljava/lang/String;


# direct methods
.method constructor <init>(Ltoday/knowingjesus/biblecorner/LauncherActivity;Ljava/lang/String;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 728
    iput-object p1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$5;->val$a:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    iput-object p2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$5;->val$action:Ljava/lang/String;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 3

    .line 728
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$5;->val$a:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    iget-object v0, v0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->web:Landroid/webkit/WebView;

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "window.__kjtMedia&&window.__kjtMedia(\'"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$5;->val$action:Ljava/lang/String;

    invoke-virtual {v1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p0, "\')"

    invoke-virtual {v1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    const/4 v1, 0x0

    invoke-virtual {v0, p0, v1}, Landroid/webkit/WebView;->evaluateJavascript(Ljava/lang/String;Landroid/webkit/ValueCallback;)V

    return-void
.end method
