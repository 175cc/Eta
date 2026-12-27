.class Lcom/lcsauce/etaplugin/ArmorBypass$10;
.super Lde/robv/android/xposed/XC_MethodHook;
.source "ArmorBypass.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/lcsauce/etaplugin/ArmorBypass;->installRelayOverlay(Lde/robv/android/xposed/callbacks/XC_LoadPackage$LoadPackageParam;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# direct methods
.method constructor <init>()V
    .registers 1

    .line 2735
    invoke-direct {p0}, Lde/robv/android/xposed/XC_MethodHook;-><init>()V

    return-void
.end method


# virtual methods
.method protected beforeHookedMethod(Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;)V
    .registers 2

    .line 2738
    :try_start_0
    iget-object p1, p1, Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;->thisObject:Ljava/lang/Object;

    instance-of p1, p1, Landroid/app/Activity;

    if-eqz p1, :cond_9

    .line 2739
    invoke-static {}, Lcom/lcsauce/etaplugin/RelayOverlay;->detach()V
    :try_end_9
    .catchall {:try_start_0 .. :try_end_9} :catchall_a

    .line 2742
    :cond_9
    goto :goto_b

    .line 2741
    :catchall_a
    move-exception p1

    .line 2743
    :goto_b
    return-void
.end method
