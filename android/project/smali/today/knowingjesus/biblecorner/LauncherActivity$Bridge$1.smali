.class Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$1;
.super Ljava/lang/Object;
.source "LauncherActivity.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;->addEvent(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;IIII)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

.field final synthetic val$d:I

.field final synthetic val$days:I

.field final synthetic val$desc:Ljava/lang/String;

.field final synthetic val$m:I

.field final synthetic val$title:Ljava/lang/String;

.field final synthetic val$y:I


# direct methods
.method constructor <init>(Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;IIIILjava/lang/String;Ljava/lang/String;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 415
    iput-object p1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$1;->this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

    iput p2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$1;->val$y:I

    iput p3, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$1;->val$m:I

    iput p4, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$1;->val$d:I

    iput p5, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$1;->val$days:I

    iput-object p6, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$1;->val$title:Ljava/lang/String;

    iput-object p7, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$1;->val$desc:Ljava/lang/String;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 9

    :try_start_0
    const-string v0, "UTC"

    .line 417
    invoke-static {v0}, Ljava/util/TimeZone;->getTimeZone(Ljava/lang/String;)Ljava/util/TimeZone;

    move-result-object v0

    invoke-static {v0}, Ljava/util/Calendar;->getInstance(Ljava/util/TimeZone;)Ljava/util/Calendar;

    move-result-object v0

    invoke-virtual {v0}, Ljava/util/Calendar;->clear()V

    iget v2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$1;->val$y:I

    iget v1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$1;->val$m:I

    const/4 v8, 0x1

    add-int/lit8 v3, v1, -0x1

    iget v4, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$1;->val$d:I

    const/4 v5, 0x0

    const/4 v6, 0x0

    const/4 v7, 0x0

    move-object v1, v0

    invoke-virtual/range {v1 .. v7}, Ljava/util/Calendar;->set(IIIIII)V

    .line 418
    invoke-virtual {v0}, Ljava/util/Calendar;->getTimeInMillis()J

    move-result-wide v0

    iget v2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$1;->val$days:I

    invoke-static {v8, v2}, Ljava/lang/Math;->max(II)I

    move-result v2

    int-to-long v2, v2

    const-wide v4, 0x5265c00

    mul-long/2addr v2, v4

    add-long/2addr v2, v0

    .line 419
    new-instance v4, Landroid/content/Intent;

    const-string v5, "android.intent.action.INSERT"

    const-string v6, "content://com.android.calendar/events"

    invoke-static {v6}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object v6

    invoke-direct {v4, v5, v6}, Landroid/content/Intent;-><init>(Ljava/lang/String;Landroid/net/Uri;)V

    const-string v5, "beginTime"

    .line 420
    invoke-virtual {v4, v5, v0, v1}, Landroid/content/Intent;->putExtra(Ljava/lang/String;J)Landroid/content/Intent;

    const-string v0, "endTime"

    invoke-virtual {v4, v0, v2, v3}, Landroid/content/Intent;->putExtra(Ljava/lang/String;J)Landroid/content/Intent;

    const-string v0, "allDay"

    invoke-virtual {v4, v0, v8}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Z)Landroid/content/Intent;

    const-string v0, "title"

    .line 421
    iget-object v1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$1;->val$title:Ljava/lang/String;

    if-nez v1, :cond_0

    const-string v1, ""

    goto :goto_0

    :cond_0
    iget-object v1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$1;->val$title:Ljava/lang/String;

    :goto_0
    invoke-virtual {v4, v0, v1}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;

    const-string v0, "description"

    iget-object v1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$1;->val$desc:Ljava/lang/String;

    if-nez v1, :cond_1

    const-string v1, ""

    goto :goto_1

    :cond_1
    iget-object v1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$1;->val$desc:Ljava/lang/String;

    :goto_1
    invoke-virtual {v4, v0, v1}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;

    .line 422
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$1;->this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

    iget-object v0, v0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    invoke-virtual {v0, v4}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->startActivity(Landroid/content/Intent;)V
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_2

    .line 424
    :catch_0
    :try_start_1
    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge$1;->this$1:Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    const-string v0, "No calendar app found"

    sget v1, Landroid/widget/Toast;->LENGTH_LONG:I

    invoke-static {p0, v0, v1}, Landroid/widget/Toast;->makeText(Landroid/content/Context;Ljava/lang/CharSequence;I)Landroid/widget/Toast;

    move-result-object p0

    invoke-virtual {p0}, Landroid/widget/Toast;->show()V
    :try_end_1
    .catch Ljava/lang/Throwable; {:try_start_1 .. :try_end_1} :catch_1

    :catch_1
    :goto_2
    return-void
.end method
