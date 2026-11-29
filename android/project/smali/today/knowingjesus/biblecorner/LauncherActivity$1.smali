.class Ltoday/knowingjesus/biblecorner/LauncherActivity$1;
.super Landroid/webkit/ServiceWorkerClient;
.source "LauncherActivity.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ltoday/knowingjesus/biblecorner/LauncherActivity;->onCreate(Landroid/os/Bundle;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;


# direct methods
.method constructor <init>(Ltoday/knowingjesus/biblecorner/LauncherActivity;)V
    .locals 0

    .line 119
    iput-object p1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$1;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    invoke-direct {p0}, Landroid/webkit/ServiceWorkerClient;-><init>()V

    return-void
.end method


# virtual methods
.method public shouldInterceptRequest(Landroid/webkit/WebResourceRequest;)Landroid/webkit/WebResourceResponse;
    .locals 0

    .line 121
    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$1;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->packed:Ltoday/knowingjesus/biblecorner/Packed;

    invoke-virtual {p0, p1}, Ltoday/knowingjesus/biblecorner/Packed;->serve(Landroid/webkit/WebResourceRequest;)Landroid/webkit/WebResourceResponse;

    move-result-object p0

    return-object p0
.end method
