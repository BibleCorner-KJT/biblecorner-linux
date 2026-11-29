.class Ltoday/knowingjesus/biblecorner/LauncherActivity$Client$1;
.super Ljava/lang/Object;
.source "LauncherActivity.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ltoday/knowingjesus/biblecorner/LauncherActivity$Client;->onPageFinished(Landroid/webkit/WebView;Ljava/lang/String;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Client;


# direct methods
.method constructor <init>(Ltoday/knowingjesus/biblecorner/LauncherActivity$Client;)V
    .locals 0

    .line 266
    iput-object p1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Client$1;->this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Client;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 0

    .line 266
    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Client$1;->this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Client;

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Client;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    invoke-virtual {p0}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->askNotesOnce()V

    return-void
.end method
