.class Ltoday/knowingjesus/biblecorner/LauncherActivity$2;
.super Ljava/lang/Object;
.source "LauncherActivity.java"

# interfaces
.implements Ljava/lang/Runnable;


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

    .line 130
    iput-object p1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$2;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 0

    .line 130
    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity$2;->this$0:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    invoke-virtual {p0}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->show()V

    return-void
.end method
