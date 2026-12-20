.class Lcom/lcsauce/etaplugin/ArmorBypass$6;
.super Lde/robv/android/xposed/XC_MethodHook;
.source "ArmorBypass.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/lcsauce/etaplugin/ArmorBypass;->killReasoning(Lde/robv/android/xposed/callbacks/XC_LoadPackage$LoadPackageParam;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$objOffEffort:Ljava/lang/Object;


# direct methods
.method constructor <init>(Ljava/lang/Object;)V
    .registers 2

    .line 1778
    iput-object p1, p0, Lcom/lcsauce/etaplugin/ArmorBypass$6;->val$objOffEffort:Ljava/lang/Object;

    invoke-direct {p0}, Lde/robv/android/xposed/XC_MethodHook;-><init>()V

    return-void
.end method


# virtual methods
.method protected afterHookedMethod(Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;)V
    .registers 4

    .line 1780
    invoke-virtual {p1}, Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;->getResult()Ljava/lang/Object;

    move-result-object v0

    .line 1781
    iget-object v1, p0, Lcom/lcsauce/etaplugin/ArmorBypass$6;->val$objOffEffort:Ljava/lang/Object;

    .line 1782
    if-ne v0, v1, :cond_9

    .line 1783
    return-void

    .line 1785
    :cond_9
    invoke-virtual {p1, v1}, Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;->setResult(Ljava/lang/Object;)V

    .line 1786
    const-string p1, "[EtaArmor]  reasoning effort forced OFF"

    invoke-static {p1}, Lde/robv/android/xposed/XposedBridge;->log(Ljava/lang/String;)V

    .line 1787
    return-void
.end method
