.class Ltoday/knowingjesus/biblecorner/Speech;
.super Ljava/lang/Object;
.source "Speech.java"


# instance fields
.field final a:Ltoday/knowingjesus/biblecorner/LauncherActivity;

.field ready:Z

.field tts:Landroid/speech/tts/TextToSpeech;


# direct methods
.method constructor <init>(Ltoday/knowingjesus/biblecorner/LauncherActivity;)V
    .locals 0

    .line 17
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    iput-object p1, p0, Ltoday/knowingjesus/biblecorner/Speech;->a:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    return-void
.end method

.method static base(Ljava/lang/String;)Ljava/lang/String;
    .locals 2

    const/16 v0, 0x23

    .line 37
    invoke-virtual {p0, v0}, Ljava/lang/String;->indexOf(I)I

    move-result v0

    if-gez v0, :cond_0

    goto :goto_0

    :cond_0
    const/4 v1, 0x0

    invoke-virtual {p0, v1, v0}, Ljava/lang/String;->substring(II)Ljava/lang/String;

    move-result-object p0

    :goto_0
    return-object p0
.end method

.method static last(Ljava/lang/String;)Z
    .locals 3

    const-string v0, "#"

    .line 38
    invoke-virtual {p0, v0}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object p0

    array-length v0, p0

    const/4 v1, 0x1

    const/4 v2, 0x3

    if-ge v0, v2, :cond_0

    return v1

    :cond_0
    :try_start_0
    aget-object v0, p0, v1

    invoke-static {v0}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result v0

    const/4 v2, 0x2

    aget-object p0, p0, v2

    invoke-static {p0}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result p0
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    sub-int/2addr p0, v1

    if-ne v0, p0, :cond_1

    goto :goto_0

    :cond_1
    const/4 v1, 0x0

    :catch_0
    :goto_0
    return v1
.end method


# virtual methods
.method init()V
    .locals 3

    .line 21
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/Speech;->tts:Landroid/speech/tts/TextToSpeech;

    if-eqz v0, :cond_0

    return-void

    .line 22
    :cond_0
    new-instance v0, Landroid/speech/tts/TextToSpeech;

    iget-object v1, p0, Ltoday/knowingjesus/biblecorner/Speech;->a:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    new-instance v2, Ltoday/knowingjesus/biblecorner/Speech$1;

    invoke-direct {v2, p0}, Ltoday/knowingjesus/biblecorner/Speech$1;-><init>(Ltoday/knowingjesus/biblecorner/Speech;)V

    invoke-direct {v0, v1, v2}, Landroid/speech/tts/TextToSpeech;-><init>(Landroid/content/Context;Landroid/speech/tts/TextToSpeech$OnInitListener;)V

    iput-object v0, p0, Ltoday/knowingjesus/biblecorner/Speech;->tts:Landroid/speech/tts/TextToSpeech;

    return-void
.end method

.method shutdown()V
    .locals 1

    .line 87
    :try_start_0
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/Speech;->tts:Landroid/speech/tts/TextToSpeech;

    if-eqz v0, :cond_0

    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/Speech;->tts:Landroid/speech/tts/TextToSpeech;

    invoke-virtual {v0}, Landroid/speech/tts/TextToSpeech;->shutdown()V
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    :catch_0
    :cond_0
    const/4 v0, 0x0

    iput-object v0, p0, Ltoday/knowingjesus/biblecorner/Speech;->tts:Landroid/speech/tts/TextToSpeech;

    const/4 v0, 0x0

    iput-boolean v0, p0, Ltoday/knowingjesus/biblecorner/Speech;->ready:Z

    return-void
.end method

.method speak(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;F)V
    .locals 9

    .line 62
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/Speech;->a:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    iget-object v0, v0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->ui:Landroid/os/Handler;

    new-instance v8, Ltoday/knowingjesus/biblecorner/Speech$4;

    move-object v1, v8

    move-object v2, p0

    move-object v3, p1

    move-object v4, p4

    move-object v5, p3

    move v6, p5

    move-object v7, p2

    invoke-direct/range {v1 .. v7}, Ltoday/knowingjesus/biblecorner/Speech$4;-><init>(Ltoday/knowingjesus/biblecorner/Speech;Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;FLjava/lang/String;)V

    invoke-virtual {v0, v8}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    return-void
.end method

.method stop()V
    .locals 2

    .line 85
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/Speech;->a:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    iget-object v0, v0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->ui:Landroid/os/Handler;

    new-instance v1, Ltoday/knowingjesus/biblecorner/Speech$5;

    invoke-direct {v1, p0}, Ltoday/knowingjesus/biblecorner/Speech$5;-><init>(Ltoday/knowingjesus/biblecorner/Speech;)V

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    return-void
.end method

.method tell(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
    .locals 2

    .line 41
    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "window.__kjtTts&&window.__kjtTts(\'"

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p1, "\',\'"

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p1, "[^A-Za-z0-9_-]"

    const-string v1, ""

    invoke-virtual {p2, p1, v1}, Ljava/lang/String;->replaceAll(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p1

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p1, "\',\'"

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p1, "\')"

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    .line 42
    iget-object p2, p0, Ltoday/knowingjesus/biblecorner/Speech;->a:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    iget-object p2, p2, Ltoday/knowingjesus/biblecorner/LauncherActivity;->ui:Landroid/os/Handler;

    new-instance p3, Ltoday/knowingjesus/biblecorner/Speech$2;

    invoke-direct {p3, p0, p1}, Ltoday/knowingjesus/biblecorner/Speech$2;-><init>(Ltoday/knowingjesus/biblecorner/Speech;Ljava/lang/String;)V

    invoke-virtual {p2, p3}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    return-void
.end method

.method voices()Ljava/lang/String;
    .locals 6

    .line 47
    iget-boolean v0, p0, Ltoday/knowingjesus/biblecorner/Speech;->ready:Z

    if-nez v0, :cond_0

    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/Speech;->a:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    iget-object v0, v0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->ui:Landroid/os/Handler;

    new-instance v1, Ltoday/knowingjesus/biblecorner/Speech$3;

    invoke-direct {v1, p0}, Ltoday/knowingjesus/biblecorner/Speech$3;-><init>(Ltoday/knowingjesus/biblecorner/Speech;)V

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    const-string p0, "[]"

    return-object p0

    .line 49
    :cond_0
    :try_start_0
    new-instance v0, Lorg/json/JSONArray;

    invoke-direct {v0}, Lorg/json/JSONArray;-><init>()V

    const-string v1, ""
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_1

    .line 50
    :try_start_1
    iget-object v2, p0, Ltoday/knowingjesus/biblecorner/Speech;->tts:Landroid/speech/tts/TextToSpeech;

    invoke-virtual {v2}, Landroid/speech/tts/TextToSpeech;->getDefaultVoice()Landroid/speech/tts/Voice;

    move-result-object v2

    if-eqz v2, :cond_1

    invoke-virtual {v2}, Landroid/speech/tts/Voice;->getName()Ljava/lang/String;

    move-result-object v2
    :try_end_1
    .catch Ljava/lang/Throwable; {:try_start_1 .. :try_end_1} :catch_0

    move-object v1, v2

    .line 51
    :catch_0
    :cond_1
    :try_start_2
    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/Speech;->tts:Landroid/speech/tts/TextToSpeech;

    invoke-virtual {p0}, Landroid/speech/tts/TextToSpeech;->getVoices()Ljava/util/Set;

    move-result-object p0

    invoke-interface {p0}, Ljava/util/Set;->iterator()Ljava/util/Iterator;

    move-result-object p0

    :goto_0
    invoke-interface {p0}, Ljava/util/Iterator;->hasNext()Z

    move-result v2

    if-eqz v2, :cond_3

    invoke-interface {p0}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v2

    check-cast v2, Landroid/speech/tts/Voice;

    .line 52
    invoke-virtual {v2}, Landroid/speech/tts/Voice;->getFeatures()Ljava/util/Set;

    move-result-object v3

    if-eqz v3, :cond_2

    invoke-virtual {v2}, Landroid/speech/tts/Voice;->getFeatures()Ljava/util/Set;

    move-result-object v3

    sget-object v4, Landroid/speech/tts/TextToSpeech$Engine;->KEY_FEATURE_NOT_INSTALLED:Ljava/lang/String;

    invoke-interface {v3, v4}, Ljava/util/Set;->contains(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_2

    goto :goto_0

    .line 53
    :cond_2
    new-instance v3, Lorg/json/JSONObject;

    invoke-direct {v3}, Lorg/json/JSONObject;-><init>()V

    const-string v4, "n"

    .line 54
    invoke-virtual {v2}, Landroid/speech/tts/Voice;->getName()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v3, v4, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v4, "l"

    invoke-virtual {v2}, Landroid/speech/tts/Voice;->getLocale()Ljava/util/Locale;

    move-result-object v5

    invoke-virtual {v5}, Ljava/util/Locale;->toLanguageTag()Ljava/lang/String;

    move-result-object v5

    invoke-virtual {v3, v4, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Ljava/lang/Object;)Lorg/json/JSONObject;

    const-string v4, "o"

    invoke-virtual {v2}, Landroid/speech/tts/Voice;->isNetworkConnectionRequired()Z

    move-result v5

    xor-int/lit8 v5, v5, 0x1

    invoke-virtual {v3, v4, v5}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    const-string v4, "d"

    invoke-virtual {v2}, Landroid/speech/tts/Voice;->getName()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v2, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v2

    invoke-virtual {v3, v4, v2}, Lorg/json/JSONObject;->put(Ljava/lang/String;Z)Lorg/json/JSONObject;

    .line 55
    invoke-virtual {v0, v3}, Lorg/json/JSONArray;->put(Ljava/lang/Object;)Lorg/json/JSONArray;

    goto :goto_0

    .line 57
    :cond_3
    invoke-virtual {v0}, Lorg/json/JSONArray;->toString()Ljava/lang/String;

    move-result-object p0
    :try_end_2
    .catch Ljava/lang/Throwable; {:try_start_2 .. :try_end_2} :catch_1

    return-object p0

    :catch_1
    const-string p0, "[]"

    return-object p0
.end method
