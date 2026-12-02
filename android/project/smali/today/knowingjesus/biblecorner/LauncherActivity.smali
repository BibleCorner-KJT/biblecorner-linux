.class public Ltoday/knowingjesus/biblecorner/LauncherActivity;
.super Landroid/app/Activity;
.source "LauncherActivity.java"


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;,
        Ltoday/knowingjesus/biblecorner/LauncherActivity$Client;,
        Ltoday/knowingjesus/biblecorner/LauncherActivity$Chrome;,
        Ltoday/knowingjesus/biblecorner/LauncherActivity$Downloads;
    }
.end annotation


# static fields
.field static final HOME:Ljava/lang/String; = "https://biblecorner.com/read/?kjt_app=1&kjt_appv=4.23"

.field static final ICON_DEFAULT:Ljava/lang/String; = "Purple"

.field static final ICON_GONE:Ljava/lang/String; = "Golden,RoyalBlue,RoyalPurple,BlueCross,Teal,Violet"

.field static final ICON_NAMES:Ljava/lang/String; = "Purple,Navy,Black,Green,Wine"

.field static final REQ_FILE:I = 0xb

.field static final REQ_LOC:I = 0xc

.field static final REQ_NOTE:I = 0xd

.field static final VER:Ljava/lang/String; = "4.23"

.field static live:Ltoday/knowingjesus/biblecorner/LauncherActivity; = null

.field static visible:Z = false


# instance fields
.field askedOnce:Z

.field fileCb:Landroid/webkit/ValueCallback;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Landroid/webkit/ValueCallback<",
            "[",
            "Landroid/net/Uri;",
            ">;"
        }
    .end annotation
.end field

.field fullCb:Landroid/webkit/WebChromeClient$CustomViewCallback;

.field fullView:Landroid/view/View;

.field geoCb:Landroid/webkit/GeolocationPermissions$Callback;

.field geoOrigin:Ljava/lang/String;

.field final key:Ljava/lang/String;

.field packed:Ltoday/knowingjesus/biblecorner/Packed;

.field root:Landroid/widget/FrameLayout;

.field shown:Z

.field final speech:Ltoday/knowingjesus/biblecorner/Speech;

.field final ui:Landroid/os/Handler;

.field web:Landroid/webkit/WebView;


# direct methods
.method static constructor <clinit>()V
    .locals 0

    return-void
.end method

.method public constructor <init>()V
    .locals 3

    .line 47
    invoke-direct {p0}, Landroid/app/Activity;-><init>()V

    const/4 v0, 0x0

    .line 63
    iput-boolean v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->shown:Z

    .line 65
    invoke-static {}, Ljava/util/UUID;->randomUUID()Ljava/util/UUID;

    move-result-object v1

    invoke-virtual {v1}, Ljava/util/UUID;->toString()Ljava/lang/String;

    move-result-object v1

    iput-object v1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->key:Ljava/lang/String;

    .line 66
    new-instance v1, Landroid/os/Handler;

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v2

    invoke-direct {v1, v2}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    iput-object v1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->ui:Landroid/os/Handler;

    .line 67
    new-instance v1, Ltoday/knowingjesus/biblecorner/Speech;

    invoke-direct {v1, p0}, Ltoday/knowingjesus/biblecorner/Speech;-><init>(Ltoday/knowingjesus/biblecorner/LauncherActivity;)V

    iput-object v1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->speech:Ltoday/knowingjesus/biblecorner/Speech;

    .line 244
    iput-boolean v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->askedOnce:Z

    return-void
.end method

.method static control(Ljava/lang/String;)V
    .locals 3

    invoke-static {p0}, Ltoday/knowingjesus/biblecorner/Player;->control(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :kjt_web

    return-void

    :kjt_web

    .line 726
    sget-object v0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->live:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    if-nez v0, :cond_0

    return-void

    .line 728
    :cond_0
    iget-object v1, v0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->ui:Landroid/os/Handler;

    new-instance v2, Ltoday/knowingjesus/biblecorner/LauncherActivity$5;

    invoke-direct {v2, v0, p0}, Ltoday/knowingjesus/biblecorner/LauncherActivity$5;-><init>(Ltoday/knowingjesus/biblecorner/LauncherActivity;Ljava/lang/String;)V

    invoke-virtual {v1, v2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    return-void
.end method

.method static dlStop()V
    .locals 3

    .line 719
    sget-object v0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->live:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    if-nez v0, :cond_0

    return-void

    .line 721
    :cond_0
    iget-object v1, v0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->ui:Landroid/os/Handler;

    new-instance v2, Ltoday/knowingjesus/biblecorner/LauncherActivity$4;

    invoke-direct {v2, v0}, Ltoday/knowingjesus/biblecorner/LauncherActivity$4;-><init>(Ltoday/knowingjesus/biblecorner/LauncherActivity;)V

    invoke-virtual {v1, v2}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    return-void
.end method

.method static ours(Ljava/lang/String;)Z
    .locals 2

    const/4 v0, 0x0

    if-nez p0, :cond_0

    return v0

    .line 153
    :cond_0
    invoke-virtual {p0}, Ljava/lang/String;->toLowerCase()Ljava/lang/String;

    move-result-object p0

    const-string v1, "biblecorner.com"

    .line 154
    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_1

    const-string v1, ".biblecorner.com"

    invoke-virtual {p0, v1}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result v1

    if-nez v1, :cond_1

    const-string v1, "knowingjesus.today"

    invoke-virtual {p0, v1}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_1

    const-string v1, ".knowingjesus.today"

    invoke-virtual {p0, v1}, Ljava/lang/String;->endsWith(Ljava/lang/String;)Z

    move-result p0

    if-eqz p0, :cond_2

    :cond_1
    const/4 v0, 0x1

    :cond_2
    return v0
.end method


# virtual methods
.method askNotesOnce()V
    .locals 3

    .line 238
    sget v0, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v1, 0x21

    if-lt v0, v1, :cond_2

    const-string v0, "android.permission.POST_NOTIFICATIONS"

    invoke-virtual {p0, v0}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->checkSelfPermission(Ljava/lang/String;)I

    move-result v0

    sget v1, Landroid/content/pm/PackageManager;->PERMISSION_GRANTED:I

    if-ne v0, v1, :cond_0

    goto :goto_0

    :cond_0
    const-string v0, "app"

    .line 239
    sget v1, Ltoday/knowingjesus/biblecorner/LauncherActivity;->MODE_PRIVATE:I

    invoke-virtual {p0, v0, v1}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object v0

    const-string v1, "asked_note"

    const/4 v2, 0x0

    .line 240
    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences;->getBoolean(Ljava/lang/String;Z)Z

    move-result v1

    if-eqz v1, :cond_1

    return-void

    .line 241
    :cond_1
    invoke-interface {v0}, Landroid/content/SharedPreferences;->edit()Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    const-string v1, "asked_note"

    const/4 v2, 0x1

    invoke-interface {v0, v1, v2}, Landroid/content/SharedPreferences$Editor;->putBoolean(Ljava/lang/String;Z)Landroid/content/SharedPreferences$Editor;

    move-result-object v0

    invoke-interface {v0}, Landroid/content/SharedPreferences$Editor;->apply()V

    const-string v0, "android.permission.POST_NOTIFICATIONS"

    .line 242
    filled-new-array {v0}, [Ljava/lang/String;

    move-result-object v0

    const/16 v1, 0xd

    invoke-virtual {p0, v0, v1}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->requestPermissions([Ljava/lang/String;I)V

    return-void

    :cond_2
    :goto_0
    return-void
.end method

.method bars(Landroid/view/Window;)V
    .locals 1

    .line 139
    invoke-virtual {p0}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->dark()Z

    move-result p0

    if-eqz p0, :cond_0

    const v0, -0xe4ede0

    goto :goto_0

    :cond_0
    const v0, -0xc1f6c1

    .line 140
    :goto_0
    invoke-virtual {p1, v0}, Landroid/view/Window;->setStatusBarColor(I)V

    if-eqz p0, :cond_1

    const p0, -0xedf3ea

    goto :goto_1

    :cond_1
    const p0, -0xd5f5d4

    .line 141
    :goto_1
    invoke-virtual {p1, p0}, Landroid/view/Window;->setNavigationBarColor(I)V

    return-void
.end method

.method dark()Z
    .locals 2

    const/4 v0, 0x0

    .line 136
    :try_start_0
    invoke-virtual {p0}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->getResources()Landroid/content/res/Resources;

    move-result-object p0

    invoke-virtual {p0}, Landroid/content/res/Resources;->getConfiguration()Landroid/content/res/Configuration;

    move-result-object p0

    iget p0, p0, Landroid/content/res/Configuration;->uiMode:I

    sget v1, Landroid/content/res/Configuration;->UI_MODE_NIGHT_MASK:I

    and-int/2addr p0, v1

    sget v1, Landroid/content/res/Configuration;->UI_MODE_NIGHT_YES:I
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    if-ne p0, v1, :cond_0

    const/4 v0, 0x1

    :catch_0
    :cond_0
    return v0
.end method

.method hideFull()V
    .locals 3

    .line 305
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->fullView:Landroid/view/View;

    if-nez v0, :cond_0

    return-void

    .line 306
    :cond_0
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->root:Landroid/widget/FrameLayout;

    iget-object v1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->fullView:Landroid/view/View;

    invoke-virtual {v0, v1}, Landroid/widget/FrameLayout;->removeView(Landroid/view/View;)V

    const/4 v0, 0x0

    iput-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->fullView:Landroid/view/View;

    .line 307
    iget-object v1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->web:Landroid/webkit/WebView;

    sget v2, Landroid/view/View;->VISIBLE:I

    invoke-virtual {v1, v2}, Landroid/webkit/WebView;->setVisibility(I)V

    .line 308
    invoke-virtual {p0}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->getWindow()Landroid/view/Window;

    move-result-object v1

    invoke-virtual {v1}, Landroid/view/Window;->getDecorView()Landroid/view/View;

    move-result-object v1

    sget v2, Landroid/view/View;->SYSTEM_UI_FLAG_VISIBLE:I

    invoke-virtual {v1, v2}, Landroid/view/View;->setSystemUiVisibility(I)V

    .line 309
    iget-object v1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->fullCb:Landroid/webkit/WebChromeClient$CustomViewCallback;

    if-eqz v1, :cond_1

    iget-object v1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->fullCb:Landroid/webkit/WebChromeClient$CustomViewCallback;

    invoke-interface {v1}, Landroid/webkit/WebChromeClient$CustomViewCallback;->onCustomViewHidden()V

    iput-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->fullCb:Landroid/webkit/WebChromeClient$CustomViewCallback;

    :cond_1
    return-void
.end method

.method inject()V
    .locals 3

    .line 248
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->web:Landroid/webkit/WebView;

    invoke-virtual {v0}, Landroid/webkit/WebView;->getUrl()Ljava/lang/String;

    move-result-object v0

    if-eqz v0, :cond_0

    invoke-static {v0}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object v0

    invoke-virtual {v0}, Landroid/net/Uri;->getHost()Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->ours(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_0

    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->web:Landroid/webkit/WebView;

    const-string v1, "(function(){\nif(window.__kjtApp)return;window.__kjtApp=1;var K=window.KJTApp;if(!K)return;var T=\'@TOKEN@\';var A={save:function(b,n,m){K.save(T,b,n,m);},share:function(a,b,c){K.share(T,a,b,c);},copy:function(t){K.copy(T,t);},media:function(s,t){K.media(T,s,t);},vibrate:function(p){K.vibrate(T,String(p));}};\ndocument.documentElement.classList.add(\'kjt-native\');\nfunction save(href,name){\n if(/^data:/.test(href)){var m=/^data:([^;,]*)(;base64)?,(.*)$/.exec(href);if(!m)return;var b=m[2]?m[3]:btoa(unescape(encodeURIComponent(decodeURIComponent(m[3]))));A.save(b,name||\'bible-corner\',m[1]||\'application/octet-stream\');return;}\n fetch(href).then(function(r){return r.blob();}).then(function(bl){var fr=new FileReader();fr.onload=function(){var s=String(fr.result);A.save(s.slice(s.indexOf(\',\')+1),name||\'bible-corner\',bl.type||\'application/octet-stream\');};fr.readAsDataURL(bl);});\n}\nfunction patch(w){\n try{\n  if(!w||w.__kjtPatched)return;w.__kjtPatched=1;\n  var P=w.HTMLAnchorElement.prototype,oc=P.click;\n  P.click=function(){if(this.hasAttribute(\'download\')&&/^(blob|data):/.test(this.href)){save(this.href,this.getAttribute(\'download\'));return;}return oc.apply(this,arguments);};\n  w.document.addEventListener(\'click\',function(e){var a=e.target&&e.target.closest&&e.target.closest(\'a[download]\');if(a&&/^(blob|data):/.test(a.href)){e.preventDefault();e.stopPropagation();save(a.href,a.getAttribute(\'download\'));}},true);\n  w.navigator.share=function(d){d=d||{};A.share(String(d.title||\'\'),String(d.text||\'\'),String(d.url||\'\'));return Promise.resolve();};\n  w.navigator.canShare=function(){return true;};\n  w.navigator.vibrate=function(p){try{A.vibrate(Array.isArray(p)?p.join(\',\'):(p||0));}catch(x){}return true;};\n  try{if(!w.navigator.clipboard)Object.defineProperty(w.navigator,\'clipboard\',{value:{}});w.navigator.clipboard.writeText=function(t){A.copy(String(t));return Promise.resolve();};}catch(x){}\n }catch(e){}\n}\npatch(window);\ndocument.addEventListener(\'load\',function(e){var f=e.target;if(f&&f.tagName===\'IFRAME\'){try{patch(f.contentWindow);}catch(x){}}},true);\n[].forEach.call(document.querySelectorAll(\'iframe\'),function(f){try{patch(f.contentWindow);}catch(x){}});\n/* the page\'s language and Bible (notifications come in the same language) */\nfunction tellLang(){try{K.lang(T,(document.documentElement.lang||\'en\').slice(0,2),(window.KJTB_UI&&KJTB_UI.bible)||\'\');}catch(x){}}\ntellLang();setTimeout(tellLang,3000);\n/* what the app\'s own pages may ask the phone */\n/* 2.0: the phone\'s dark mode */\nwindow.__kjtDark=function(d){document.documentElement.classList.toggle(\'kjt-dark\',!!d);try{window.dispatchEvent(new Event(\'kjt-dark\'));}catch(x){}};\ntry{window.__kjtDark(K.dark());}catch(x){}\n/* 2.0: problems on this page, kept for \"Report a problem\" (only sent if the person sends them) */\nvar ERRS=[];function err(m){try{ERRS.push(String(m).slice(0,300));if(ERRS.length>20)ERRS.shift();sessionStorage.setItem(\'kjt_errs\',JSON.stringify(ERRS));}catch(x){}}\ntry{ERRS=JSON.parse(sessionStorage.getItem(\'kjt_errs\')||\'[]\')||[];}catch(x){}\nwindow.addEventListener(\'error\',function(e){err((e.message||\'error\')+(e.filename?\' @ \'+String(e.filename).replace(/^.*\\/wp-content\\//,\'\')+\':\'+(e.lineno||0):\'\'));});\nwindow.addEventListener(\'unhandledrejection\',function(e){err(\'promise: \'+((e.reason&&(e.reason.message||e.reason))||\'\'));});\nwindow.__kjtUpd=function(p){try{window.dispatchEvent(new CustomEvent(\'kjt-upd\',{detail:p}));}catch(x){}};\nwindow.KJTNative={version:K.version(),dark:function(){try{return K.dark();}catch(x){return false;}},errors:function(){return ERRS.slice();},\nreminder:function(){try{return JSON.parse(K.reminder(T));}catch(x){return {};}},setReminder:function(on,h,m,t,x){K.setReminder(T,!!on,h|0,m|0,String(t||\'\'),String(x||\'\'));},\naddEvent:K.addEvent?function(t,x,y,m,d,n){K.addEvent(T,String(t||\'\'),String(x||\'\'),y|0,m|0,d|0,n|0);}:null,verseTime:K.verseTime?function(){try{return JSON.parse(K.verseTime(T));}catch(x){return {};}}:null,setVerseTime:K.setVerseTime?function(h,m){K.setVerseTime(T,h|0,m|0);}:null,postReminder:K.postReminder?function(){try{return JSON.parse(K.postReminder(T));}catch(x){return {};}}:null,setPostReminder:K.setPostReminder?function(on,h,m,t,x){K.setPostReminder(T,!!on,h|0,m|0,String(t||\'\'),String(x||\'\'));}:null,\nverse:function(r,t,u){try{K.verse(T,String(r||\'\'),String(t||\'\'),String(u||\'\'));}catch(x){}},install:function(u){K.install(T,String(u));},\nshareImage:function(b,n,t){K.shareImage(T,String(b),String(n||\'\'),String(t||\'\'));},notes:function(){try{return JSON.parse(K.notes(T));}catch(x){return {};}},setNotes:function(n,v){K.setNotes(T,!!n,!!v);},askNotes:function(){K.askNotes(T);},testNote:function(t,x){K.testNote(T,String(t),String(x));},games:K.games?function(j){K.games(T,String(j||\'[]\'));}:null,gameNote:K.gameNote?function(t,x,u){K.gameNote(T,String(t||\'\'),String(x||\'\'),String(u||\'\'));}:null,settings:function(){location.href=\'app-settings:\';},\naccounts:K.accounts?function(){try{return JSON.parse(K.accounts(T)||\'[]\')||[];}catch(x){return [];}}:null,setAccounts:K.setAccounts?function(l){K.setAccounts(T,JSON.stringify(l||[]));}:null,\nandbible:K.andbible?function(b,n){K.andbible(T,String(b),String(n||\'\'));}:null,dl:K.dl?function(s,t,p,x){try{K.dl(T,String(s||\'\'),String(t||\'\'),p|0,String(x||\'\'));}catch(e){}}:null,hasAndBible:function(){try{return !!K.hasAndBible();}catch(x){return false;}}};\ntry{window.dispatchEvent(new Event(\'kjt-native\'));}catch(x){}\n/* the recording on the lock screen */\nvar cur=null;\nfunction title(){var t=document.querySelector(\'.kjtb-passbar__t\'),tr=document.querySelector(\'.kjtb-passbar__tr\');var s=t?t.textContent.trim():document.title;if(tr&&tr.textContent.trim())s+=\' \u00b7 \'+tr.textContent.trim();return s;}\ndocument.addEventListener(\'play\',function(e){var m=e.target;if(!m||!/^(AUDIO|VIDEO)$/.test(m.tagName))return;cur=m;A.media(\'play\',title());},true);\ndocument.addEventListener(\'pause\',function(e){if(e.target===cur&&!cur.ended)A.media(\'pause\',title());},true);\ndocument.addEventListener(\'ended\',function(e){if(e.target!==cur)return;setTimeout(function(){if(cur&&cur.paused)A.media(\'stop\',\'\');},4000);},true);\nwindow.__kjtMedia=function(a){\n var m=cur;\n if(a===\'play\'){if(m)m.play();return;}\n if(a===\'pause\'){if(m)m.pause();return;}\n if(a===\'next\'||a===\'prev\'){var s=a===\'next\'?1:-1;var b=document.querySelector(\'.kjtb-audio-nav [data-kjtb-step=\"\'+s+\'\"]\')||document.querySelector(\'.kjtb-mini [data-kjtb-step=\"\'+s+\'\"]\')||document.querySelector(\'.kjtb-verse-nav [data-kjtb-step=\"\'+s+\'\"]\');if(b)b.click();}\n};\n})();\n"

    const-string v2, "@TOKEN@"

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->key:Ljava/lang/String;

    invoke-virtual {v1, v2, p0}, Ljava/lang/String;->replace(Ljava/lang/CharSequence;Ljava/lang/CharSequence;)Ljava/lang/String;

    move-result-object p0

    const/4 v1, 0x0

    invoke-virtual {v0, p0, v1}, Landroid/webkit/WebView;->evaluateJavascript(Ljava/lang/String;Landroid/webkit/ValueCallback;)V

    :cond_0
    return-void
.end method

.method protected onActivityResult(IILandroid/content/Intent;)V
    .locals 1

    .line 314
    invoke-super {p0, p1, p2, p3}, Landroid/app/Activity;->onActivityResult(IILandroid/content/Intent;)V

    const/16 v0, 0xb

    if-ne p1, v0, :cond_0

    .line 315
    iget-object p1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->fileCb:Landroid/webkit/ValueCallback;

    if-eqz p1, :cond_0

    iget-object p1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->fileCb:Landroid/webkit/ValueCallback;

    invoke-static {p2, p3}, Landroid/webkit/WebChromeClient$FileChooserParams;->parseResult(ILandroid/content/Intent;)[Landroid/net/Uri;

    move-result-object p2

    invoke-interface {p1, p2}, Landroid/webkit/ValueCallback;->onReceiveValue(Ljava/lang/Object;)V

    const/4 p1, 0x0

    iput-object p1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->fileCb:Landroid/webkit/ValueCallback;

    :cond_0
    return-void
.end method

.method public onBackPressed()V
    .locals 2

    .line 184
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->fullView:Landroid/view/View;

    if-eqz v0, :cond_0

    invoke-virtual {p0}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->hideFull()V

    return-void

    .line 185
    :cond_0
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->web:Landroid/webkit/WebView;

    invoke-virtual {v0}, Landroid/webkit/WebView;->canGoBack()Z

    move-result v0

    if-eqz v0, :cond_1

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->web:Landroid/webkit/WebView;

    invoke-virtual {p0}, Landroid/webkit/WebView;->goBack()V

    return-void

    :cond_1
    new-instance v0, Landroid/content/Intent;

    const-class v1, Ltoday/knowingjesus/biblecorner/Main;

    invoke-direct {v0, p0, v1}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V

    const/high16 v1, 0x20000

    invoke-virtual {v0, v1}, Landroid/content/Intent;->addFlags(I)Landroid/content/Intent;

    invoke-virtual {p0, v0}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->startActivity(Landroid/content/Intent;)V

    return-void
.end method

.method public onConfigurationChanged(Landroid/content/res/Configuration;)V
    .locals 2

    .line 145
    invoke-super {p0, p1}, Landroid/app/Activity;->onConfigurationChanged(Landroid/content/res/Configuration;)V

    .line 146
    invoke-virtual {p0}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->getWindow()Landroid/view/Window;

    move-result-object p1

    invoke-virtual {p0, p1}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->bars(Landroid/view/Window;)V

    .line 147
    :try_start_0
    iget-object p1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->web:Landroid/webkit/WebView;

    invoke-virtual {p1}, Landroid/webkit/WebView;->getSettings()Landroid/webkit/WebSettings;

    move-result-object p1

    invoke-virtual {p0}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->zoom()I

    move-result v0

    invoke-virtual {p1, v0}, Landroid/webkit/WebSettings;->setTextZoom(I)V
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    .line 148
    :catch_0
    iget-object p1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->web:Landroid/webkit/WebView;

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "window.__kjtDark&&window.__kjtDark("

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p0}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->dark()Z

    move-result p0

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    const-string p0, ")"

    invoke-virtual {v0, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    const/4 v0, 0x0

    invoke-virtual {p1, p0, v0}, Landroid/webkit/WebView;->evaluateJavascript(Ljava/lang/String;Landroid/webkit/ValueCallback;)V

    return-void
.end method

.method protected onCreate(Landroid/os/Bundle;)V
    .locals 11

    .line 71
    invoke-super {p0, p1}, Landroid/app/Activity;->onCreate(Landroid/os/Bundle;)V

    const/4 v0, 0x0

    const/4 v1, 0x1

    .line 74
    :try_start_0
    invoke-virtual {p0}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->getPackageManager()Landroid/content/pm/PackageManager;

    move-result-object v2

    const-string v3, "Golden,RoyalBlue,RoyalPurple,BlueCross,Teal,Violet"

    const-string v4, ","

    .line 75
    invoke-virtual {v3, v4}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v3

    array-length v4, v3

    move v5, v0

    move v6, v5

    :goto_0
    if-ge v5, v4, :cond_1

    aget-object v7, v3, v5

    .line 76
    new-instance v8, Landroid/content/ComponentName;

    new-instance v9, Ljava/lang/StringBuilder;

    invoke-direct {v9}, Ljava/lang/StringBuilder;-><init>()V

    const-string v10, "today.knowingjesus.biblecorner.Icon"

    invoke-virtual {v9, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v9, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v9}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v7

    invoke-direct {v8, p0, v7}, Landroid/content/ComponentName;-><init>(Landroid/content/Context;Ljava/lang/String;)V

    .line 77
    invoke-virtual {v2, v8}, Landroid/content/pm/PackageManager;->getComponentEnabledSetting(Landroid/content/ComponentName;)I

    move-result v7

    if-ne v7, v1, :cond_0

    move v6, v1

    :cond_0
    add-int/lit8 v5, v5, 0x1

    goto :goto_0

    :cond_1
    if-eqz v6, :cond_2

    .line 80
    new-instance v3, Landroid/content/ComponentName;

    const-string v4, "today.knowingjesus.biblecorner.IconPurple"

    invoke-direct {v3, p0, v4}, Landroid/content/ComponentName;-><init>(Landroid/content/Context;Ljava/lang/String;)V

    invoke-virtual {v2, v3, v1, v1}, Landroid/content/pm/PackageManager;->setComponentEnabledSetting(Landroid/content/ComponentName;II)V

    const-string v3, "Golden,RoyalBlue,RoyalPurple,BlueCross,Teal,Violet"

    const-string v4, ","

    .line 81
    invoke-virtual {v3, v4}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v3

    array-length v4, v3

    move v5, v0

    :goto_1
    if-ge v5, v4, :cond_2

    aget-object v6, v3, v5

    new-instance v7, Landroid/content/ComponentName;

    new-instance v8, Ljava/lang/StringBuilder;

    invoke-direct {v8}, Ljava/lang/StringBuilder;-><init>()V

    const-string v9, "today.knowingjesus.biblecorner.Icon"

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v8, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v8}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    invoke-direct {v7, p0, v6}, Landroid/content/ComponentName;-><init>(Landroid/content/Context;Ljava/lang/String;)V

    const/4 v6, 0x2

    invoke-virtual {v2, v7, v6, v1}, Landroid/content/pm/PackageManager;->setComponentEnabledSetting(Landroid/content/ComponentName;II)V
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    add-int/lit8 v5, v5, 0x1

    goto :goto_1

    .line 84
    :catch_0
    :cond_2
    sput-object p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->live:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    .line 85
    invoke-virtual {p0}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->getWindow()Landroid/view/Window;

    move-result-object v2

    .line 86
    invoke-virtual {p0, v2}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->bars(Landroid/view/Window;)V

    .line 87
    new-instance v2, Ltoday/knowingjesus/biblecorner/Packed;

    invoke-direct {v2, p0}, Ltoday/knowingjesus/biblecorner/Packed;-><init>(Landroid/content/Context;)V

    iput-object v2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->packed:Ltoday/knowingjesus/biblecorner/Packed;

    .line 88
    new-instance v2, Landroid/widget/FrameLayout;

    invoke-direct {v2, p0}, Landroid/widget/FrameLayout;-><init>(Landroid/content/Context;)V

    iput-object v2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->root:Landroid/widget/FrameLayout;

    .line 89
    new-instance v2, Landroid/webkit/WebView;

    invoke-direct {v2, p0}, Landroid/webkit/WebView;-><init>(Landroid/content/Context;)V

    iput-object v2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->web:Landroid/webkit/WebView;

    .line 90
    iget-object v2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->web:Landroid/webkit/WebView;

    sget v3, Landroid/view/View;->INVISIBLE:I

    invoke-virtual {v2, v3}, Landroid/webkit/WebView;->setVisibility(I)V

    .line 91
    iget-object v2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->web:Landroid/webkit/WebView;

    sget v3, Landroid/view/View;->OVER_SCROLL_NEVER:I

    invoke-virtual {v2, v3}, Landroid/webkit/WebView;->setOverScrollMode(I)V

    .line 92
    iget-object v2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->web:Landroid/webkit/WebView;

    const/16 v3, -0x20a

    invoke-virtual {v2, v3}, Landroid/webkit/WebView;->setBackgroundColor(I)V

    .line 93
    iget-object v2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->root:Landroid/widget/FrameLayout;

    iget-object v3, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->web:Landroid/webkit/WebView;

    new-instance v4, Landroid/widget/FrameLayout$LayoutParams;

    sget v5, Landroid/view/ViewGroup$LayoutParams;->MATCH_PARENT:I

    sget v6, Landroid/view/ViewGroup$LayoutParams;->MATCH_PARENT:I

    invoke-direct {v4, v5, v6}, Landroid/widget/FrameLayout$LayoutParams;-><init>(II)V

    invoke-virtual {v2, v3, v4}, Landroid/widget/FrameLayout;->addView(Landroid/view/View;Landroid/view/ViewGroup$LayoutParams;)V

    .line 94
    iget-object v2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->root:Landroid/widget/FrameLayout;

    invoke-virtual {p0, v2}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->setContentView(Landroid/view/View;)V

    .line 96
    iget-object v2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->web:Landroid/webkit/WebView;

    invoke-virtual {v2}, Landroid/webkit/WebView;->getSettings()Landroid/webkit/WebSettings;

    move-result-object v2

    .line 97
    invoke-virtual {v2, v1}, Landroid/webkit/WebSettings;->setJavaScriptEnabled(Z)V

    .line 98
    invoke-virtual {v2, v1}, Landroid/webkit/WebSettings;->setDomStorageEnabled(Z)V

    .line 99
    invoke-virtual {v2, v1}, Landroid/webkit/WebSettings;->setDatabaseEnabled(Z)V

    .line 100
    invoke-virtual {v2, v0}, Landroid/webkit/WebSettings;->setMediaPlaybackRequiresUserGesture(Z)V

    .line 101
    invoke-virtual {v2, v0}, Landroid/webkit/WebSettings;->setAllowFileAccess(Z)V

    .line 102
    invoke-virtual {v2, v0}, Landroid/webkit/WebSettings;->setAllowContentAccess(Z)V

    .line 104
    invoke-virtual {p0}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->zoom()I

    move-result v3

    invoke-virtual {v2, v3}, Landroid/webkit/WebSettings;->setTextZoom(I)V

    .line 105
    invoke-virtual {v2, v1}, Landroid/webkit/WebSettings;->setGeolocationEnabled(Z)V

    .line 106
    sget v3, Landroid/webkit/WebSettings;->MIXED_CONTENT_NEVER_ALLOW:I

    invoke-virtual {v2, v3}, Landroid/webkit/WebSettings;->setMixedContentMode(I)V

    .line 107
    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v2}, Landroid/webkit/WebSettings;->getUserAgentString()Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v4, " BibleCornerApp/"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string v4, "4.23"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-virtual {v2, v3}, Landroid/webkit/WebSettings;->setUserAgentString(Ljava/lang/String;)V

    .line 108
    invoke-static {}, Landroid/webkit/CookieManager;->getInstance()Landroid/webkit/CookieManager;

    move-result-object v3

    invoke-virtual {v3, v1}, Landroid/webkit/CookieManager;->setAcceptCookie(Z)V

    const/16 v3, 0x1d

    .line 111
    :try_start_1
    sget v4, Landroid/os/Build$VERSION;->SDK_INT:I

    if-lt v4, v3, :cond_3

    iget-object v4, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->web:Landroid/webkit/WebView;

    invoke-virtual {v4}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v4

    const-string v5, "setForceDarkAllowed"

    new-array v6, v1, [Ljava/lang/Class;

    sget-object v7, Ljava/lang/Boolean;->TYPE:Ljava/lang/Class;

    aput-object v7, v6, v0

    invoke-virtual {v4, v5, v6}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v4

    iget-object v5, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->web:Landroid/webkit/WebView;

    new-array v6, v1, [Ljava/lang/Object;

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v7

    aput-object v7, v6, v0

    invoke-virtual {v4, v5, v6}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;
    :try_end_1
    .catch Ljava/lang/Throwable; {:try_start_1 .. :try_end_1} :catch_1

    .line 112
    :catch_1
    :cond_3
    :try_start_2
    sget v4, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v5, 0x21

    if-lt v4, v5, :cond_4

    invoke-virtual {v2}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v3

    const-string v4, "setAlgorithmicDarkeningAllowed"

    new-array v5, v1, [Ljava/lang/Class;

    sget-object v6, Ljava/lang/Boolean;->TYPE:Ljava/lang/Class;

    aput-object v6, v5, v0

    invoke-virtual {v3, v4, v5}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v3

    new-array v1, v1, [Ljava/lang/Object;

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v4

    aput-object v4, v1, v0

    invoke-virtual {v3, v2, v1}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;

    goto :goto_2

    .line 113
    :cond_4
    sget v4, Landroid/os/Build$VERSION;->SDK_INT:I

    if-lt v4, v3, :cond_5

    invoke-virtual {v2}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v3

    const-string v4, "setForceDark"

    new-array v5, v1, [Ljava/lang/Class;

    sget-object v6, Ljava/lang/Integer;->TYPE:Ljava/lang/Class;

    aput-object v6, v5, v0

    invoke-virtual {v3, v4, v5}, Ljava/lang/Class;->getMethod(Ljava/lang/String;[Ljava/lang/Class;)Ljava/lang/reflect/Method;

    move-result-object v3

    new-array v1, v1, [Ljava/lang/Object;

    invoke-static {v0}, Ljava/lang/Integer;->valueOf(I)Ljava/lang/Integer;

    move-result-object v4

    aput-object v4, v1, v0

    invoke-virtual {v3, v2, v1}, Ljava/lang/reflect/Method;->invoke(Ljava/lang/Object;[Ljava/lang/Object;)Ljava/lang/Object;
    :try_end_2
    .catch Ljava/lang/Throwable; {:try_start_2 .. :try_end_2} :catch_2

    .line 114
    :catch_2
    :cond_5
    :goto_2
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->web:Landroid/webkit/WebView;

    new-instance v1, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;

    invoke-direct {v1, p0}, Ltoday/knowingjesus/biblecorner/LauncherActivity$Bridge;-><init>(Ltoday/knowingjesus/biblecorner/LauncherActivity;)V

    const-string v2, "KJTApp"

    invoke-virtual {v0, v1, v2}, Landroid/webkit/WebView;->addJavascriptInterface(Ljava/lang/Object;Ljava/lang/String;)V

    .line 115
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->web:Landroid/webkit/WebView;

    new-instance v1, Ltoday/knowingjesus/biblecorner/LauncherActivity$Client;

    invoke-direct {v1, p0}, Ltoday/knowingjesus/biblecorner/LauncherActivity$Client;-><init>(Ltoday/knowingjesus/biblecorner/LauncherActivity;)V

    invoke-virtual {v0, v1}, Landroid/webkit/WebView;->setWebViewClient(Landroid/webkit/WebViewClient;)V

    .line 116
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->web:Landroid/webkit/WebView;

    new-instance v1, Ltoday/knowingjesus/biblecorner/LauncherActivity$Chrome;

    invoke-direct {v1, p0}, Ltoday/knowingjesus/biblecorner/LauncherActivity$Chrome;-><init>(Ltoday/knowingjesus/biblecorner/LauncherActivity;)V

    invoke-virtual {v0, v1}, Landroid/webkit/WebView;->setWebChromeClient(Landroid/webkit/WebChromeClient;)V

    .line 117
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->web:Landroid/webkit/WebView;

    new-instance v1, Ltoday/knowingjesus/biblecorner/LauncherActivity$Downloads;

    invoke-direct {v1, p0}, Ltoday/knowingjesus/biblecorner/LauncherActivity$Downloads;-><init>(Ltoday/knowingjesus/biblecorner/LauncherActivity;)V

    invoke-virtual {v0, v1}, Landroid/webkit/WebView;->setDownloadListener(Landroid/webkit/DownloadListener;)V

    .line 119
    :try_start_3
    invoke-static {}, Landroid/webkit/ServiceWorkerController;->getInstance()Landroid/webkit/ServiceWorkerController;

    move-result-object v0

    new-instance v1, Ltoday/knowingjesus/biblecorner/LauncherActivity$1;

    invoke-direct {v1, p0}, Ltoday/knowingjesus/biblecorner/LauncherActivity$1;-><init>(Ltoday/knowingjesus/biblecorner/LauncherActivity;)V

    invoke-virtual {v0, v1}, Landroid/webkit/ServiceWorkerController;->setServiceWorkerClient(Landroid/webkit/ServiceWorkerClient;)V
    :try_end_3
    .catch Ljava/lang/Throwable; {:try_start_3 .. :try_end_3} :catch_3

    :catch_3
    if-eqz p1, :cond_6

    .line 125
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->web:Landroid/webkit/WebView;

    invoke-virtual {v0, p1}, Landroid/webkit/WebView;->restoreState(Landroid/os/Bundle;)Landroid/webkit/WebBackForwardList;

    move-result-object p1

    if-eqz p1, :cond_6

    goto :goto_3

    .line 126
    :cond_6
    iget-object p1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->web:Landroid/webkit/WebView;

    invoke-virtual {p0}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->getIntent()Landroid/content/Intent;

    move-result-object v0

    invoke-virtual {p0, v0}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->startUrl(Landroid/content/Intent;)Ljava/lang/String;

    move-result-object v0

    invoke-virtual {p1, v0}, Landroid/webkit/WebView;->loadUrl(Ljava/lang/String;)V

    .line 127
    :goto_3
    invoke-static {p0}, Ltoday/knowingjesus/biblecorner/NoticeJob;->schedule(Landroid/content/Context;)V

    .line 128
    invoke-static {p0}, Ltoday/knowingjesus/biblecorner/Remind;->schedule(Landroid/content/Context;)V

    .line 130
    iget-object p1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->ui:Landroid/os/Handler;

    new-instance v0, Ltoday/knowingjesus/biblecorner/LauncherActivity$2;

    invoke-direct {v0, p0}, Ltoday/knowingjesus/biblecorner/LauncherActivity$2;-><init>(Ltoday/knowingjesus/biblecorner/LauncherActivity;)V

    const-wide/16 v1, 0x1770

    invoke-virtual {p1, v0, v1, v2}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    return-void
.end method

.method protected onDestroy()V
    .locals 2

    .line 200
    sget-object v0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->live:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    if-ne v0, p0, :cond_0

    const/4 v0, 0x0

    sput-object v0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->live:Ltoday/knowingjesus/biblecorner/LauncherActivity;

    .line 201
    :cond_0
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->speech:Ltoday/knowingjesus/biblecorner/Speech;

    invoke-virtual {v0}, Ltoday/knowingjesus/biblecorner/Speech;->shutdown()V

    .line 202
    :try_start_0
    new-instance v0, Landroid/content/Intent;

    const-class v1, Ltoday/knowingjesus/biblecorner/MediaService;

    invoke-direct {v0, p0, v1}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V

    invoke-virtual {p0, v0}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->stopService(Landroid/content/Intent;)Z
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    .line 203
    :catch_0
    :try_start_1
    sget-boolean v0, Ltoday/knowingjesus/biblecorner/DownloadService;->running:Z

    if-eqz v0, :cond_1

    new-instance v0, Landroid/content/Intent;

    const-class v1, Ltoday/knowingjesus/biblecorner/DownloadService;

    invoke-direct {v0, p0, v1}, Landroid/content/Intent;-><init>(Landroid/content/Context;Ljava/lang/Class;)V

    const-string v1, "today.knowingjesus.biblecorner.DL_END"

    invoke-virtual {v0, v1}, Landroid/content/Intent;->setAction(Ljava/lang/String;)Landroid/content/Intent;

    move-result-object v0

    invoke-virtual {p0, v0}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->startService(Landroid/content/Intent;)Landroid/content/ComponentName;
    :try_end_1
    .catch Ljava/lang/Throwable; {:try_start_1 .. :try_end_1} :catch_1

    .line 204
    :catch_1
    :cond_1
    :try_start_2
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->web:Landroid/webkit/WebView;

    invoke-virtual {v0}, Landroid/webkit/WebView;->destroy()V
    :try_end_2
    .catch Ljava/lang/Throwable; {:try_start_2 .. :try_end_2} :catch_2

    .line 205
    :catch_2
    invoke-super {p0}, Landroid/app/Activity;->onDestroy()V

    return-void
.end method

.method protected onNewIntent(Landroid/content/Intent;)V
    .locals 1

    .line 177
    invoke-super {p0, p1}, Landroid/app/Activity;->onNewIntent(Landroid/content/Intent;)V

    .line 178
    invoke-virtual {p0, p1}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->setIntent(Landroid/content/Intent;)V

    if-eqz p1, :cond_0

    .line 179
    invoke-virtual {p1}, Landroid/content/Intent;->getData()Landroid/net/Uri;

    move-result-object v0

    if-eqz v0, :cond_0

    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->web:Landroid/webkit/WebView;

    invoke-virtual {p0, p1}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->startUrl(Landroid/content/Intent;)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {v0, p0}, Landroid/webkit/WebView;->loadUrl(Ljava/lang/String;)V

    :cond_0
    return-void
.end method

.method protected onPause()V
    .locals 0

    .line 193
    invoke-super {p0}, Landroid/app/Activity;->onPause()V

    const/4 p0, 0x0

    sput-boolean p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->visible:Z

    invoke-static {}, Landroid/webkit/CookieManager;->getInstance()Landroid/webkit/CookieManager;

    move-result-object p0

    invoke-virtual {p0}, Landroid/webkit/CookieManager;->flush()V

    return-void
.end method

.method public onRequestPermissionsResult(I[Ljava/lang/String;[I)V
    .locals 5

    const/4 p2, 0x0

    const/16 v0, 0xd

    if-ne p1, v0, :cond_0

    .line 320
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->web:Landroid/webkit/WebView;

    const-string v1, "window.dispatchEvent(new Event(\'kjt-native-notes\'))"

    invoke-virtual {v0, v1, p2}, Landroid/webkit/WebView;->evaluateJavascript(Ljava/lang/String;Landroid/webkit/ValueCallback;)V

    :cond_0
    const/16 v0, 0xc

    if-ne p1, v0, :cond_3

    .line 321
    iget-object p1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->geoCb:Landroid/webkit/GeolocationPermissions$Callback;

    if-eqz p1, :cond_3

    .line 322
    array-length p1, p3

    const/4 v0, 0x0

    move v1, v0

    move v2, v1

    :goto_0
    if-ge v1, p1, :cond_2

    aget v3, p3, v1

    sget v4, Landroid/content/pm/PackageManager;->PERMISSION_GRANTED:I

    if-ne v3, v4, :cond_1

    const/4 v2, 0x1

    :cond_1
    add-int/lit8 v1, v1, 0x1

    goto :goto_0

    .line 323
    :cond_2
    iget-object p1, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->geoCb:Landroid/webkit/GeolocationPermissions$Callback;

    iget-object p3, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->geoOrigin:Ljava/lang/String;

    invoke-interface {p1, p3, v2, v0}, Landroid/webkit/GeolocationPermissions$Callback;->invoke(Ljava/lang/String;ZZ)V

    iput-object p2, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->geoCb:Landroid/webkit/GeolocationPermissions$Callback;

    :cond_3
    return-void
.end method

.method protected onResume()V
    .locals 0

    .line 196
    invoke-super {p0}, Landroid/app/Activity;->onResume()V

    const/4 p0, 0x1

    sput-boolean p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->visible:Z

    return-void
.end method

.method protected onSaveInstanceState(Landroid/os/Bundle;)V
    .locals 0

    .line 190
    invoke-super {p0, p1}, Landroid/app/Activity;->onSaveInstanceState(Landroid/os/Bundle;)V

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->web:Landroid/webkit/WebView;

    invoke-virtual {p0, p1}, Landroid/webkit/WebView;->saveState(Landroid/os/Bundle;)Landroid/webkit/WebBackForwardList;

    return-void
.end method

.method openSettings(Z)V
    .locals 3

    if-eqz p1, :cond_0

    .line 230
    :try_start_0
    sget p1, Landroid/os/Build$VERSION;->SDK_INT:I

    const/16 v0, 0x1a

    if-lt p1, v0, :cond_0

    new-instance p1, Landroid/content/Intent;

    const-string v0, "android.settings.APP_NOTIFICATION_SETTINGS"

    invoke-direct {p1, v0}, Landroid/content/Intent;-><init>(Ljava/lang/String;)V

    const-string v0, "android.provider.extra.APP_PACKAGE"

    invoke-virtual {p0}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->getPackageName()Ljava/lang/String;

    move-result-object v1

    invoke-virtual {p1, v0, v1}, Landroid/content/Intent;->putExtra(Ljava/lang/String;Ljava/lang/String;)Landroid/content/Intent;

    goto :goto_0

    .line 231
    :cond_0
    new-instance p1, Landroid/content/Intent;

    const-string v0, "android.settings.APPLICATION_DETAILS_SETTINGS"

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "package:"

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p0}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->getPackageName()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-static {v1}, Landroid/net/Uri;->parse(Ljava/lang/String;)Landroid/net/Uri;

    move-result-object v1

    invoke-direct {p1, v0, v1}, Landroid/content/Intent;-><init>(Ljava/lang/String;Landroid/net/Uri;)V

    .line 232
    :goto_0
    invoke-virtual {p0, p1}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->startActivity(Landroid/content/Intent;)V
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    :catch_0
    return-void
.end method

.method outside(Landroid/net/Uri;)Z
    .locals 4

    .line 210
    invoke-virtual {p1}, Landroid/net/Uri;->getScheme()Ljava/lang/String;

    move-result-object v0

    if-nez v0, :cond_0

    const-string v0, ""

    goto :goto_0

    :cond_0
    invoke-virtual {p1}, Landroid/net/Uri;->getScheme()Ljava/lang/String;

    move-result-object v0

    :goto_0
    const-string v1, "app-settings"

    .line 211
    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    const/4 v2, 0x1

    const/4 v3, 0x0

    if-eqz v1, :cond_1

    invoke-virtual {p0, v3}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->openSettings(Z)V

    return v2

    :cond_1
    const-string v1, "https"

    .line 212
    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_2

    const-string v1, "http"

    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-eqz v1, :cond_3

    :cond_2
    invoke-virtual {p1}, Landroid/net/Uri;->getHost()Ljava/lang/String;

    move-result-object v1

    invoke-static {v1}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->ours(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_3

    return v3

    :cond_3
    :try_start_0
    const-string v1, "intent"

    .line 215
    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_4

    invoke-virtual {p1}, Ljava/lang/Object;->toString()Ljava/lang/String;

    move-result-object p1

    sget v0, Landroid/content/Intent;->URI_INTENT_SCHEME:I

    invoke-static {p1, v0}, Landroid/content/Intent;->parseUri(Ljava/lang/String;I)Landroid/content/Intent;

    move-result-object p1

    goto :goto_1

    .line 216
    :cond_4
    new-instance v0, Landroid/content/Intent;

    sget-object v1, Landroid/content/Intent;->ACTION_VIEW:Ljava/lang/String;

    invoke-direct {v0, v1, p1}, Landroid/content/Intent;-><init>(Ljava/lang/String;Landroid/net/Uri;)V

    move-object p1, v0

    .line 217
    :goto_1
    sget-object v0, Landroid/content/Intent;->CATEGORY_BROWSABLE:Ljava/lang/String;

    invoke-virtual {p1, v0}, Landroid/content/Intent;->addCategory(Ljava/lang/String;)Landroid/content/Intent;

    const/4 v0, 0x0

    .line 218
    invoke-virtual {p1, v0}, Landroid/content/Intent;->setComponent(Landroid/content/ComponentName;)Landroid/content/Intent;

    .line 219
    invoke-virtual {p0, p1}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->startActivity(Landroid/content/Intent;)V
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    goto :goto_2

    :catch_0
    const p1, 0x7f06000d

    .line 221
    invoke-virtual {p0, p1}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->getString(I)Ljava/lang/String;

    move-result-object p1

    invoke-virtual {p0, p1}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->toast(Ljava/lang/String;)V

    :goto_2
    return v2
.end method

.method show()V
    .locals 1

    .line 133
    iget-boolean v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->shown:Z

    if-nez v0, :cond_0

    const/4 v0, 0x1

    iput-boolean v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->shown:Z

    iget-object p0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->web:Landroid/webkit/WebView;

    sget v0, Landroid/view/View;->VISIBLE:I

    invoke-virtual {p0, v0}, Landroid/webkit/WebView;->setVisibility(I)V

    :cond_0
    return-void
.end method

.method startUrl(Landroid/content/Intent;)Ljava/lang/String;
    .locals 3

    const/4 v0, 0x0

    if-nez p1, :cond_0

    move-object p1, v0

    goto :goto_0

    .line 159
    :cond_0
    invoke-virtual {p1}, Landroid/content/Intent;->getData()Landroid/net/Uri;

    move-result-object p1

    :goto_0
    if-eqz p1, :cond_4

    .line 160
    invoke-virtual {p1}, Landroid/net/Uri;->getHost()Ljava/lang/String;

    move-result-object v1

    invoke-static {v1}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->ours(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_4

    const-string v1, "https"

    invoke-virtual {p1}, Landroid/net/Uri;->getScheme()Ljava/lang/String;

    move-result-object v2

    invoke-virtual {v1, v2}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v1

    if-nez v1, :cond_1

    goto :goto_1

    :cond_1
    const-string p0, "kg_join"

    .line 167
    invoke-virtual {p1, p0}, Landroid/net/Uri;->getQueryParameter(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p1}, Landroid/net/Uri;->getFragment()Ljava/lang/String;

    move-result-object v0

    if-eqz p0, :cond_2

    if-eqz v0, :cond_2

    const-string v1, "play-"

    .line 168
    invoke-virtual {v0, v1}, Ljava/lang/String;->startsWith(Ljava/lang/String;)Z

    move-result v1

    if-eqz v1, :cond_2

    .line 169
    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "https://biblecorner.com/read/?kjt_app=1&kjt_appv=4.23&kg_join="

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-static {p0}, Landroid/net/Uri;->encode(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const-string p0, "&kg_game="

    invoke-virtual {p1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    const/4 p0, 0x5

    invoke-virtual {v0, p0}, Ljava/lang/String;->substring(I)Ljava/lang/String;

    move-result-object p0

    invoke-static {p0}, Landroid/net/Uri;->encode(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0

    :cond_2
    const-string p0, "kjt_app"

    .line 170
    invoke-virtual {p1, p0}, Landroid/net/Uri;->getQueryParameter(Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    if-nez p0, :cond_3

    .line 171
    invoke-virtual {p1}, Landroid/net/Uri;->buildUpon()Landroid/net/Uri$Builder;

    move-result-object p0

    const-string p1, "kjt_app"

    const-string v0, "1"

    invoke-virtual {p0, p1, v0}, Landroid/net/Uri$Builder;->appendQueryParameter(Ljava/lang/String;Ljava/lang/String;)Landroid/net/Uri$Builder;

    move-result-object p0

    const-string p1, "kjt_appv"

    const-string v0, "4.23"

    invoke-virtual {p0, p1, v0}, Landroid/net/Uri$Builder;->appendQueryParameter(Ljava/lang/String;Ljava/lang/String;)Landroid/net/Uri$Builder;

    move-result-object p0

    invoke-virtual {p0}, Landroid/net/Uri$Builder;->build()Landroid/net/Uri;

    move-result-object p1

    .line 172
    :cond_3
    invoke-virtual {p1}, Ljava/lang/Object;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0

    :cond_4
    :goto_1
    const-string p1, "app"

    .line 163
    sget v1, Ltoday/knowingjesus/biblecorner/LauncherActivity;->MODE_PRIVATE:I

    invoke-virtual {p0, p1, v1}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->getSharedPreferences(Ljava/lang/String;I)Landroid/content/SharedPreferences;

    move-result-object p0

    const-string p1, "lang"

    invoke-interface {p0, p1, v0}, Landroid/content/SharedPreferences;->getString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object p0

    if-nez p0, :cond_7

    .line 164
    invoke-static {}, Ljava/util/Locale;->getDefault()Ljava/util/Locale;

    move-result-object p0

    invoke-virtual {p0}, Ljava/util/Locale;->getLanguage()Ljava/lang/String;

    move-result-object p0

    if-eqz p0, :cond_5

    const-string p1, "ar|el|es|fr|hi|ru|tl|zh|fil"

    invoke-virtual {p0, p1}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result p1

    if-nez p1, :cond_6

    :cond_5
    const-string p0, "en"

    :cond_6
    const-string p1, "fil"

    invoke-virtual {p1, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-eqz p1, :cond_7

    const-string p0, "tl"

    :cond_7
    if-eqz p0, :cond_8

    const-string p1, "[a-z]{2}"

    .line 165
    invoke-virtual {p0, p1}, Ljava/lang/String;->matches(Ljava/lang/String;)Z

    move-result p1

    if-eqz p1, :cond_8

    const-string p1, "en"

    invoke-virtual {p1, p0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result p1

    if-nez p1, :cond_8

    new-instance p1, Ljava/lang/StringBuilder;

    invoke-direct {p1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v0, "https://biblecorner.com/read/?kjt_app=1&kjt_appv=4.23&lang="

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1, p0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    goto :goto_2

    :cond_8
    const-string p0, "https://biblecorner.com/read/?kjt_app=1&kjt_appv=4.23"

    :goto_2
    return-object p0
.end method

.method toast(Ljava/lang/String;)V
    .locals 2

    .line 246
    iget-object v0, p0, Ltoday/knowingjesus/biblecorner/LauncherActivity;->ui:Landroid/os/Handler;

    new-instance v1, Ltoday/knowingjesus/biblecorner/LauncherActivity$3;

    invoke-direct {v1, p0, p1}, Ltoday/knowingjesus/biblecorner/LauncherActivity$3;-><init>(Ltoday/knowingjesus/biblecorner/LauncherActivity;Ljava/lang/String;)V

    invoke-virtual {v0, v1}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    return-void
.end method

.method zoom()I
    .locals 3

    .line 137
    :try_start_0
    invoke-virtual {p0}, Ltoday/knowingjesus/biblecorner/LauncherActivity;->getResources()Landroid/content/res/Resources;

    move-result-object p0

    invoke-virtual {p0}, Landroid/content/res/Resources;->getConfiguration()Landroid/content/res/Configuration;

    move-result-object p0

    iget p0, p0, Landroid/content/res/Configuration;->fontScale:F

    const/16 v0, 0x55

    const/16 v1, 0xc8

    const/high16 v2, 0x42c80000    # 100.0f

    mul-float/2addr p0, v2

    invoke-static {p0}, Ljava/lang/Math;->round(F)I

    move-result p0

    invoke-static {v1, p0}, Ljava/lang/Math;->min(II)I

    move-result p0

    invoke-static {v0, p0}, Ljava/lang/Math;->max(II)I

    move-result p0
    :try_end_0
    .catch Ljava/lang/Throwable; {:try_start_0 .. :try_end_0} :catch_0

    return p0

    :catch_0
    const/16 p0, 0x64

    return p0
.end method
