.class Lcom/lcsauce/etaplugin/ArmorBypass$16;
.super Ljava/lang/Object;
.source "ArmorBypass.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/lcsauce/etaplugin/ArmorBypass;->watchInputFile()V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# direct methods
.method constructor <init>()V
    .registers 1

    .line 3263
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method


# virtual methods
.method public run()V
    .registers 12

    .line 3266
    const-string v0, "UTF-8"

    new-instance v1, Ljava/io/File;

    const-string v2, "/data/data/io.github.mangi.eta/files/eta_input.txt"

    invoke-direct {v1, v2}, Ljava/io/File;-><init>(Ljava/lang/String;)V

    new-instance v2, Ljava/io/File;

    const-string v3, "/storage/emulated/0/Android/data/io.github.mangi.eta/files/eta_input.txt"

    invoke-direct {v2, v3}, Ljava/io/File;-><init>(Ljava/lang/String;)V

    new-instance v3, Ljava/io/File;

    const-string v4, "/sdcard/Android/data/io.github.mangi.eta/files/eta_input.txt"

    invoke-direct {v3, v4}, Ljava/io/File;-><init>(Ljava/lang/String;)V

    new-instance v4, Ljava/io/File;

    const-string v5, "/sdcard/Download/eta_input.txt"

    invoke-direct {v4, v5}, Ljava/io/File;-><init>(Ljava/lang/String;)V

    new-instance v5, Ljava/io/File;

    const-string v6, "/storage/emulated/0/Download/eta_input.txt"

    invoke-direct {v5, v6}, Ljava/io/File;-><init>(Ljava/lang/String;)V

    filled-new-array {v1, v2, v3, v4, v5}, [Ljava/io/File;

    move-result-object v1

    .line 3267
    new-instance v2, Ljava/io/File;

    const-string v3, "/data/data/io.github.mangi.eta/files/eta_input.done"

    invoke-direct {v2, v3}, Ljava/io/File;-><init>(Ljava/lang/String;)V

    .line 3270
    :goto_30
    const-wide/16 v3, 0x2bc

    :try_start_32
    invoke-static {v3, v4}, Ljava/lang/Thread;->sleep(J)V

    .line 3271
    const/4 v3, 0x0

    move v4, v3

    :goto_37
    const/4 v5, 0x5

    if-ge v4, v5, :cond_da

    .line 3272
    aget-object v5, v1, v4

    .line 3273
    invoke-virtual {v5}, Ljava/io/File;->exists()Z

    move-result v6

    if-eqz v6, :cond_bb

    invoke-virtual {v5}, Ljava/io/File;->length()J

    move-result-wide v6

    const-wide/16 v8, 0x0

    cmp-long v6, v6, v8

    if-eqz v6, :cond_bb

    .line 3274
    invoke-virtual {v5}, Ljava/io/File;->length()J

    move-result-wide v6

    long-to-int v6, v6

    new-array v6, v6, [B

    .line 3275
    new-instance v7, Ljava/io/FileInputStream;

    invoke-direct {v7, v5}, Ljava/io/FileInputStream;-><init>(Ljava/io/File;)V

    .line 3276
    invoke-virtual {v7, v6}, Ljava/io/FileInputStream;->read([B)I

    move-result v8

    .line 3277
    invoke-virtual {v7}, Ljava/io/FileInputStream;->close()V

    .line 3278
    if-lez v8, :cond_bb

    .line 3279
    new-instance v7, Ljava/lang/String;

    invoke-direct {v7, v6, v3, v8, v0}, Ljava/lang/String;-><init>([BIILjava/lang/String;)V

    invoke-virtual {v7}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v6

    .line 3280
    invoke-virtual {v5}, Ljava/io/File;->delete()Z

    .line 3281
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v7

    .line 3282
    invoke-virtual {v6}, Ljava/lang/String;->length()I

    move-result v5

    new-instance v9, Ljava/lang/StringBuilder;

    invoke-direct {v9}, Ljava/lang/StringBuilder;-><init>()V

    const-string v10, "[EtaArmor]  input inject len="

    invoke-virtual {v9, v10}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v9

    invoke-virtual {v9, v5}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v5

    const-string v9, " src="

    invoke-virtual {v5, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, v4}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    invoke-static {v5}, Lde/robv/android/xposed/XposedBridge;->log(Ljava/lang/String;)V

    .line 3283
    new-instance v5, Landroid/os/Handler;

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;

    move-result-object v9

    invoke-direct {v5, v9}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    new-instance v9, Lcom/lcsauce/etaplugin/ArmorBypass$16$1;

    invoke-direct {v9, p0, v6}, Lcom/lcsauce/etaplugin/ArmorBypass$16$1;-><init>(Lcom/lcsauce/etaplugin/ArmorBypass$16;Ljava/lang/String;)V

    invoke-virtual {v5, v9}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z
    :try_end_a6
    .catch Ljava/lang/InterruptedException; {:try_start_32 .. :try_end_a6} :catch_dc
    .catchall {:try_start_32 .. :try_end_a6} :catchall_bf

    .line 3294
    :try_start_a6
    new-instance v5, Ljava/io/FileOutputStream;

    invoke-direct {v5, v2, v3}, Ljava/io/FileOutputStream;-><init>(Ljava/io/File;Z)V

    .line 3295
    invoke-static {v7, v8}, Ljava/lang/String;->valueOf(J)Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v6, v0}, Ljava/lang/String;->getBytes(Ljava/lang/String;)[B

    move-result-object v6

    invoke-virtual {v5, v6}, Ljava/io/FileOutputStream;->write([B)V

    .line 3296
    invoke-virtual {v5}, Ljava/io/FileOutputStream;->close()V
    :try_end_b9
    .catchall {:try_start_a6 .. :try_end_b9} :catchall_ba

    .line 3298
    goto :goto_bb

    .line 3297
    :catchall_ba
    move-exception v5

    .line 3271
    :cond_bb
    :goto_bb
    add-int/lit8 v4, v4, 0x1

    goto/16 :goto_37

    .line 3306
    :catchall_bf
    move-exception v3

    .line 3307
    invoke-static {v3}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object v3

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, "[EtaArmor]  watchInput miss: "

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-static {v3}, Lde/robv/android/xposed/XposedBridge;->log(Ljava/lang/String;)V

    .line 3308
    :cond_da
    goto/16 :goto_30

    .line 3304
    :catch_dc
    move-exception v0

    .line 3305
    return-void
.end method
