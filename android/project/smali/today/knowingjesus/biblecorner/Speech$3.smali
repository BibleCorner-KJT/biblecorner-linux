.class Ltoday/knowingjesus/biblecorner/Speech$3;
.super Ljava/lang/Object;
.source "Speech.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ltoday/knowingjesus/biblecorner/Speech;->voices()Ljava/lang/String;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Ltoday/knowingjesus/biblecorner/Speech;


# direct methods
.method constructor <init>(Ltoday/knowingjesus/biblecorner/Speech;)V
    .locals 0

    .line 47
    iput-object p1, p0, Ltoday/knowingjesus/biblecorner/Speech$3;->this$0:Ltoday/knowingjesus/biblecorner/Speech;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 0

    .line 47
    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/Speech$3;->this$0:Ltoday/knowingjesus/biblecorner/Speech;

    invoke-virtual {p0}, Ltoday/knowingjesus/biblecorner/Speech;->init()V

    return-void
.end method
