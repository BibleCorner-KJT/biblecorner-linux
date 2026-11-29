.class Ltoday/knowingjesus/biblecorner/Speech$2;
.super Ljava/lang/Object;
.source "Speech.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Ltoday/knowingjesus/biblecorner/Speech;->tell(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Ltoday/knowingjesus/biblecorner/Speech;

.field final synthetic val$js:Ljava/lang/String;


# direct methods
.method constructor <init>(Ltoday/knowingjesus/biblecorner/Speech;Ljava/lang/String;)V
    .locals 0
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 42
    iput-object p1, p0, Ltoday/knowingjesus/biblecorner/Speech$2;->this$0:Ltoday/knowingjesus/biblecorner/Speech;

    iput-object p2, p0, Ltoday/knowingjesus/biblecorner/Speech$2;->val$js:Ljava/lang/String;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .locals 2

    .line 42
    :try_start_0
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/Speech$2;->this$0:Ltoday/knowingjesus/biblecorner/Speech;

    iget-object v0, v0, Ltoday/knowingjesus/biblecorner/Speech;->a:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    iget-object v0, v0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->web:Landroid/webkit/WebView;

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/Speech$2;->val$js:Ljava/lang/String;

    const/4 v1, 0x0

    invoke-virtual {v0, p0, v1}, Landroid/webkit/WebView;->evaluateJavascript(Ljava/lang/String;Landroid/webkit/ValueCallback;)V
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    :catch_0
    return-void
.end method
