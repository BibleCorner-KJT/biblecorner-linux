.class Ltoday/knowingjesus/biblecorner/Speech$4;
.super Ljava/lang/Object;
.source "Speech.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ltoday/knowingjesus/biblecorner/Speech;->speak(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;F)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Ltoday/knowingjesus/biblecorner/Speech;

.field final synthetic val$id:Ljava/lang/String;

.field final synthetic val$lang:Ljava/lang/String;

.field final synthetic val$rate:F

.field final synthetic val$text:Ljava/lang/String;

.field final synthetic val$voice:Ljava/lang/String;


# direct methods
.method constructor <init>(Ltoday/knowingjesus/biblecorner/Speech;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;FLjava/lang/String;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 62
    iput-object p1, p0, Ltoday/knowingjesus/biblecorner/Speech$4;->this$0:Ltoday/knowingjesus/biblecorner/Speech;

    iput-object p2, p0, Ltoday/knowingjesus/biblecorner/Speech$4;->val$id:Ljava/lang/String;

    iput-object p3, p0, Ltoday/knowingjesus/biblecorner/Speech$4;->val$voice:Ljava/lang/String;

    iput-object p4, p0, Ltoday/knowingjesus/biblecorner/Speech$4;->val$lang:Ljava/lang/String;

    iput p5, p0, Ltoday/knowingjesus/biblecorner/Speech$4;->val$rate:F

    iput-object p6, p0, Ltoday/knowingjesus/biblecorner/Speech$4;->val$text:Ljava/lang/String;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 8

    .line 63
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/Speech$4;->this$0:Ltoday/knowingjesus/biblecorner/Speech;

    invoke-virtual {v0}, Ltoday/knowingjesus/biblecorner/Speech;->init()V

    .line 64
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/Speech$4;->this$0:Ltoday/knowingjesus/biblecorner/Speech;

    iget-boolean v0, v0, Ltoday/knowingjesus/biblecorner/Speech;->ready:Z

    if-nez v0, :cond_0

    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/Speech$4;->this$0:Ltoday/knowingjesus/biblecorner/Speech;

    const-string v1, "error"

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/Speech$4;->val$id:Ljava/lang/String;

    const-string v2, "not-allowed"

    invoke-virtual {v0, v1, p0, v2}, Ltoday/knowingjesus/biblecorner/Speech;->tell(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    return-void

    .line 67
    :cond_0
    :try_start_0
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/Speech$4;->val$voice:Ljava/lang/String;

    const/4 v1, 0x0

    if-eqz v0, :cond_2

    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/Speech$4;->val$voice:Ljava/lang/String;

    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v0

    if-lez v0, :cond_2

    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/Speech$4;->this$0:Ltoday/knowingjesus/biblecorner/Speech;

    iget-object v0, v0, Ltoday/knowingjesus/biblecorner/Speech;->tts:Landroid/speech/tts/TextToSpeech;

    invoke-virtual {v0}, Landroid/speech/tts/TextToSpeech;->getVoices()Ljava/util/Set;

    move-result-object v0

    invoke-interface {v0}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object v0

    :cond_1
    invoke-interface {v0}, Ljava/util/Iterator;->hasNext()Z

    move-result v2

    if-eqz v2, :cond_2

    invoke-interface {v0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Landroid/speech/tts/Voice;

    iget-object v3, p0, Ltoday/knowingjesus/biblecorner/Speech$4;->val$voice:Ljava/lang/String;

    invoke-virtual {v2}, Landroid/speech/tts/Voice;->getName()Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_1

    goto :goto_0

    :cond_2
    move-object v2, v1

    :goto_0
    if-eqz v2, :cond_3

    .line 68
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/Speech$4;->this$0:Ltoday/knowingjesus/biblecorner/Speech;

    iget-object v0, v0, Ltoday/knowingjesus/biblecorner/Speech;->tts:Landroid/speech/tts/TextToSpeech;

    invoke-virtual {v0, v2}, Landroid/speech/tts/TextToSpeech;->setVoice(Landroid/speech/tts/Voice;)I

    goto :goto_1

    :cond_3
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/Speech$4;->val$lang:Ljava/lang/String;

    if-eqz v0, :cond_4

    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/Speech$4;->val$lang:Ljava/lang/String;

    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v0

    if-lez v0, :cond_4

    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/Speech$4;->this$0:Ltoday/knowingjesus/biblecorner/Speech;

    iget-object v0, v0, Ltoday/knowingjesus/biblecorner/Speech;->tts:Landroid/speech/tts/TextToSpeech;

    iget-object v2, p0, Ltoday/knowingjesus/biblecorner/Speech$4;->val$lang:Ljava/lang/String;

    const/16 v3, 0x5f

    const/16 v4, 0x2d

    invoke-virtual {v2, v3, v4}, Ljava/lang/String;->replace(CC)Ljava/lang/String;

    move-result-object v2

    invoke-static {v2}, Ljava/util/Locale;->forLanguageTag(Ljava/lang/String;)Ljava/util/Locale;

    move-result-object v2

    invoke-virtual {v0, v2}, Landroid/speech/tts/TextToSpeech;->setLanguage(Ljava/util/Locale;)I

    .line 69
    :cond_4
    :goto_1
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/Speech$4;->this$0:Ltoday/knowingjesus/biblecorner/Speech;

    iget-object v0, v0, Ltoday/knowingjesus/biblecorner/Speech;->tts:Landroid/speech/tts/TextToSpeech;

    const v2, 0x3e99999a    # 0.3f

    const/high16 v3, 0x40400000    # 3.0f

    iget v4, p0, Ltoday/knowingjesus/biblecorner/Speech$4;->val$rate:F

    invoke-static {v3, v4}, Ljava/lang/Math;->min(FF)F

    move-result v3

    invoke-static {v2, v3}, Ljava/lang/Math;->max(FF)F

    move-result v2

    invoke-virtual {v0, v2}, Landroid/speech/tts/TextToSpeech;->setSpeechRate(F)I

    const/16 v0, 0x1f4

    .line 71
    invoke-static {}, Landroid/speech/tts/TextToSpeech;->getMaxSpeechInputLength()I

    move-result v2

    add-int/lit8 v2, v2, -0x64

    invoke-static {v0, v2}, Ljava/lang/Math;->max(II)I

    move-result v0

    .line 72
    new-instance v2, Ljava/util/ArrayList;

    invoke-direct {v2}, Ljava/util/ArrayList;-><init>()V

    .line 73
    iget-object v3, p0, Ltoday/knowingjesus/biblecorner/Speech$4;->val$text:Ljava/lang/String;

    if-nez v3, :cond_5

    const-string v3, ""

    goto :goto_2

    :cond_5
    iget-object v3, p0, Ltoday/knowingjesus/biblecorner/Speech$4;->val$text:Ljava/lang/String;

    .line 74
    :goto_2
    invoke-virtual {v3}, Ljava/lang/String;->length()I

    move-result v4

    const/4 v5, 0x0

    if-le v4, v0, :cond_8

    const-string v4, ". "

    .line 75
    invoke-virtual {v3, v4, v0}, Ljava/lang/String;->lastIndexOf(Ljava/lang/String;I)I

    move-result v4

    const-string v6, "? "

    invoke-virtual {v3, v6, v0}, Ljava/lang/String;->lastIndexOf(Ljava/lang/String;I)I

    move-result v6

    const-string v7, "! "

    invoke-virtual {v3, v7, v0}, Ljava/lang/String;->lastIndexOf(Ljava/lang/String;I)I

    move-result v7

    invoke-static {v6, v7}, Ljava/lang/Math;->max(II)I

    move-result v6

    invoke-static {v4, v6}, Ljava/lang/Math;->max(II)I

    move-result v4

    .line 76
    div-int/lit8 v6, v0, 0x3

    if-ge v4, v6, :cond_6

    const/16 v4, 0x20

    invoke-virtual {v3, v4, v0}, Ljava/lang/String;->lastIndexOf(II)I

    move-result v4

    :cond_6
    div-int/lit8 v6, v0, 0x3

    if-ge v4, v6, :cond_7

    add-int/lit8 v4, v0, -0x1

    :cond_7
    add-int/lit8 v4, v4, 0x1

    .line 77
    invoke-virtual {v3, v5, v4}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v2, v5}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    invoke-virtual {v3, v4}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object v3

    goto :goto_2

    .line 79
    :cond_8
    invoke-virtual {v2, v3}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    .line 80
    :goto_3
    invoke-virtual {v2}, Ljava/util/ArrayList;->size()I

    move-result v0

    if-ge v5, v0, :cond_9

    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/Speech$4;->this$0:Ltoday/knowingjesus/biblecorner/Speech;

    iget-object v0, v0, Ltoday/knowingjesus/biblecorner/Speech;->tts:Landroid/speech/tts/TextToSpeech;

    invoke-virtual {v2, v5}, Ljava/util/ArrayList;->get(I)Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Ljava/lang/CharSequence;

    sget v4, Landroid/speech/tts/TextToSpeech;->QUEUE_ADD:I

    new-instance v6, Ljava/lang/StringBuilder;

    invoke-direct {v6}, Ljava/lang/StringBuilder;-><init>()V

    iget-object v7, p0, Ltoday/knowingjesus/biblecorner/Speech$4;->val$id:Ljava/lang/String;

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v7, "#"

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v6, v5}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    const-string v7, "#"

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v2}, Ljava/util/ArrayList;->size()I

    move-result v7

    invoke-virtual {v6, v7}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v0, v3, v4, v1, v6}, Landroid/speech/tts/TextToSpeech;->speak(Ljava/lang/CharSequence;ILandroid/os/Bundle;Ljava/lang/String;)I
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    add-int/lit8 v5, v5, 0x1

    goto :goto_3

    .line 81
    :catch_0
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/Speech$4;->this$0:Ltoday/knowingjesus/biblecorner/Speech;

    const-string v1, "error"

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/Speech$4;->val$id:Ljava/lang/String;

    const-string v2, "synthesis-failed"

    invoke-virtual {v0, v1, p0, v2}, Ltoday/knowingjesus/biblecorner/Speech;->tell(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V

    :cond_9
    return-void
.end method
