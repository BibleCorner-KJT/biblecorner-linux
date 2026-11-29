.class Ltoday/knowingjesus/biblecorner/Speech$1;
.super Ljava/lang/Object;
.source "Speech.java"

# interfaces
.implements Landroid/speech/tts/TextToSpeech$OnInitListener;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ltoday/knowingjesus/biblecorner/Speech;->init()V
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

    .line 22
    iput-object p1, p0, Ltoday/knowingjesus/biblecorner/Speech$1;->this$0:Ltoday/knowingjesus/biblecorner/Speech;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public onInit(I)V
    .locals 2

    .line 24
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/Speech$1;->this$0:Ltoday/knowingjesus/biblecorner/Speech;

    sget v1, Landroid/speech/tts/TextToSpeech;->SUCCESS:I

    if-ne p1, v1, :cond_0

    const/4 p1, 0x1

    goto :goto_0

    :cond_0
    const/4 p1, 0x0

    :goto_0
    iput-boolean p1, v0, Ltoday/knowingjesus/biblecorner/Speech;->ready:Z

    .line 25
    iget-object p1, p0, Ltoday/knowingjesus/biblecorner/Speech$1;->this$0:Ltoday/knowingjesus/biblecorner/Speech;

    iget-boolean p1, p1, Ltoday/knowingjesus/biblecorner/Speech;->ready:Z

    if-nez p1, :cond_1

    return-void

    .line 26
    :cond_1
    iget-object p1, p0, Ltoday/knowingjesus/biblecorner/Speech$1;->this$0:Ltoday/knowingjesus/biblecorner/Speech;

    iget-object p1, p1, Ltoday/knowingjesus/biblecorner/Speech;->tts:Landroid/speech/tts/TextToSpeech;

    new-instance v0, Ltoday/knowingjesus/biblecorner/Speech$1$1;

    invoke-direct {v0, p0}, Ltoday/knowingjesus/biblecorner/Speech$1$1;-><init>(Ltoday/knowingjesus/biblecorner/Speech$1;)V

    invoke-virtual {p1, v0}, Landroid/speech/tts/TextToSpeech;->setOnUtteranceProgressListener(Landroid/speech/tts/UtteranceProgressListener;)I

    .line 32
    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/Speech$1;->this$0:Ltoday/knowingjesus/biblecorner/Speech;

    const-string p1, "ready"

    const-string v0, ""

    const-string v1, ""

    invoke-virtual {p0, p1, v0, v1}, Ltoday/knowingjesus/biblecorner/Speech;->tell(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    return-void
.end method
