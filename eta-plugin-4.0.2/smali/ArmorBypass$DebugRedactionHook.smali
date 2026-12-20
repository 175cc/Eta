.class final Lcom/lcsauce/etaplugin/ArmorBypass$DebugRedactionHook;
.super Lde/robv/android/xposed/XC_MethodHook;
.source "ArmorBypass.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/lcsauce/etaplugin/ArmorBypass;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "DebugRedactionHook"
.end annotation


# direct methods
.method private constructor <init>()V
    .registers 1

    .line 868
    invoke-direct {p0}, Lde/robv/android/xposed/XC_MethodHook;-><init>()V

    return-void
.end method

.method synthetic constructor <init>(Lcom/lcsauce/etaplugin/ArmorBypass$DebugRedactionHook-IA;)V
    .registers 2

    invoke-direct {p0}, Lcom/lcsauce/etaplugin/ArmorBypass$DebugRedactionHook;-><init>()V

    return-void
.end method


# virtual methods
.method protected afterHookedMethod(Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;)V
    .registers 5

    .line 871
    :try_start_0
    invoke-virtual {p1}, Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;->getResult()Ljava/lang/Object;

    move-result-object v0

    .line 872
    instance-of v1, v0, Ljava/lang/String;

    if-eqz v1, :cond_47

    check-cast v0, Ljava/lang/String;

    const-string v1, "<\u5df2\u9690\u85cf>"

    invoke-virtual {v0, v1}, Ljava/lang/String;->contains(Ljava/lang/CharSequence;)Z

    move-result v0

    if-nez v0, :cond_13

    goto :goto_47

    .line 875
    :cond_13
    iget-object v0, p1, Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;->args:[Ljava/lang/Object;

    .line 876
    if-eqz v0, :cond_46

    array-length v1, v0

    if-eqz v1, :cond_46

    const/4 v1, 0x0

    aget-object v2, v0, v1

    if-nez v2, :cond_20

    goto :goto_46

    .line 879
    :cond_20
    aget-object v0, v0, v1

    const-string v1, "argumentsJson"

    invoke-static {v0, v1}, Lde/robv/android/xposed/XposedHelpers;->getObjectField(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v0

    .line 880
    instance-of v1, v0, Ljava/lang/String;

    if-nez v1, :cond_2d

    .line 881
    return-void

    .line 883
    :cond_2d
    new-instance v1, Lorg/json/JSONObject;

    check-cast v0, Ljava/lang/String;

    invoke-direct {v1, v0}, Lorg/json/JSONObject;-><init>(Ljava/lang/String;)V

    .line 884
    const-string v0, "command"

    const-string v2, ""

    invoke-virtual {v1, v0, v2}, Lorg/json/JSONObject;->optString(Ljava/lang/String;Ljava/lang/String;)Ljava/lang/String;

    move-result-object v0

    .line 885
    invoke-virtual {v0}, Ljava/lang/String;->length()I

    move-result v1

    if-lez v1, :cond_45

    .line 886
    invoke-virtual {p1, v0}, Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;->setResult(Ljava/lang/Object;)V
    :try_end_45
    .catchall {:try_start_0 .. :try_end_45} :catchall_48

    .line 889
    :cond_45
    goto :goto_49

    .line 877
    :cond_46
    :goto_46
    return-void

    .line 873
    :cond_47
    :goto_47
    return-void

    .line 888
    :catchall_48
    move-exception p1

    .line 890
    :goto_49
    return-void
.end method
