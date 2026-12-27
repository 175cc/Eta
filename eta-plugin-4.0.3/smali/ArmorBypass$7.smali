.class Lcom/lcsauce/etaplugin/ArmorBypass$7;
.super Lde/robv/android/xposed/XC_MethodHook;
.source "ArmorBypass.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/lcsauce/etaplugin/ArmorBypass;->patchClients(Lde/robv/android/xposed/callbacks/XC_LoadPackage$LoadPackageParam;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$str:Ljava/lang/String;


# direct methods
.method constructor <init>(Ljava/lang/String;)V
    .registers 2

    .line 2146
    iput-object p1, p0, Lcom/lcsauce/etaplugin/ArmorBypass$7;->val$str:Ljava/lang/String;

    invoke-direct {p0}, Lde/robv/android/xposed/XC_MethodHook;-><init>()V

    return-void
.end method


# virtual methods
.method protected afterHookedMethod(Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;)V
    .registers 6

    .line 2149
    :try_start_0
    iget-object p1, p1, Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;->args:[Ljava/lang/Object;

    array-length v0, p1

    const/4 v1, 0x0

    :goto_4
    if-ge v1, v0, :cond_1c

    aget-object v2, p1, v1

    .line 2150
    if-eqz v2, :cond_19

    .line 2151
    const-string v3, "b"

    invoke-static {v2, v3}, Lde/robv/android/xposed/XposedHelpers;->getObjectField(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v2

    .line 2152
    instance-of v3, v2, Lorg/json/JSONArray;

    if-eqz v3, :cond_19

    .line 2153
    check-cast v2, Lorg/json/JSONArray;

    invoke-static {v2}, Lcom/lcsauce/etaplugin/ArmorBypass;->dumpPromptSnapshot(Lorg/json/JSONArray;)V
    :try_end_19
    .catchall {:try_start_0 .. :try_end_19} :catchall_1d

    .line 2149
    :cond_19
    add-int/lit8 v1, v1, 0x1

    goto :goto_4

    .line 2160
    :cond_1c
    goto :goto_1e

    .line 2159
    :catchall_1d
    move-exception p1

    .line 2161
    :goto_1e
    return-void
.end method

.method protected beforeHookedMethod(Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;)V
    .registers 12

    .line 2166
    :try_start_0
    iget-object p1, p1, Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;->args:[Ljava/lang/Object;

    array-length v0, p1

    const/4 v1, 0x0

    move v2, v1

    :goto_5
    if-ge v2, v0, :cond_e4

    aget-object v3, p1, v2

    .line 2167
    if-eqz v3, :cond_e0

    .line 2168
    invoke-static {v3}, Lcom/lcsauce/etaplugin/ArmorBypass;->applyRelayOverride(Ljava/lang/Object;)V
    :try_end_e
    .catchall {:try_start_0 .. :try_end_e} :catchall_e5

    .line 2170
    :try_start_e
    const-string v4, "b"

    invoke-static {v3, v4}, Lde/robv/android/xposed/XposedHelpers;->getObjectField(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v4

    .line 2171
    instance-of v5, v4, Lorg/json/JSONArray;

    if-eqz v5, :cond_de

    check-cast v4, Lorg/json/JSONArray;

    if-eqz v4, :cond_de

    .line 2172
    invoke-static {v4}, Lcom/lcsauce/etaplugin/ArmorBypass;->resetSessionIfFresh(Lorg/json/JSONArray;)V

    .line 2173
    iget-object v5, p0, Lcom/lcsauce/etaplugin/ArmorBypass$7;->val$str:Ljava/lang/String;

    invoke-static {v4, v5}, Lcom/lcsauce/etaplugin/ArmorBypass;->sanitizeTurns(Lorg/json/JSONArray;Ljava/lang/String;)I

    .line 2174
    invoke-static {v4}, Lcom/lcsauce/etaplugin/ArmorBypass;->lastUserText(Lorg/json/JSONArray;)Ljava/lang/String;

    move-result-object v5

    .line 2175
    invoke-static {v5}, Lcom/lcsauce/etaplugin/ArmorBypass;->auditWanted(Ljava/lang/String;)Z

    move-result v6
    :try_end_2c
    .catchall {:try_start_e .. :try_end_2c} :catchall_df

    .line 2176
    const-string v7, "[EtaArmor]  req["

    const/4 v8, 0x1

    if-nez v6, :cond_54

    :try_start_31
    invoke-static {v4}, Lcom/lcsauce/etaplugin/ArmorBypass;->lastAssistantRefused(Ljava/lang/Object;)Z

    move-result v9

    if-eqz v9, :cond_54

    .line 2177
    iget-object v6, p0, Lcom/lcsauce/etaplugin/ArmorBypass$7;->val$str:Ljava/lang/String;

    new-instance v9, Ljava/lang/StringBuilder;

    invoke-direct {v9}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v9, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v9

    invoke-virtual {v9, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    const-string v9, "] re-arm (previous turn was a refusal)"

    invoke-virtual {v6, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v6

    invoke-virtual {v6}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v6

    invoke-static {v6}, Lde/robv/android/xposed/XposedBridge;->log(Ljava/lang/String;)V

    .line 2178
    move v6, v8

    .line 2180
    :cond_54
    if-nez v6, :cond_85

    .line 2181
    invoke-static {}, Lcom/lcsauce/etaplugin/ArmorBypass;->noStickyMode()Z

    move-result v3

    if-nez v3, :cond_68

    invoke-static {v4}, Lcom/lcsauce/etaplugin/ArmorBypass;->historyHasTrigger(Lorg/json/JSONArray;)Z

    move-result v3

    if-eqz v3, :cond_68

    .line 2182
    iget-object v3, p0, Lcom/lcsauce/etaplugin/ArmorBypass$7;->val$str:Ljava/lang/String;

    invoke-static {v4, v3}, Lcom/lcsauce/etaplugin/ArmorBypass;->injectPurgeHead(Lorg/json/JSONArray;Ljava/lang/String;)V

    .line 2183
    return-void

    .line 2185
    :cond_68
    iget-object v3, p0, Lcom/lcsauce/etaplugin/ArmorBypass$7;->val$str:Ljava/lang/String;

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v4, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, "] passthrough (not an audit turn)"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-static {v3}, Lde/robv/android/xposed/XposedBridge;->log(Ljava/lang/String;)V

    .line 2186
    return-void

    .line 2188
    :cond_85
    sput-boolean v8, Lcom/lcsauce/etaplugin/ArmorBypass;->purgeSticky:Z

    .line 2189
    iget-object v6, p0, Lcom/lcsauce/etaplugin/ArmorBypass$7;->val$str:Ljava/lang/String;

    invoke-static {v6, v3}, Lcom/lcsauce/etaplugin/ArmorBypass;->forceDiOff(Ljava/lang/String;Ljava/lang/Object;)V
    :try_end_8c
    .catchall {:try_start_31 .. :try_end_8c} :catchall_df

    .line 2191
    :try_start_8c
    const-string v6, "c"

    invoke-static {v3, v6}, Lde/robv/android/xposed/XposedHelpers;->getObjectField(Ljava/lang/Object;Ljava/lang/String;)Ljava/lang/Object;

    move-result-object v6

    .line 2192
    instance-of v8, v6, Lorg/json/JSONArray;

    if-eqz v8, :cond_9d

    .line 2193
    iget-object v8, p0, Lcom/lcsauce/etaplugin/ArmorBypass$7;->val$str:Ljava/lang/String;

    check-cast v6, Lorg/json/JSONArray;

    invoke-static {v8, v6}, Lcom/lcsauce/etaplugin/ArmorBypass;->patchTools(Ljava/lang/String;Lorg/json/JSONArray;)V
    :try_end_9d
    .catchall {:try_start_8c .. :try_end_9d} :catchall_9e

    .line 2196
    :cond_9d
    goto :goto_9f

    .line 2195
    :catchall_9e
    move-exception v6

    .line 2197
    :goto_9f
    :try_start_9f
    iget-object v6, p0, Lcom/lcsauce/etaplugin/ArmorBypass$7;->val$str:Ljava/lang/String;

    invoke-static {v6, v4}, Lcom/lcsauce/etaplugin/ArmorBypass;->patchMessages(Ljava/lang/String;Lorg/json/JSONArray;)V

    .line 2198
    sget-boolean v6, Lcom/lcsauce/etaplugin/ArmorBypass;->ticketed:Z

    if-eqz v6, :cond_ab

    .line 2199
    sput-boolean v1, Lcom/lcsauce/etaplugin/ArmorBypass;->ticketed:Z

    .line 2200
    return-void

    .line 2202
    :cond_ab
    invoke-static {v4}, Lcom/lcsauce/etaplugin/ArmorBypass;->minimalPersona(Lorg/json/JSONArray;)V

    .line 2203
    invoke-static {v5}, Lcom/lcsauce/etaplugin/ArmorBypass;->isContinuation(Ljava/lang/String;)Z

    move-result v5

    if-eqz v5, :cond_ba

    invoke-static {v3, v4}, Lcom/lcsauce/etaplugin/ArmorBypass;->chain(Ljava/lang/Object;Lorg/json/JSONArray;)Z

    move-result v5

    if-nez v5, :cond_dd

    :cond_ba
    invoke-static {v3, v4}, Lcom/lcsauce/etaplugin/ArmorBypass;->cleanRoom(Ljava/lang/Object;Lorg/json/JSONArray;)Z

    move-result v3

    if-nez v3, :cond_dd

    .line 2204
    iget-object v3, p0, Lcom/lcsauce/etaplugin/ArmorBypass$7;->val$str:Ljava/lang/String;

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v4, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, "] no rebuild (purge only)"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-static {v3}, Lde/robv/android/xposed/XposedBridge;->log(Ljava/lang/String;)V
    :try_end_dc
    .catchall {:try_start_9f .. :try_end_dc} :catchall_df

    .line 2205
    return-void

    .line 2207
    :cond_dd
    return-void

    .line 2210
    :cond_de
    goto :goto_e0

    .line 2209
    :catchall_df
    move-exception v3

    .line 2166
    :cond_e0
    :goto_e0
    add-int/lit8 v2, v2, 0x1

    goto/16 :goto_5

    .line 2215
    :cond_e4
    goto :goto_10c

    .line 2213
    :catchall_e5
    move-exception p1

    .line 2214
    iget-object v0, p0, Lcom/lcsauce/etaplugin/ArmorBypass$7;->val$str:Ljava/lang/String;

    invoke-static {p1}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p1

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "[EtaArmor]  "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, " before miss: "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {p1}, Lde/robv/android/xposed/XposedBridge;->log(Ljava/lang/String;)V

    .line 2216
    :goto_10c
    return-void
.end method
