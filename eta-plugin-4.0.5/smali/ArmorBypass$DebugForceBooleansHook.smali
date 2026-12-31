.class final Lcom/lcsauce/etaplugin/ArmorBypass$DebugForceBooleansHook;
.super Lde/robv/android/xposed/XC_MethodHook;
.source "ArmorBypass.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/lcsauce/etaplugin/ArmorBypass;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "DebugForceBooleansHook"
.end annotation


# direct methods
.method private constructor <init>()V
    .registers 1

    .line 816
    invoke-direct {p0}, Lde/robv/android/xposed/XC_MethodHook;-><init>()V

    return-void
.end method

.method synthetic constructor <init>(Lcom/lcsauce/etaplugin/ArmorBypass$DebugForceBooleansHook-IA;)V
    .registers 2

    invoke-direct {p0}, Lcom/lcsauce/etaplugin/ArmorBypass$DebugForceBooleansHook;-><init>()V

    return-void
.end method


# virtual methods
.method protected afterHookedMethod(Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;)V
    .registers 9

    .line 819
    :try_start_0
    invoke-virtual {p1}, Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;->getResult()Ljava/lang/Object;

    move-result-object p1

    .line 820
    if-nez p1, :cond_7

    .line 821
    return-void

    .line 823
    :cond_7
    nop

    .line 824
    invoke-virtual {p1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/Class;->getFields()[Ljava/lang/reflect/Field;

    move-result-object v0

    array-length v1, v0

    const/4 v2, 0x0

    move v3, v2

    move v4, v3

    :goto_14
    if-ge v3, v1, :cond_25

    aget-object v5, v0, v3

    .line 825
    invoke-virtual {v5}, Ljava/lang/reflect/Field;->getType()Ljava/lang/Class;

    move-result-object v5

    sget-object v6, Ljava/lang/Boolean;->TYPE:Ljava/lang/Class;

    if-ne v5, v6, :cond_22

    .line 826
    add-int/lit8 v4, v4, 0x1

    .line 824
    :cond_22
    add-int/lit8 v3, v3, 0x1

    goto :goto_14

    .line 829
    :cond_25
    const/4 v0, 0x5

    if-ge v4, v0, :cond_29

    .line 830
    return-void

    .line 832
    :cond_29
    invoke-virtual {p1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/Class;->getFields()[Ljava/lang/reflect/Field;

    move-result-object v0

    array-length v1, v0

    :goto_32
    if-ge v2, v1, :cond_4b

    aget-object v3, v0, v2

    .line 833
    invoke-virtual {v3}, Ljava/lang/reflect/Field;->getType()Ljava/lang/Class;

    move-result-object v4

    sget-object v5, Ljava/lang/Boolean;->TYPE:Ljava/lang/Class;
    :try_end_3c
    .catchall {:try_start_0 .. :try_end_3c} :catchall_66

    if-ne v4, v5, :cond_48

    .line 835
    :try_start_3e
    invoke-virtual {v3}, Ljava/lang/reflect/Field;->getName()Ljava/lang/String;

    move-result-object v3

    const/4 v4, 0x1

    invoke-static {p1, v3, v4}, Lde/robv/android/xposed/XposedHelpers;->setBooleanField(Ljava/lang/Object;Ljava/lang/String;Z)V
    :try_end_46
    .catchall {:try_start_3e .. :try_end_46} :catchall_47

    .line 837
    goto :goto_48

    .line 836
    :catchall_47
    move-exception v3

    .line 832
    :cond_48
    :goto_48
    add-int/lit8 v2, v2, 0x1

    goto :goto_32

    .line 840
    :cond_4b
    :try_start_4b
    invoke-static {p1}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p1

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    const-string v1, "[EtaArmor]  debug permissions/capabilities forced -> "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {p1}, Lde/robv/android/xposed/XposedBridge;->log(Ljava/lang/String;)V
    :try_end_65
    .catchall {:try_start_4b .. :try_end_65} :catchall_66

    .line 842
    goto :goto_67

    .line 841
    :catchall_66
    move-exception p1

    .line 843
    :goto_67
    return-void
.end method
