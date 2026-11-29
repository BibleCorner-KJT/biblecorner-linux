.class Ltoday/knowingjesus/biblecorner/LauncherActivity$Chrome;
.super Landroid/webkit/WebChromeClient;
.source "LauncherActivity.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Ltoday/knowingjesus/biblecorner/LauncherActivity;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = "Chrome"
.end annotation


# instance fields
.field final synthetic this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;


# direct methods
.method constructor <init>(Ltoday/knowingjesus/biblecorner/LauncherActivity;)V
    .locals 0

    .line 276
    iput-object p1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Chrome;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    invoke-direct {p0}, Landroid/webkit/WebChromeClient;-><init>()V

    return-void
.end method


# virtual methods
.method public onGeolocationPermissionsShowPrompt(Ljava/lang/String;Landroid/webkit/GeolocationPermissions$Callback;)V
    .locals 4

    .line 297
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Chrome;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    sget-object v1, Landroid/Manifest$permission;->ACCESS_FINE_LOCATION:Ljava/lang/String;

    invoke-virtual {v0, v1}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->checkSelfPermission(Ljava/lang/String;)I

    move-result v0

    sget v1, Landroid/content/pm/PackageManager;->PERMISSION_GRANTED:I

    const/4 v2, 0x1

    const/4 v3, 0x0

    if-eq v0, v1, :cond_1

    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Chrome;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    sget-object v1, Landroid/Manifest$permission;->ACCESS_COARSE_LOCATION:Ljava/lang/String;

    .line 298
    invoke-virtual {v0, v1}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->checkSelfPermission(Ljava/lang/String;)I

    move-result v0

    sget v1, Landroid/content/pm/PackageManager;->PERMISSION_GRANTED:I

    if-ne v0, v1, :cond_0

    goto :goto_0

    .line 299
    :cond_0
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Chrome;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    iput-object p2, v0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->geoCb:Landroid/webkit/GeolocationPermissions$Callback;

    iget-object p2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Chrome;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    iput-object p1, p2, Ltoday/knowingjesus/biblecorner/LauncherActivity;->geoOrigin:Ljava/lang/String;

    .line 300
    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Chrome;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    const/4 p1, 0x2

    new-array p1, p1, [Ljava/lang/String;

    sget-object p2, Landroid/Manifest$permission;->ACCESS_FINE_LOCATION:Ljava/lang/String;

    aput-object p2, p1, v3

    sget-object p2, Landroid/Manifest$permission;->ACCESS_COARSE_LOCATION:Ljava/lang/String;

    aput-object p2, p1, v2

    const/16 p2, 0xc

    invoke-virtual {p0, p1, p2}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->requestPermissions([Ljava/lang/String;I)V

    return-void

    .line 298
    :cond_1
    :goto_0
    invoke-interface {p2, p1, v2, v3}, Landroid/webkit/GeolocationPermissions$Callback;->invoke(Ljava/lang/String;ZZ)V

    return-void
.end method

.method public onHideCustomView()V
    .locals 0

    .line 294
    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Chrome;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    invoke-virtual {p0}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->hideFull()V

    return-void
.end method

.method public onShowCustomView(Landroid/view/View;Landroid/webkit/WebChromeClient$CustomViewCallback;)V
    .locals 3

    .line 287
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Chrome;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    iget-object v0, v0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->fullView:Landroid/view/View;

    if-eqz v0, :cond_0

    invoke-interface {p2}, Landroid/webkit/WebChromeClient$CustomViewCallback;->onCustomViewHidden()V

    return-void

    .line 288
    :cond_0
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Chrome;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    iput-object p1, v0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->fullView:Landroid/view/View;

    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Chrome;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    iput-object p2, v0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->fullCb:Landroid/webkit/WebChromeClient$CustomViewCallback;

    .line 289
    iget-object p2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Chrome;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    iget-object p2, p2, Ltoday/knowingjesus/biblecorner/LauncherActivity;->root:Landroid/widget/FrameLayout;

    new-instance v0, Landroid/widget/FrameLayout$LayoutParams;

    sget v1, Landroid/view/ViewGroup$LayoutParams;->MATCH_PARENT:I

    sget v2, Landroid/view/ViewGroup$LayoutParams;->MATCH_PARENT:I

    invoke-direct {v0, v1, v2}, Landroid/widget/FrameLayout$LayoutParams;-><init>(II)V

    invoke-virtual {p2, p1, v0}, Landroid/widget/FrameLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 290
    iget-object p1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Chrome;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    iget-object p1, p1, Ltoday/knowingjesus/biblecorner/LauncherActivity;->web:Landroid/webkit/WebView;

    sget p2, Landroid/view/View;->GONE:I

    invoke-virtual {p1, p2}, Landroid/webkit/WebView;->setVisibility(I)V

    .line 291
    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Chrome;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    invoke-virtual {p0}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->getWindow()Landroid/view/Window;

    move-result-object p0

    invoke-virtual {p0}, Landroid/view/Window;->getDecorView()Landroid/view/View;

    move-result-object p0

    sget p1, Landroid/view/View;->SYSTEM_UI_FLAG_FULLSCREEN:I

    sget p2, Landroid/view/View;->SYSTEM_UI_FLAG_HIDE_NAVIGATION:I

    or-int/2addr p1, p2

    sget p2, Landroid/view/View;->SYSTEM_UI_FLAG_IMMERSIVE_STICKY:I

    or-int/2addr p1, p2

    invoke-virtual {p0, p1}, Landroid/view/View;->setSystemUiVisibility(I)V

    return-void
.end method

.method public onShowFileChooser(Landroid/webkit/WebView;Landroid/webkit/ValueCallback;Landroid/webkit/WebChromeClient$FileChooserParams;)Z
    .locals 1
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Landroid/webkit/WebView;",
            "Landroid/webkit/ValueCallback<",
            "[",
            "Landroid/net/Uri;",
            ">;",
            "Landroid/webkit/WebChromeClient$FileChooserParams;",
            ")Z"
        }
    .end annotation

    .line 279
    iget-object p1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Chrome;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    iget-object p1, p1, Ltoday/knowingjesus/biblecorner/LauncherActivity;->fileCb:Landroid/webkit/ValueCallback;

    const/4 v0, 0x0

    if-eqz p1, :cond_0

    iget-object p1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Chrome;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    iget-object p1, p1, Ltoday/knowingjesus/biblecorner/LauncherActivity;->fileCb:Landroid/webkit/ValueCallback;

    invoke-interface {p1, v0}, Landroid/webkit/ValueCallback;->onReceiveValue(Ljava/lang/Object;)V

    .line 280
    :cond_0
    iget-object p1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Chrome;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    iput-object p2, p1, Ltoday/knowingjesus/biblecorner/LauncherActivity;->fileCb:Landroid/webkit/ValueCallback;

    .line 281
    :try_start_0
    iget-object p1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Chrome;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    invoke-virtual {p3}, Landroid/webkit/WebChromeClient$FileChooserParams;->createIntent()Landroid/content/Intent;

    move-result-object p2

    const/16 p3, 0xb

    invoke-virtual {p1, p2, p3}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->startActivityForResult(Landroid/content/Intent;I)V
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    const/4 p0, 0x1

    return p0

    .line 282
    :catch_0
    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Chrome;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    iput-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->fileCb:Landroid/webkit/ValueCallback;

    const/4 p0, 0x0

    return p0
.end method
