.class public Ltoday/knowingjesus/biblecorner/Remind;
.super Landroid/content/BroadcastReceiver;
.source "Remind.java"


# static fields
.field static final FIRE:Ljava/lang/String; = "today.knowingjesus.biblecorner.REMIND"

.field static final GAME:Ljava/lang/String; = "today.knowingjesus.biblecorner.GAME"

.field static final POST:Ljava/lang/String; = "today.knowingjesus.biblecorner.POST"

.field static final VERSE:Ljava/lang/String; = "today.knowingjesus.biblecorner.VERSE"


# direct methods
.method public constructor <init>()V
    .locals 0

    .line 12
    invoke-direct {p0}, Landroid/content/BroadcastReceiver;-><init>()V

    return-void
.end method

.method static game(Landroid/content/Context;Z)V
    .locals 9

    .line 22
    :try_start_0
    sget-object v0, Landroid/content/Context;->ALARM_SERVICE:Ljava/lang/String;

    invoke-virtual {p0, v0}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/app/AlarmManager;

    const-string v1, "today.knowingjesus.biblecorner.GAME"

    const/16 v2, 0x40

    .line 23
    invoke-static {p0, v1, v2}, Ltoday/knowingjesus/biblecorner/Remind;->pi(Landroid/content/Context;Ljava/lang/String;I)Landroid/app/PendingIntent;

    move-result-object v1

    invoke-virtual {v0, v1}, Landroid/app/AlarmManager;->cancel(Landroid/app/PendingIntent;)V

    if-nez p1, :cond_0

    return-void

    :cond_0
    const-string p1, "app"

    .line 24
    sget v1, Landroid/content/Context;->MODE_PRIVATE:I

    invoke-virtual {p0, p1, v1}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object p1

    .line 25
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v3

    const-string v1, "g_last"

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v5

    invoke-interface {p1, v1, v5, v6}, Landroid/content/SharedPreferences;->getLong(Ljava/lang/String;J)J

    move-result-wide v5

    sub-long/2addr v3, v5

    const-wide v5, 0x1b7740

    cmp-long p1, v3, v5

    if-gez p1, :cond_1

    const-wide v5, 0x2bf20

    goto :goto_0

    :cond_1
    const-wide v7, 0x1499700

    cmp-long p1, v3, v7

    if-gez p1, :cond_2

    const-wide v5, 0x927c0

    .line 27
    :cond_2
    :goto_0
    sget p1, Landroid/app/AlarmManager;->RTC_WAKEUP:I

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v3

    add-long/2addr v3, v5

    const-string v1, "today.knowingjesus.biblecorner.GAME"

    invoke-static {p0, v1, v2}, Ltoday/knowingjesus/biblecorner/Remind;->pi(Landroid/content/Context;Ljava/lang/String;I)Landroid/app/PendingIntent;

    move-result-object p0

    invoke-virtual {v0, p1, v3, v4, p0}, Landroid/app/AlarmManager;->setAndAllowWhileIdle(IJLandroid/app/PendingIntent;)V
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    :catch_0
    return-void
.end method

.method static one(Landroid/content/Context;Ljava/lang/String;ILjava/lang/String;II)V
    .locals 8

    .line 44
    :try_start_0
    sget-object v0, Landroid/content/Context;->ALARM_SERVICE:Ljava/lang/String;

    invoke-virtual {p0, v0}, Landroid/content/Context;->getSystemService(Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    check-cast v0, Landroid/app/AlarmManager;

    const-string v1, "app"

    .line 45
    sget v2, Landroid/content/Context;->MODE_PRIVATE:I

    invoke-virtual {p0, v1, v2}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v1

    .line 46
    invoke-static {p0, p1, p2}, Ltoday/knowingjesus/biblecorner/Remind;->pi(Landroid/content/Context;Ljava/lang/String;I)Landroid/app/PendingIntent;

    move-result-object v2

    invoke-virtual {v0, v2}, Landroid/app/AlarmManager;->cancel(Landroid/app/PendingIntent;)V

    const-string v2, "v_"

    .line 47
    invoke-virtual {v2, p3}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    const/4 v3, 0x1

    const/4 v4, 0x0

    if-eqz v2, :cond_0

    const-string v2, "n_verse"

    invoke-interface {v1, v2, v3}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result v2

    if-eqz v2, :cond_1

    goto :goto_0

    :cond_0
    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v5, "on"

    invoke-virtual {v2, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-interface {v1, v2, v4}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result v2

    if-nez v2, :cond_2

    :cond_1
    return-void

    .line 48
    :cond_2
    :goto_0
    invoke-static {}, Ljava/util/Calendar;->getInstance()Ljava/util/Calendar;

    move-result-object v2

    const/16 v5, 0xb

    .line 49
    new-instance v6, Ljava/lang/StringBuilder;

    invoke-direct {v6}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v6, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v7, "h"

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    invoke-interface {v1, v6, p4}, Landroid/content/SharedPreferences;->getInt(Ljava/lang/String;I)I

    move-result p4

    invoke-virtual {v2, v5, p4}, Ljava/util/Calendar;->set(II)V

    const/16 p4, 0xc

    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v5, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p3, "m"

    invoke-virtual {v5, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p3

    invoke-interface {v1, p3, p5}, Landroid/content/SharedPreferences;->getInt(Ljava/lang/String;I)I

    move-result p3

    invoke-virtual {v2, p4, p3}, Ljava/util/Calendar;->set(II)V

    const/16 p3, 0xd

    invoke-virtual {v2, p3, v4}, Ljava/util/Calendar;->set(II)V

    const/16 p3, 0xe

    invoke-virtual {v2, p3, v4}, Ljava/util/Calendar;->set(II)V

    .line 50
    invoke-virtual {v2}, Ljava/util/Calendar;->getTimeInMillis()J

    move-result-wide p3

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v4

    const-wide/16 v6, 0x7530

    add-long/2addr v4, v6

    cmp-long p3, p3, v4

    if-gtz p3, :cond_3

    const/4 p3, 0x5

    invoke-virtual {v2, p3, v3}, Ljava/util/Calendar;->add(II)V

    .line 51
    :cond_3
    sget p3, Landroid/app/AlarmManager;->RTC_WAKEUP:I

    invoke-virtual {v2}, Ljava/util/Calendar;->getTimeInMillis()J

    move-result-wide p4

    invoke-static {p0, p1, p2}, Ltoday/knowingjesus/biblecorner/Remind;->pi(Landroid/content/Context;Ljava/lang/String;I)Landroid/app/PendingIntent;

    move-result-object p0

    invoke-virtual {v0, p3, p4, p5, p0}, Landroid/app/AlarmManager;->setAndAllowWhileIdle(IJLandroid/app/PendingIntent;)V
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    :catch_0
    return-void
.end method

.method static pi(Landroid/content/Context;)Landroid/app/PendingIntent;
    .locals 2

    const-string v0, "today.knowingjesus.biblecorner.REMIND"

    const/16 v1, 0x3d

    .line 31
    invoke-static {p0, v0, v1}, Ltoday/knowingjesus/biblecorner/Remind;->pi(Landroid/content/Context;Ljava/lang/String;I)Landroid/app/PendingIntent;

    move-result-object p0

    return-object p0
.end method

.method static pi(Landroid/content/Context;Ljava/lang/String;I)Landroid/app/PendingIntent;
    .locals 2

    .line 33
    new-instance v0, Landroid/content/Intent;

    const-class v1, Ltoday/knowingjesus/biblecorner/Remind;

    invoke-direct {v0, p0, v1}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V

    invoke-virtual {v0, p1}, Landroid/content/Intent;->setAction(Ljava/lang/String;)Landroid/content/Intent;

    .line 34
    sget p1, Landroid/app/PendingIntent;->FLAG_IMMUTABLE:I

    sget v1, Landroid/app/PendingIntent;->FLAG_UPDATE_CURRENT:I

    or-int/2addr p1, v1

    invoke-static {p0, p2, v0, p1}, Landroid/app/PendingIntent;->getBroadcast(Landroid/content/Context;ILandroid/content/Intent;I)Landroid/app/PendingIntent;

    move-result-object p0

    return-object p0
.end method

.method static schedule(Landroid/content/Context;)V
    .locals 12

    const-string v1, "today.knowingjesus.biblecorner.REMIND"

    const-string v3, "r_"

    const/16 v2, 0x3d

    const/4 v4, 0x7

    const/16 v5, 0x1e

    move-object v0, p0

    .line 38
    invoke-static/range {v0 .. v5}, Ltoday/knowingjesus/biblecorner/Remind;->one(Landroid/content/Context;Ljava/lang/String;ILjava/lang/String;II)V

    const-string v7, "today.knowingjesus.biblecorner.POST"

    const-string v9, "p_"

    const/16 v8, 0x3e

    const/4 v10, 0x7

    const/4 v11, 0x0

    move-object v6, p0

    .line 39
    invoke-static/range {v6 .. v11}, Ltoday/knowingjesus/biblecorner/Remind;->one(Landroid/content/Context;Ljava/lang/String;ILjava/lang/String;II)V

    const-string v1, "today.knowingjesus.biblecorner.VERSE"

    const-string v3, "v_"

    const/16 v2, 0x3f

    const/4 v5, 0x0

    .line 40
    invoke-static/range {v0 .. v5}, Ltoday/knowingjesus/biblecorner/Remind;->one(Landroid/content/Context;Ljava/lang/String;ILjava/lang/String;II)V

    return-void
.end method


# virtual methods
.method public onReceive(Landroid/content/Context;Landroid/content/Intent;)V
    .locals 6

    if-nez p2, :cond_0

    const/4 p2, 0x0

    goto :goto_0

    .line 57
    :cond_0
    invoke-virtual {p2}, Landroid/content/Intent;->getAction()Ljava/lang/String;

    move-result-object p2

    :goto_0
    const-string v0, "today.knowingjesus.biblecorner.REMIND"

    .line 58
    invoke-virtual {v0, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_3

    const-string p0, "app"

    .line 59
    sget p2, Landroid/content/Context;->MODE_PRIVATE:I

    invoke-virtual {p1, p0, p2}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object p0

    const-string p2, "r_t"

    const-string v0, ""

    .line 60
    invoke-interface {p0, p2, v0}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    const-string v0, "r_x"

    const-string v1, ""

    invoke-interface {p0, v0, v1}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    .line 61
    invoke-virtual {p2}, Ljava/lang/String;->length()I

    move-result v0

    if-nez v0, :cond_1

    const p2, 0x7f060017

    invoke-virtual {p1, p2}, Landroid/content/Context;->getString(I)Ljava/lang/String;

    move-result-object p2

    :cond_1
    move-object v3, p2

    .line 62
    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result p2

    if-nez p2, :cond_2

    const p0, 0x7f060016

    invoke-virtual {p1, p0}, Landroid/content/Context;->getString(I)Ljava/lang/String;

    move-result-object p0

    :cond_2
    move-object v4, p0

    :try_start_0
    const-string v1, "remind"

    const/16 v2, 0x258

    const-string v5, "https://biblecorner.com/read/?kjt_app=1&kjt_appv=4.25&kjt_go=plan"

    move-object v0, p1

    .line 63
    invoke-static/range {v0 .. v5}, Ltoday/knowingjesus/biblecorner/NoticeJob;->show(Landroid/content/Context;Ljava/lang/String;ILjava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    goto/16 :goto_2

    :cond_3
    const-string v0, "today.knowingjesus.biblecorner.POST"

    .line 64
    invoke-virtual {v0, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_6

    const-string p0, "app"

    .line 65
    sget p2, Landroid/content/Context;->MODE_PRIVATE:I

    invoke-virtual {p1, p0, p2}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object p0

    const-string p2, "p_t"

    const-string v0, ""

    .line 66
    invoke-interface {p0, p2, v0}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    const-string v0, "p_x"

    const-string v1, ""

    invoke-interface {p0, v0, v1}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    .line 67
    invoke-virtual {p2}, Ljava/lang/String;->length()I

    move-result v0

    if-nez v0, :cond_4

    const-string p2, "Verse of the day"

    :cond_4
    move-object v3, p2

    invoke-virtual {p0}, Ljava/lang/String;->length()I

    move-result p2

    if-nez p2, :cond_5

    const-string p0, "Today\'s post is ready: look and send."

    :cond_5
    move-object v4, p0

    :try_start_1
    const-string v1, "remind"

    const/16 v2, 0x259

    const-string v5, "https://biblecorner.com/read/?kjt_app=1&kjt_appv=4.25&kjt_go=post"

    move-object v0, p1

    .line 68
    invoke-static/range {v0 .. v5}, Ltoday/knowingjesus/biblecorner/NoticeJob;->show(Landroid/content/Context;Ljava/lang/String;ILjava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    :try_end_1
    .catch Ljava/lang/Throwable; {:try_start_1 .. :try_end_1} :catch_0

    goto :goto_2

    :cond_6
    const-string v0, "today.knowingjesus.biblecorner.GAME"

    .line 69
    invoke-virtual {v0, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_7

    .line 70
    invoke-virtual {p0}, Ltoday/knowingjesus/biblecorner/Remind;->goAsync()Landroid/content/BroadcastReceiver$PendingResult;

    move-result-object p2

    invoke-virtual {p1}, Landroid/content/Context;->getApplicationContext()Landroid/content/Context;

    move-result-object p1

    .line 71
    new-instance v0, Ltoday/knowingjesus/biblecorner/Remind$1;

    invoke-direct {v0, p0, p1, p2}, Ltoday/knowingjesus/biblecorner/Remind$1;-><init>(Ltoday/knowingjesus/biblecorner/Remind;Landroid/content/Context;Landroid/content/BroadcastReceiver$PendingResult;)V

    invoke-virtual {v0}, Ltoday/knowingjesus/biblecorner/Remind$1;->start()V

    return-void

    :cond_7
    const-string v0, "today.knowingjesus.biblecorner.VERSE"

    .line 73
    invoke-virtual {v0, p2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p2

    if-eqz p2, :cond_8

    .line 75
    invoke-virtual {p0}, Ltoday/knowingjesus/biblecorner/Remind;->goAsync()Landroid/content/BroadcastReceiver$PendingResult;

    move-result-object p2

    invoke-virtual {p1}, Landroid/content/Context;->getApplicationContext()Landroid/content/Context;

    move-result-object v0

    .line 76
    new-instance v1, Ltoday/knowingjesus/biblecorner/Remind$2;

    invoke-direct {v1, p0, v0, p2}, Ltoday/knowingjesus/biblecorner/Remind$2;-><init>(Ltoday/knowingjesus/biblecorner/Remind;Landroid/content/Context;Landroid/content/BroadcastReceiver$PendingResult;)V

    invoke-virtual {v1}, Ltoday/knowingjesus/biblecorner/Remind$2;->start()V

    goto :goto_2

    .line 78
    :cond_8
    invoke-static {p1}, Ltoday/knowingjesus/biblecorner/NoticeJob;->schedule(Landroid/content/Context;)V

    .line 79
    :try_start_2
    new-instance p0, Lorg/json/JSONArray;

    const-string p2, "app"

    sget v0, Landroid/content/Context;->MODE_PRIVATE:I

    invoke-virtual {p1, p2, v0}, Landroid/content/Context;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object p2

    const-string v0, "g_list"

    const-string v1, "[]"

    invoke-interface {p2, v0, v1}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p2

    invoke-direct {p0, p2}, Lorg/json/JSONArray;-><init>(Ljava/lang/String;)V

    invoke-virtual {p0}, Lorg/json/JSONArray;->length()I

    move-result p0

    if-lez p0, :cond_9

    const/4 p0, 0x1

    goto :goto_1

    :cond_9
    const/4 p0, 0x0

    :goto_1
    invoke-static {p1, p0}, Ltoday/knowingjesus/biblecorner/Remind;->game(Landroid/content/Context;Z)V
    :try_end_2
    .catch Ljava/lang/Throwable; {:try_start_2 .. :try_end_2} :catch_0

    .line 81
    :catch_0
    :goto_2
    invoke-static {p1}, Ltoday/knowingjesus/biblecorner/Remind;->schedule(Landroid/content/Context;)V

    .line 82
    invoke-static {p1}, Ltoday/knowingjesus/biblecorner/VerseWidget;->refresh(Landroid/content/Context;)V

    return-void
.end method
