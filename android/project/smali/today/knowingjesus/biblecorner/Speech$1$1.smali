.class Ltoday/knowingjesus/biblecorner/Speech$1$1;
.super Landroid/speech/tts/UtteranceProgressListener;
.source "Speech.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ltoday/knowingjesus/biblecorner/Speech$1;->onInit(I)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$1:Ltoday/knowingjesus/biblecorner/Speech$1;


# direct methods
.method constructor <init>(Ltoday/knowingjesus/biblecorner/Speech$1;)V
    .locals 0

    .line 26
    iput-object p1, p0, Ltoday/knowingjesus/biblecorner/Speech$1$1;->this$1:Ltoday/knowingjesus/biblecorner/Speech$1;

    invoke-direct {p0}, Landroid/speech/tts/UtteranceProgressListener;-><init>()V

    return-void
.end method


# virtual methods
.method public onDone(Ljava/lang/String;)V
    .locals 2

    .line 28
    invoke-static {p1}, Ltoday/knowingjesus/biblecorner/Speech;->last(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_0

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/Speech$1$1;->this$1:Ltoday/knowingjesus/biblecorner/Speech$1;

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/Speech$1;->this$0:Ltoday/knowingjesus/biblecorner/Speech;

    const-string v0, "end"

    invoke-static {p1}, Ltoday/knowingjesus/biblecorner/Speech;->base(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    const-string v1, ""

    invoke-virtual {p0, v0, p1, v1}, Ltoday/knowingjesus/biblecorner/Speech;->tell(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    :cond_0
    return-void
.end method

.method public onError(Ljava/lang/String;)V
    .locals 2

    .line 29
    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/Speech$1$1;->this$1:Ltoday/knowingjesus/biblecorner/Speech$1;

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/Speech$1;->this$0:Ltoday/knowingjesus/biblecorner/Speech;

    const-string v0, "error"

    invoke-static {p1}, Ltoday/knowingjesus/biblecorner/Speech;->base(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    const-string v1, "synthesis-failed"

    invoke-virtual {p0, v0, p1, v1}, Ltoday/knowingjesus/biblecorner/Speech;->tell(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    return-void
.end method

.method public onStart(Ljava/lang/String;)V
    .locals 2

    const-string v0, "#0"

    .line 27
    invoke-virtual {p1, v0}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_0

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/Speech$1$1;->this$1:Ltoday/knowingjesus/biblecorner/Speech$1;

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/Speech$1;->this$0:Ltoday/knowingjesus/biblecorner/Speech;

    const-string v0, "start"

    invoke-static {p1}, Ltoday/knowingjesus/biblecorner/Speech;->base(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    const-string v1, ""

    invoke-virtual {p0, v0, p1, v1}, Ltoday/knowingjesus/biblecorner/Speech;->tell(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    :cond_0
    return-void
.end method

.method public onStop(Ljava/lang/String;Z)V
    .locals 1

    .line 30
    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/Speech$1$1;->this$1:Ltoday/knowingjesus/biblecorner/Speech$1;

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/Speech$1;->this$0:Ltoday/knowingjesus/biblecorner/Speech;

    const-string p2, "error"

    invoke-static {p1}, Ltoday/knowingjesus/biblecorner/Speech;->base(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    const-string v0, "interrupted"

    invoke-virtual {p0, p2, p1, v0}, Ltoday/knowingjesus/biblecorner/Speech;->tell(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    return-void
.end method
