.class Ltoday/knowingjesus/biblecorner/Speech$5;
.super Ljava/lang/Object;
.source "Speech.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ltoday/knowingjesus/biblecorner/Speech;->stop()V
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

    .line 85
    iput-object p1, p0, Ltoday/knowingjesus/biblecorner/Speech$5;->this$0:Ltoday/knowingjesus/biblecorner/Speech;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 1

    .line 85
    :try_start_0
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/Speech$5;->this$0:Ltoday/knowingjesus/biblecorner/Speech;

    iget-object v0, v0, Ltoday/knowingjesus/biblecorner/Speech;->tts:Landroid/speech/tts/TextToSpeech;

    if-eqz v0, :cond_0

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/Speech$5;->this$0:Ltoday/knowingjesus/biblecorner/Speech;

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/Speech;->tts:Landroid/speech/tts/TextToSpeech;

    invoke-virtual {p0}, Landroid/speech/tts/TextToSpeech;->stop()I
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    :catch_0
    :cond_0
    return-void
.end method
