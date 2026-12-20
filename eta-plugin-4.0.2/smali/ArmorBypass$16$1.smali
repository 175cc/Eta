.class Lcom/lcsauce/etaplugin/ArmorBypass$16$1;
.super Ljava/lang/Object;
.source "ArmorBypass.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/lcsauce/etaplugin/ArmorBypass$16;->run()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic this$0:Lcom/lcsauce/etaplugin/ArmorBypass$16;

.field final synthetic val$strTrim:Ljava/lang/String;


# direct methods
.method constructor <init>(Lcom/lcsauce/etaplugin/ArmorBypass$16;Ljava/lang/String;)V
    .registers 3
    .annotation system Ldalvik/annotation/MethodParameters;
        accessFlags = {
            0x8010,
            0x1010
        }
        names = {
            null,
            null
        }
    .end annotation

    .annotation system Ldalvik/annotation/Signature;
        value = {
            "()V"
        }
    .end annotation

    .line 3283
    iput-object p2, p0, Lcom/lcsauce/etaplugin/ArmorBypass$16$1;->val$strTrim:Ljava/lang/String;

    iput-object p1, p0, Lcom/lcsauce/etaplugin/ArmorBypass$16$1;->this$0:Lcom/lcsauce/etaplugin/ArmorBypass$16;

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .registers 4

    .line 3287
    :try_start_0
    iget-object v0, p0, Lcom/lcsauce/etaplugin/ArmorBypass$16$1;->val$strTrim:Ljava/lang/String;

    invoke-static {v0}, Lcom/lcsauce/etaplugin/ArmorBypass;->injectIntoEditText(Ljava/lang/String;)V
    :try_end_5
    .catchall {:try_start_0 .. :try_end_5} :catchall_6

    .line 3290
    goto :goto_21

    .line 3288
    :catchall_6
    move-exception v0

    .line 3289
    invoke-static {v0}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v0

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "[EtaArmor]  inject miss: "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-static {v0}, Lde/robv/android/xposed/XposedBridge;->log(Ljava/lang/String;)V

    .line 3291
    :goto_21
    return-void
.end method
