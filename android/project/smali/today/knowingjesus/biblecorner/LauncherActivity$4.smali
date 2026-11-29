.class Ltoday/knowingjesus/biblecorner/LauncherActivity$4;
.super Ljava/lang/Object;
.source "LauncherActivity.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ltoday/knowingjesus/biblecorner/LauncherActivity;->dlStop()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$a:Ltoday/knowingjesus/biblecorner/LauncherActivity;


# direct methods
.method constructor <init>(Ltoday/knowingjesus/biblecorner/LauncherActivity;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 721
    iput-object p1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$4;->val$a:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 2

    .line 721
    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$4;->val$a:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->web:Landroid/webkit/WebView;

    const-string v0, "window.__kjtDlStop&&window.__kjtDlStop()"

    const/4 v1, 0x0

    invoke-virtual {p0, v0, v1}, Landroid/webkit/WebView;->evaluateJavascript(Ljava/lang/String;Landroid/webkit/ValueCallback;)V

    return-void
.end method
