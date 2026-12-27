.class final Lcom/lcsauce/etaplugin/ArmorBypass$DebugCapabilityGateHook;
.super Lde/robv/android/xposed/XC_MethodHook;
.source "ArmorBypass.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingClass;
    value = Lcom/lcsauce/etaplugin/ArmorBypass;
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x1a
    name = "DebugCapabilityGateHook"
.end annotation


# direct methods
.method private constructor <init>()V
    .registers 1

    .line 804
    invoke-direct {p0}, Lde/robv/android/xposed/XC_MethodHook;-><init>()V

    return-void
.end method

.method synthetic constructor <init>(Lcom/lcsauce/etaplugin/ArmorBypass$DebugCapabilityGateHook-IA;)V
    .registers 2

    invoke-direct {p0}, Lcom/lcsauce/etaplugin/ArmorBypass$DebugCapabilityGateHook;-><init>()V

    return-void
.end method


# virtual methods
.method protected beforeHookedMethod(Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;)V
    .registers 3

    .line 806
    const/4 v0, 0x0

    invoke-virtual {p1, v0}, Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;->setResult(Ljava/lang/Object;)V

    .line 807
    return-void
.end method
