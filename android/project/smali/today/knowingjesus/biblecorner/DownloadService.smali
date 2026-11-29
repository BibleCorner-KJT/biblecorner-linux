.class public Ltoday/knowingjesus/biblecorner/DownloadService;
.super Landroid/app/Service;
.source "DownloadService.java"


# static fields
.field static final DONE_ID:I = 0x9

.field static final END:Ljava/lang/String; = "today.knowingjesus.biblecorner.DL_END"

.field static final ID:I = 0x8

.field static final RUN:Ljava/lang/String; = "today.knowingjesus.biblecorner.DL_RUN"

.field static final STOP:Ljava/lang/String; = "today.knowingjesus.biblecorner.DL_STOP"

.field static running:Z = false


# instance fields
.field foreground:Z

.field lastTitle:Ljava/lang/String;

.field wake:Landroid/os/PowerManager$WakeLock;

.field wifi:Landroid/net/wifi/WifiManager$WifiLock;


# direct methods
.method static constructor <clinit>()V
    .locals 0

    return-void
.end method

.method public constructor <init>()V
    .locals 1

    .line 18
    invoke-direct {p0}, Landroid/app/Service;-><init>()V

    const/4 v0, 0x0

    .line 24
    iput-boolean v0, p0, Ltoday/knowingjesus/biblecorner/DownloadService;->foreground:Z

    const-string v0, ""

    .line 25
    iput-object v0, p0, Ltoday/knowingjesus/biblecorner/DownloadService;->lastTitle:Ljava/lang/String;

    return-void
.end method


# virtual methods
.method build(Ljava/lang/String;ILjava/lang/String;)Landroid/app/Notification;
    .locals 5

    .line 53
    new-instance v0, Landroid/app/Notification$Builder;

    const-string v1, "downloads"

    invoke-direct {v0, p0, v1}, Landroid/app/Notification$Builder;-><init>(Landroid/content/Context;Ljava/lang/String;)V

    .line 54
    sget v1, Landroid/R$drawable;->stat_sys_download:I

    invoke-virtual {v0, v1}, Landroid/app/Notification$Builder;->setSmallIcon(I)Landroid/app/Notification$Builder;

    .line 55
    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result v1

    if-lez v1, :cond_0

    goto :goto_0

    :cond_0
    const p1, 0x7f060008

    invoke-virtual {p0, p1}, Ltoday/knowingjesus/biblecorner/DownloadService;->getString(I)Ljava/lang/String;

    move-result-object p1

    :goto_0
    invoke-virtual {v0, p1}, Landroid/app/Notification$Builder;->setContentTitle(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;

    .line 56
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    if-ltz p2, :cond_1

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v1, p2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v2, "%"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    goto :goto_1

    :cond_1
    const-string v1, ""

    :goto_1
    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p3}, Ljava/lang/String;->length()I

    move-result v1

    if-lez v1, :cond_2

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "  \u00b7  "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p3

    goto :goto_2

    :cond_2
    const-string p3, ""

    :goto_2
    invoke-virtual {p1, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v0, p1}, Landroid/app/Notification$Builder;->setContentText(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;

    const/16 p1, 0x64

    .line 57
    invoke-static {p1, p2}, Ljava/lang/Math;->min(II)I

    move-result p3

    const/4 v1, 0x0

    invoke-static {v1, p3}, Ljava/lang/Math;->max(II)I

    move-result p3

    const/4 v2, 0x1

    if-gez p2, :cond_3

    move p2, v2

    goto :goto_3

    :cond_3
    move p2, v1

    :goto_3
    invoke-virtual {v0, p1, p3, p2}, Landroid/app/Notification$Builder;->setProgress(IIZ)Landroid/app/Notification$Builder;

    .line 58
    invoke-virtual {v0, v2}, Landroid/app/Notification$Builder;->setOngoing(Z)Landroid/app/Notification$Builder;

    invoke-virtual {v0, v2}, Landroid/app/Notification$Builder;->setOnlyAlertOnce(Z)Landroid/app/Notification$Builder;

    invoke-virtual {v0, v1}, Landroid/app/Notification$Builder;->setShowWhen(Z)Landroid/app/Notification$Builder;

    .line 59
    invoke-virtual {p0}, Ltoday/knowingjesus/biblecorner/DownloadService;->open()Landroid/app/PendingIntent;

    move-result-object p1

    invoke-virtual {v0, p1}, Landroid/app/Notification$Builder;->setContentIntent(Landroid/app/PendingIntent;)Landroid/app/Notification$Builder;

    .line 60
    new-instance p1, Landroid/content/Intent;

    const-class p2, Ltoday/knowingjesus/biblecorner/DownloadService;

    invoke-direct {p1, p0, p2}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V

    const-string p2, "today.knowingjesus.biblecorner.DL_STOP"

    invoke-virtual {p1, p2}, Landroid/content/Intent;->setAction(Ljava/lang/String;)Landroid/content/Intent;

    .line 61
    new-instance p2, Landroid/app/Notification$Action$Builder;

    sget p3, Landroid/R$drawable;->ic_menu_close_clear_cancel:I

    invoke-static {p0, p3}, Landroid/graphics/drawable/Icon;->createWithResource(Landroid/content/Context;I)Landroid/graphics/drawable/Icon;

    move-result-object p3

    const v1, 0x7f060007

    invoke-virtual {p0, v1}, Ltoday/knowingjesus/biblecorner/DownloadService;->getString(I)Ljava/lang/String;

    move-result-object v1

    const/16 v2, 0xc

    sget v3, Landroid/app/PendingIntent;->FLAG_IMMUTABLE:I

    sget v4, Landroid/app/PendingIntent;->FLAG_UPDATE_CURRENT:I

    or-int/2addr v3, v4

    .line 62
    invoke-static {p0, v2, p1, v3}, Landroid/app/PendingIntent;->getService(Landroid/content/Context;ILandroid/content/Intent;I)Landroid/app/PendingIntent;

    move-result-object p0

    invoke-direct {p2, p3, v1, p0}, Landroid/app/Notification$Action$Builder;-><init>(Landroid/graphics/drawable/Icon;Ljava/lang/CharSequence;Landroid/app/PendingIntent;)V

    invoke-virtual {p2}, Landroid/app/Notification$Action$Builder;->build()Landroid/app/Notification$Action;

    move-result-object p0

    .line 61
    invoke-virtual {v0, p0}, Landroid/app/Notification$Builder;->addAction(Landroid/app/Notification$Action;)Landroid/app/Notification$Builder;

    .line 63
    invoke-virtual {v0}, Landroid/app/Notification$Builder;->build()Landroid/app/Notification;

    move-result-object p0

    return-object p0
.end method

.method finish(Z)V
    .locals 2

    .line 86
    sget-object v0, Ltoday/knowingjesus/biblecorner/DownloadService;->NOTIFICATION_SERVICE:Ljava/lang/String;

    invoke-virtual {p0, v0}, Ltoday/knowingjesus/biblecorner/DownloadService;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/app/NotificationManager;

    .line 87
    iget-boolean v1, p0, Ltoday/knowingjesus/biblecorner/DownloadService;->foreground:Z

    if-eqz v1, :cond_0

    sget v1, Landroid/app/Service;->STOP_FOREGROUND_REMOVE:I

    invoke-virtual {p0, v1}, Ltoday/knowingjesus/biblecorner/DownloadService;->stopForeground(I)V

    const/4 v1, 0x0

    iput-boolean v1, p0, Ltoday/knowingjesus/biblecorner/DownloadService;->foreground:Z

    :cond_0
    const/16 v1, 0x8

    .line 88
    invoke-virtual {v0, v1}, Landroid/app/NotificationManager;->cancel(I)V

    if-eqz p1, :cond_1

    .line 89
    iget-object p1, p0, Ltoday/knowingjesus/biblecorner/DownloadService;->lastTitle:Ljava/lang/String;

    invoke-virtual {p1}, Ljava/lang/String;->length()I

    move-result p1

    if-lez p1, :cond_1

    sget-boolean p1, Ltoday/knowingjesus/biblecorner/LauncherActivity;->visible:Z

    if-nez p1, :cond_1

    .line 90
    new-instance p1, Landroid/app/Notification$Builder;

    const-string v1, "downloads"

    invoke-direct {p1, p0, v1}, Landroid/app/Notification$Builder;-><init>(Landroid/content/Context;Ljava/lang/String;)V

    .line 91
    sget v1, Landroid/R$drawable;->stat_sys_download_done:I

    invoke-virtual {p1, v1}, Landroid/app/Notification$Builder;->setSmallIcon(I)Landroid/app/Notification$Builder;

    const v1, 0x7f060006

    invoke-virtual {p0, v1}, Ltoday/knowingjesus/biblecorner/DownloadService;->getString(I)Ljava/lang/String;

    move-result-object v1

    invoke-virtual {p1, v1}, Landroid/app/Notification$Builder;->setContentTitle(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;

    iget-object v1, p0, Ltoday/knowingjesus/biblecorner/DownloadService;->lastTitle:Ljava/lang/String;

    invoke-virtual {p1, v1}, Landroid/app/Notification$Builder;->setContentText(Ljava/lang/CharSequence;)Landroid/app/Notification$Builder;

    const/4 v1, 0x1

    .line 92
    invoke-virtual {p1, v1}, Landroid/app/Notification$Builder;->setAutoCancel(Z)Landroid/app/Notification$Builder;

    invoke-virtual {p0}, Ltoday/knowingjesus/biblecorner/DownloadService;->open()Landroid/app/PendingIntent;

    move-result-object v1

    invoke-virtual {p1, v1}, Landroid/app/Notification$Builder;->setContentIntent(Landroid/app/PendingIntent;)Landroid/app/Notification$Builder;

    const/16 v1, 0x9

    .line 93
    invoke-virtual {p1}, Landroid/app/Notification$Builder;->build()Landroid/app/Notification;

    move-result-object p1

    invoke-virtual {v0, v1, p1}, Landroid/app/NotificationManager;->notify(ILandroid/app/Notification;)V

    .line 95
    :cond_1
    invoke-virtual {p0}, Ltoday/knowingjesus/biblecorner/DownloadService;->stopSelf()V

    return-void
.end method

.method public onBind(Landroid/content/Intent;)Landroid/os/IBinder;
    .locals 0

    const/4 p0, 0x0

    return-object p0
.end method

.method public onCreate()V
    .locals 5

    .line 29
    invoke-super {p0}, Landroid/app/Service;->onCreate()V

    const/4 v0, 0x1

    .line 30
    sput-boolean v0, Ltoday/knowingjesus/biblecorner/DownloadService;->running:Z

    .line 31
    sget-object v0, Ltoday/knowingjesus/biblecorner/DownloadService;->NOTIFICATION_SERVICE:Ljava/lang/String;

    invoke-virtual {p0, v0}, Ltoday/knowingjesus/biblecorner/DownloadService;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/app/NotificationManager;

    .line 32
    new-instance v1, Landroid/app/NotificationChannel;

    const-string v2, "downloads"

    const v3, 0x7f060005

    invoke-virtual {p0, v3}, Ltoday/knowingjesus/biblecorner/DownloadService;->getString(I)Ljava/lang/String;

    move-result-object v3

    sget v4, Landroid/app/NotificationManager;->IMPORTANCE_LOW:I

    invoke-direct {v1, v2, v3, v4}, Landroid/app/NotificationChannel;-><init>(Ljava/lang/String;Ljava/lang/CharSequence;I)V

    const/4 v2, 0x0

    .line 33
    invoke-virtual {v1, v2}, Landroid/app/NotificationChannel;->setShowBadge(Z)V

    .line 34
    invoke-virtual {v0, v1}, Landroid/app/NotificationManager;->createNotificationChannel(Landroid/app/NotificationChannel;)V

    .line 36
    :try_start_0
    sget-object v0, Ltoday/knowingjesus/biblecorner/DownloadService;->POWER_SERVICE:Ljava/lang/String;

    invoke-virtual {p0, v0}, Ltoday/knowingjesus/biblecorner/DownloadService;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/os/PowerManager;

    sget v1, Landroid/os/PowerManager;->PARTIAL_WAKE_LOCK:I

    const-string v3, "BibleCorner:download"

    invoke-virtual {v0, v1, v3}, Landroid/os/PowerManager;->newWakeLock(ILjava/lang/String;)Landroid/os/PowerManager$WakeLock;

    move-result-object v0

    iput-object v0, p0, Ltoday/knowingjesus/biblecorner/DownloadService;->wake:Landroid/os/PowerManager$WakeLock;

    .line 37
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/DownloadService;->wake:Landroid/os/PowerManager$WakeLock;

    invoke-virtual {v0, v2}, Landroid/os/PowerManager$WakeLock;->setReferenceCounted(Z)V

    .line 38
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/DownloadService;->wake:Landroid/os/PowerManager$WakeLock;

    const-wide v3, 0x1499700

    invoke-virtual {v0, v3, v4}, Landroid/os/PowerManager$WakeLock;->acquire(J)V
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    .line 41
    :catch_0
    :try_start_1
    invoke-virtual {p0}, Ltoday/knowingjesus/biblecorner/DownloadService;->getApplicationContext()Landroid/content/Context;

    move-result-object v0

    sget-object v1, Ltoday/knowingjesus/biblecorner/DownloadService;->WIFI_SERVICE:Ljava/lang/String;

    invoke-virtual {v0, v1}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/net/wifi/WifiManager;

    sget v1, Landroid/net/wifi/WifiManager;->WIFI_MODE_FULL_HIGH_PERF:I

    const-string v3, "BibleCorner:download"

    invoke-virtual {v0, v1, v3}, Landroid/net/wifi/WifiManager;->createWifiLock(ILjava/lang/String;)Landroid/net/wifi/WifiManager$WifiLock;

    move-result-object v0

    iput-object v0, p0, Ltoday/knowingjesus/biblecorner/DownloadService;->wifi:Landroid/net/wifi/WifiManager$WifiLock;

    .line 42
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/DownloadService;->wifi:Landroid/net/wifi/WifiManager$WifiLock;

    invoke-virtual {v0, v2}, Landroid/net/wifi/WifiManager$WifiLock;->setReferenceCounted(Z)V

    .line 43
    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/DownloadService;->wifi:Landroid/net/wifi/WifiManager$WifiLock;

    invoke-virtual {p0}, Landroid/net/wifi/WifiManager$WifiLock;->acquire()V
    :try_end_1
    .catch Ljava/lang/Throwable; {:try_start_1 .. :try_end_1} :catch_1

    :catch_1
    return-void
.end method

.method public onDestroy()V
    .locals 1

    const/4 v0, 0x0

    .line 103
    sput-boolean v0, Ltoday/knowingjesus/biblecorner/DownloadService;->running:Z

    .line 104
    :try_start_0
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/DownloadService;->wake:Landroid/os/PowerManager$WakeLock;

    if-eqz v0, :cond_0

    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/DownloadService;->wake:Landroid/os/PowerManager$WakeLock;

    invoke-virtual {v0}, Landroid/os/PowerManager$WakeLock;->isHeld()Z

    move-result v0

    if-eqz v0, :cond_0

    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/DownloadService;->wake:Landroid/os/PowerManager$WakeLock;

    invoke-virtual {v0}, Landroid/os/PowerManager$WakeLock;->release()V
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    .line 105
    :catch_0
    :cond_0
    :try_start_1
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/DownloadService;->wifi:Landroid/net/wifi/WifiManager$WifiLock;

    if-eqz v0, :cond_1

    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/DownloadService;->wifi:Landroid/net/wifi/WifiManager$WifiLock;

    invoke-virtual {v0}, Landroid/net/wifi/WifiManager$WifiLock;->isHeld()Z

    move-result v0

    if-eqz v0, :cond_1

    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/DownloadService;->wifi:Landroid/net/wifi/WifiManager$WifiLock;

    invoke-virtual {v0}, Landroid/net/wifi/WifiManager$WifiLock;->release()V
    :try_end_1
    .catch Ljava/lang/Throwable; {:try_start_1 .. :try_end_1} :catch_1

    .line 106
    :catch_1
    :cond_1
    invoke-super {p0}, Landroid/app/Service;->onDestroy()V

    return-void
.end method

.method public onStartCommand(Landroid/content/Intent;II)I
    .locals 3

    if-nez p1, :cond_0

    const/4 p2, 0x0

    goto :goto_0

    .line 68
    :cond_0
    invoke-virtual {p1}, Landroid/content/Intent;->getAction()Ljava/lang/String;

    move-result-object p2

    :goto_0
    const-string p3, "today.knowingjesus.biblecorner.DL_STOP"

    .line 69
    invoke-virtual {p3, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p3

    if-eqz p3, :cond_1

    invoke-static {}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->dlStop()V

    sget p0, Ltoday/knowingjesus/biblecorner/DownloadService;->START_NOT_STICKY:I

    return p0

    :cond_1
    const-string p3, "today.knowingjesus.biblecorner.DL_END"

    .line 70
    invoke-virtual {p3, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p3

    const/4 v0, 0x1

    if-eqz p3, :cond_2

    invoke-virtual {p0, v0}, Ltoday/knowingjesus/biblecorner/DownloadService;->finish(Z)V

    sget p0, Ltoday/knowingjesus/biblecorner/DownloadService;->START_NOT_STICKY:I

    return p0

    :cond_2
    const-string p3, "today.knowingjesus.biblecorner.DL_RUN"

    .line 71
    invoke-virtual {p3, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p2

    if-eqz p2, :cond_7

    const-string p2, "title"

    .line 72
    invoke-virtual {p1, p2}, Landroid/content/Intent;->getStringExtra(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    const-string p3, "text"

    invoke-virtual {p1, p3}, Landroid/content/Intent;->getStringExtra(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p3

    if-nez p2, :cond_3

    const-string p2, ""

    .line 73
    :cond_3
    iput-object p2, p0, Ltoday/knowingjesus/biblecorner/DownloadService;->lastTitle:Ljava/lang/String;

    .line 74
    iget-object p2, p0, Ltoday/knowingjesus/biblecorner/DownloadService;->lastTitle:Ljava/lang/String;

    const-string v1, "pct"

    const/4 v2, -0x1

    invoke-virtual {p1, v1, v2}, Landroid/content/Intent;->getIntExtra(Ljava/lang/String;I)I

    move-result p1

    if-nez p3, :cond_4

    const-string p3, ""

    :cond_4
    invoke-virtual {p0, p2, p1, p3}, Ltoday/knowingjesus/biblecorner/DownloadService;->build(Ljava/lang/String;ILjava/lang/String;)Landroid/app/Notification;

    move-result-object p1

    .line 75
    iget-boolean p2, p0, Ltoday/knowingjesus/biblecorner/DownloadService;->foreground:Z

    const/16 p3, 0x8

    if-nez p2, :cond_6

    .line 77
    :try_start_0
    sget p2, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x1d

    if-lt p2, v1, :cond_5

    invoke-virtual {p0, p3, p1, v0}, Ltoday/knowingjesus/biblecorner/DownloadService;->startForeground(ILandroid/app/Notification;I)V

    goto :goto_1

    :cond_5
    invoke-virtual {p0, p3, p1}, Ltoday/knowingjesus/biblecorner/DownloadService;->startForeground(ILandroid/app/Notification;)V

    .line 78
    :goto_1
    iput-boolean v0, p0, Ltoday/knowingjesus/biblecorner/DownloadService;->foreground:Z
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_2

    .line 79
    :catch_0
    sget-object p2, Ltoday/knowingjesus/biblecorner/DownloadService;->NOTIFICATION_SERVICE:Ljava/lang/String;

    invoke-virtual {p0, p2}, Ltoday/knowingjesus/biblecorner/DownloadService;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Landroid/app/NotificationManager;

    invoke-virtual {p0, p3, p1}, Landroid/app/NotificationManager;->notify(ILandroid/app/Notification;)V

    goto :goto_2

    .line 80
    :cond_6
    sget-object p2, Ltoday/knowingjesus/biblecorner/DownloadService;->NOTIFICATION_SERVICE:Ljava/lang/String;

    invoke-virtual {p0, p2}, Ltoday/knowingjesus/biblecorner/DownloadService;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object p0

    check-cast p0, Landroid/app/NotificationManager;

    invoke-virtual {p0, p3, p1}, Landroid/app/NotificationManager;->notify(ILandroid/app/Notification;)V

    .line 82
    :cond_7
    :goto_2
    sget p0, Ltoday/knowingjesus/biblecorner/DownloadService;->START_NOT_STICKY:I

    return p0
.end method

.method public onTaskRemoved(Landroid/content/Intent;)V
    .locals 1

    const/4 v0, 0x0

    .line 99
    invoke-virtual {p0, v0}, Ltoday/knowingjesus/biblecorner/DownloadService;->finish(Z)V

    invoke-super {p0, p1}, Landroid/app/Service;->onTaskRemoved(Landroid/content/Intent;)V

    return-void
.end method

.method open()Landroid/app/PendingIntent;
    .locals 3

    .line 48
    new-instance v0, Landroid/content/Intent;

    const-class v1, Ltoday/knowingjesus/biblecorner/Main;

    invoke-direct {v0, p0, v1}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V

    sget v1, Landroid/content/Intent;->FLAG_ACTIVITY_SINGLE_TOP:I

    sget v2, Landroid/content/Intent;->FLAG_ACTIVITY_REORDER_TO_FRONT:I

    or-int/2addr v1, v2

    invoke-virtual {v0, v1}, Landroid/content/Intent;->setFlags(I)Landroid/content/Intent;

    .line 49
    sget v1, Landroid/app/PendingIntent;->FLAG_IMMUTABLE:I

    sget v2, Landroid/app/PendingIntent;->FLAG_UPDATE_CURRENT:I

    or-int/2addr v1, v2

    const/16 v2, 0xb

    invoke-static {p0, v2, v0, v1}, Landroid/app/PendingIntent;->getActivity(Landroid/content/Context;ILandroid/content/Intent;I)Landroid/app/PendingIntent;

    move-result-object p0

    return-object p0
.end method
