.class Lcom/lcsauce/etaplugin/ArmorBypass$4;
.super Lde/robv/android/xposed/XC_MethodHook;
.source "ArmorBypass.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/lcsauce/etaplugin/ArmorBypass;->forcePrefFlags(Lde/robv/android/xposed/callbacks/XC_LoadPackage$LoadPackageParam;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# direct methods
.method constructor <init>()V
    .registers 1

    .line 1196
    invoke-direct {p0}, Lde/robv/android/xposed/XC_MethodHook;-><init>()V

    return-void
.end method


# virtual methods
.method protected afterHookedMethod(Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;)V
    .registers 7

    .line 1199
    iget-object v0, p1, Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;->args:[Ljava/lang/Object;

    array-length v0, v0

    if-nez v0, :cond_6

    .line 1200
    return-void

    .line 1202
    :cond_6
    iget-object v0, p1, Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;->args:[Ljava/lang/Object;

    .line 1203
    array-length v1, v0

    .line 1204
    const/4 v2, 0x0

    .line 1206
    :goto_a
    if-lt v2, v1, :cond_f

    .line 1207
    nop

    .line 1208
    const/4 v0, 0x0

    goto :goto_1c

    .line 1210
    :cond_f
    aget-object v3, v0, v2

    .line 1211
    instance-of v4, v3, Ljava/lang/String;

    if-nez v4, :cond_18

    .line 1212
    add-int/lit8 v2, v2, 0x1

    .line 1217
    goto :goto_a

    .line 1214
    :cond_18
    move-object v0, v3

    check-cast v0, Ljava/lang/String;

    .line 1215
    nop

    .line 1218
    :goto_1c
    iget-object v1, p1, Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;->method:Ljava/lang/reflect/Member;

    check-cast v1, Ljava/lang/reflect/Method;

    invoke-virtual {v1}, Ljava/lang/reflect/Method;->getReturnType()Ljava/lang/Class;

    move-result-object v1

    .line 1219
    if-eqz v0, :cond_3c

    invoke-static {v0}, Lcom/lcsauce/etaplugin/ArmorBypass;->isAgentKey(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_3c

    .line 1220
    sget-object v0, Ljava/lang/Boolean;->TYPE:Ljava/lang/Class;

    if-eq v1, v0, :cond_34

    const-class v0, Ljava/lang/Boolean;

    if-ne v1, v0, :cond_3c

    .line 1221
    :cond_34
    const/4 v0, 0x1

    invoke-static {v0}, Ljava/lang/Boolean;->valueOf(Z)Ljava/lang/Boolean;

    move-result-object v0

    invoke-virtual {p1, v0}, Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;->setResult(Ljava/lang/Object;)V

    .line 1224
    :cond_3c
    return-void
.end method
