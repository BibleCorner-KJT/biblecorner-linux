.class Ltoday/knowingjesus/biblecorner/LauncherActivity$Downloads;
.super Ljava/lang/Object;
.source "LauncherActivity.java"

# interfaces
.implements Landroid/webkit/DownloadListener;


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Ltoday/knowingjesus/biblecorner/LauncherActivity;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = "Downloads"
.end annotation


# instance fields
.field final synthetic this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;


# direct methods
.method constructor <init>(Ltoday/knowingjesus/biblecorner/LauncherActivity;)V
    .locals 0

    .line 328
    iput-object p1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Downloads;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onDownloadStart(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;J)V
    .locals 0

    if-eqz p1, :cond_2

    const-string p5, "https:"

    .line 331
    invoke-virtual {p1, p5}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result p5

    if-nez p5, :cond_0

    const-string p5, "http:"

    invoke-virtual {p1, p5}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result p5

    if-nez p5, :cond_0

    goto :goto_1

    .line 333
    :cond_0
    :try_start_0
    invoke-static {p1, p3, p4}, Landroid/webkit/URLUtil;->guessFileName(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p3

    .line 334
    new-instance p5, Landroid/app/DownloadManager$Request;

    invoke-static {p1}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object p6

    invoke-direct {p5, p6}, Landroid/app/DownloadManager$Request;-><init>(Landroid/net/Uri;)V

    .line 335
    invoke-virtual {p5, p4}, Landroid/app/DownloadManager$Request;->setMimeType(Ljava/lang/String;)Landroid/app/DownloadManager$Request;

    .line 336
    invoke-static {}, Landroid/webkit/CookieManager;->getInstance()Landroid/webkit/CookieManager;

    move-result-object p4

    invoke-virtual {p4, p1}, Landroid/webkit/CookieManager;->getCookie(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p4

    if-eqz p4, :cond_1

    const-string p6, "Cookie"

    .line 337
    invoke-virtual {p5, p6, p4}, Landroid/app/DownloadManager$Request;->addRequestHeader(Ljava/lang/String;Ljava/lang/String;)Landroid/app/DownloadManager$Request;

    :cond_1
    const-string p4, "User-Agent"

    .line 338
    invoke-virtual {p5, p4, p2}, Landroid/app/DownloadManager$Request;->addRequestHeader(Ljava/lang/String;Ljava/lang/String;)Landroid/app/DownloadManager$Request;

    .line 339
    invoke-virtual {p5, p3}, Landroid/app/DownloadManager$Request;->setTitle(Ljava/lang/CharSequence;)Landroid/app/DownloadManager$Request;

    .line 340
    sget p2, Landroid/app/DownloadManager$Request;->VISIBILITY_VISIBLE_NOTIFY_COMPLETED:I

    invoke-virtual {p5, p2}, Landroid/app/DownloadManager$Request;->setNotificationVisibility(I)Landroid/app/DownloadManager$Request;

    .line 341
    sget-object p2, Landroid/os/Environment;->DIRECTORY_DOWNLOADS:Ljava/lang/String;

    invoke-virtual {p5, p2, p3}, Landroid/app/DownloadManager$Request;->setDestinationInExternalPublicDir(Ljava/lang/String;Ljava/lang/String;)Landroid/app/DownloadManager$Request;

    .line 342
    iget-object p2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Downloads;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    sget-object p4, Landroid/content/Context;->DOWNLOAD_SERVICE:Ljava/lang/String;

    invoke-virtual {p2, p4}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p2

    check-cast p2, Landroid/app/DownloadManager;

    invoke-virtual {p2, p5}, Landroid/app/DownloadManager;->enqueue(Landroid/app/DownloadManager$Request;)J

    .line 343
    iget-object p2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Downloads;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    new-instance p4, Ljava/lang/StringBuilder;

    invoke-direct {p4}, Ljava/lang/StringBuilder;-><init>()V

    iget-object p5, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Downloads;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    const p6, 0x7f060008

    invoke-virtual {p5, p6}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->getString(I)Ljava/lang/String;

    move-result-object p5

    invoke-virtual {p4, p5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p5, " "

    invoke-virtual {p4, p5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p4, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p4}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p3

    invoke-virtual {p2, p3}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->toast(Ljava/lang/String;)V
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_0

    .line 344
    :catch_0
    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Downloads;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    invoke-static {p1}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object p1

    invoke-virtual {p0, p1}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->outside(Landroid/net/Uri;)Z

    :goto_0
    return-void

    :cond_2
    :goto_1
    return-void
.end method
