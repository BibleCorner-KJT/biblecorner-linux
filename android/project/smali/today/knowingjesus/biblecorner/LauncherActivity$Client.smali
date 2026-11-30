.class Ltoday/knowingjesus/biblecorner/LauncherActivity$Client;
.super Landroid/webkit/WebViewClient;
.source "LauncherActivity.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Ltoday/knowingjesus/biblecorner/LauncherActivity;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = "Client"
.end annotation


# instance fields
.field final synthetic this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;


# direct methods
.method constructor <init>(Ltoday/knowingjesus/biblecorner/LauncherActivity;)V
    .locals 0

    .line 250
    iput-object p1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Client;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    invoke-direct {p0}, Landroid/webkit/WebViewClient;-><init>()V

    return-void
.end method


# virtual methods
.method public onPageCommitVisible(Landroid/webkit/WebView;Ljava/lang/String;)V
    .locals 0

    .line 262
    iget-object p1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Client;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    invoke-virtual {p1}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->show()V

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Client;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    invoke-virtual {p0}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->inject()V

    return-void
.end method

.method public onPageFinished(Landroid/webkit/WebView;Ljava/lang/String;)V
    .locals 2

    .line 265
    iget-object p1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Client;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    invoke-virtual {p1}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->show()V

    iget-object p1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Client;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    invoke-virtual {p1}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->inject()V

    invoke-static {}, Landroid/webkit/CookieManager;->getInstance()Landroid/webkit/CookieManager;

    move-result-object p1

    invoke-virtual {p1}, Landroid/webkit/CookieManager;->flush()V

    .line 266
    iget-object p1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Client;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    iget-boolean p1, p1, Ltoday/knowingjesus/biblecorner/LauncherActivity;->askedOnce:Z

    if-nez p1, :cond_0

    if-eqz p2, :cond_0

    const-string p1, "https://"

    invoke-virtual {p2, p1}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_0

    iget-object p1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Client;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    const/4 p2, 0x1

    iput-boolean p2, p1, Ltoday/knowingjesus/biblecorner/LauncherActivity;->askedOnce:Z

    iget-object p1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Client;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    iget-object p1, p1, Ltoday/knowingjesus/biblecorner/LauncherActivity;->ui:Landroid/os/Handler;

    new-instance p2, Ltoday/knowingjesus/biblecorner/LauncherActivity$Client$1;

    invoke-direct {p2, p0}, Ltoday/knowingjesus/biblecorner/LauncherActivity$Client$1;-><init>(Ltoday/knowingjesus/biblecorner/LauncherActivity$Client;)V

    const-wide/16 v0, 0x1388

    invoke-virtual {p1, p2, v0, v1}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    :cond_0
    return-void
.end method

.method public onReceivedError(Landroid/webkit/WebView;Landroid/webkit/WebResourceRequest;Landroid/webkit/WebResourceError;)V
    .locals 8

    .line 270
    invoke-interface {p2}, Landroid/webkit/WebResourceRequest;->isForMainFrame()Z

    move-result p2

    if-eqz p2, :cond_0

    iget-object p2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Client;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    invoke-virtual {p2}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->show()V

    const-string v1, "https://biblecorner.com/"

    iget-object p2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Client;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    const p3, 0x7f060010

    invoke-virtual {p2, p3}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->getString(I)Ljava/lang/String;

    move-result-object v2

    iget-object p2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Client;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    const p3, 0x7f06000f

    invoke-virtual {p2, p3}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->getString(I)Ljava/lang/String;

    move-result-object v3

    iget-object p2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Client;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    const p3, 0x7f060018

    invoke-virtual {p2, p3}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->getString(I)Ljava/lang/String;

    move-result-object v4

    const-string v5, "https://biblecorner.com/read/?kjt_app=1&kjt_appv=4.21"

    iget-object p2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Client;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    const p3, 0x7f06000b

    invoke-virtual {p2, p3}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->getString(I)Ljava/lang/String;

    move-result-object v6

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Client;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    const p2, 0x7f060011

    invoke-virtual {p0, p2}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->getString(I)Ljava/lang/String;

    move-result-object v7

    invoke-static/range {v2 .. v7}, Ltoday/knowingjesus/biblecorner/Js;->offline(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v2

    const-string v3, "text/html"

    const-string v4, "utf-8"

    const/4 v5, 0x0

    move-object v0, p1

    invoke-virtual/range {v0 .. v5}, Landroid/webkit/WebView;->loadDataWithBaseURL(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    :cond_0
    return-void
.end method

.method public onRenderProcessGone(Landroid/webkit/WebView;Landroid/webkit/RenderProcessGoneDetail;)Z
    .locals 0

    .line 273
    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Client;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    invoke-virtual {p0}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->recreate()V

    const/4 p0, 0x1

    return p0
.end method

.method public shouldInterceptRequest(Landroid/webkit/WebView;Landroid/webkit/WebResourceRequest;)Landroid/webkit/WebResourceResponse;
    .locals 0

    .line 260
    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Client;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->packed:Ltoday/knowingjesus/biblecorner/Packed;

    invoke-virtual {p0, p2}, Ltoday/knowingjesus/biblecorner/Packed;->serve(Landroid/webkit/WebResourceRequest;)Landroid/webkit/WebResourceResponse;

    move-result-object p0

    return-object p0
.end method

.method public shouldOverrideUrlLoading(Landroid/webkit/WebView;Landroid/webkit/WebResourceRequest;)Z
    .locals 1

    .line 253
    invoke-interface {p2}, Landroid/webkit/WebResourceRequest;->isForMainFrame()Z

    move-result p1

    if-nez p1, :cond_1

    .line 254
    invoke-interface {p2}, Landroid/webkit/WebResourceRequest;->getUrl()Landroid/net/Uri;

    move-result-object p1

    invoke-virtual {p1}, Landroid/net/Uri;->getScheme()Ljava/lang/String;

    move-result-object p1

    const-string v0, "https"

    .line 255
    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_0

    const-string v0, "http"

    invoke-virtual {v0, p1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_1

    :cond_0
    const/4 p0, 0x0

    return p0

    .line 257
    :cond_1
    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Client;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    invoke-interface {p2}, Landroid/webkit/WebResourceRequest;->getUrl()Landroid/net/Uri;

    move-result-object p1

    invoke-virtual {p0, p1}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->outside(Landroid/net/Uri;)Z

    move-result p0

    return p0
.end method
