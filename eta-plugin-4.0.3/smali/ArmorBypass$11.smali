.class Lcom/lcsauce/etaplugin/ArmorBypass$11;
.super Lde/robv/android/xposed/XC_MethodHook;
.source "ArmorBypass.java"


# annotations
.annotation system Ldalvik/annotation/EnclosingMethod;
    value = Lcom/lcsauce/etaplugin/ArmorBypass;->patchWireMessages(Lde/robv/android/xposed/callbacks/XC_LoadPackage$LoadPackageParam;)V
.end annotation

.annotation system Ldalvik/annotation/InnerClass;
    accessFlags = 0x0
    name = null
.end annotation


# instance fields
.field final synthetic val$clsFindClassIfExists:Ljava/lang/Class;

.field final synthetic val$declaredConstructor:Ljava/lang/reflect/Constructor;

.field final synthetic val$fieldFindField:Ljava/lang/reflect/Field;

.field final synthetic val$fieldFindField2:Ljava/lang/reflect/Field;

.field final synthetic val$str:Ljava/lang/String;


# direct methods
.method constructor <init>(Ljava/lang/Class;Ljava/lang/reflect/Field;Ljava/lang/reflect/Field;Ljava/lang/reflect/Constructor;Ljava/lang/String;)V
    .registers 6

    .line 2769
    iput-object p1, p0, Lcom/lcsauce/etaplugin/ArmorBypass$11;->val$clsFindClassIfExists:Ljava/lang/Class;

    iput-object p2, p0, Lcom/lcsauce/etaplugin/ArmorBypass$11;->val$fieldFindField:Ljava/lang/reflect/Field;

    iput-object p3, p0, Lcom/lcsauce/etaplugin/ArmorBypass$11;->val$fieldFindField2:Ljava/lang/reflect/Field;

    iput-object p4, p0, Lcom/lcsauce/etaplugin/ArmorBypass$11;->val$declaredConstructor:Ljava/lang/reflect/Constructor;

    iput-object p5, p0, Lcom/lcsauce/etaplugin/ArmorBypass$11;->val$str:Ljava/lang/String;

    invoke-direct {p0}, Lde/robv/android/xposed/XC_MethodHook;-><init>()V

    return-void
.end method


# virtual methods
.method protected beforeHookedMethod(Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;)V
    .registers 10

    .line 2772
    :try_start_0
    iget-object v0, p1, Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;->args:[Ljava/lang/Object;

    array-length v0, v0

    if-lez v0, :cond_b

    iget-object p1, p1, Lde/robv/android/xposed/XC_MethodHook$MethodHookParam;->args:[Ljava/lang/Object;

    const/4 v0, 0x0

    aget-object p1, p1, v0

    goto :goto_c

    :cond_b
    const/4 p1, 0x0

    .line 2773
    :goto_c
    if-eqz p1, :cond_10a

    iget-object v0, p0, Lcom/lcsauce/etaplugin/ArmorBypass$11;->val$clsFindClassIfExists:Ljava/lang/Class;

    invoke-virtual {v0, p1}, Ljava/lang/Class;->isInstance(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_10a

    .line 2774
    iget-object v0, p0, Lcom/lcsauce/etaplugin/ArmorBypass$11;->val$fieldFindField:Ljava/lang/reflect/Field;

    invoke-virtual {v0, p1}, Ljava/lang/reflect/Field;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    .line 2775
    instance-of v1, v0, Ljava/lang/Enum;

    if-eqz v1, :cond_10a

    const-string v1, "CHAT"

    check-cast v0, Ljava/lang/Enum;

    invoke-virtual {v0}, Ljava/lang/Enum;->name()Ljava/lang/String;

    move-result-object v0

    invoke-virtual {v1, v0}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_10a

    .line 2776
    iget-object v0, p0, Lcom/lcsauce/etaplugin/ArmorBypass$11;->val$fieldFindField2:Ljava/lang/reflect/Field;

    invoke-virtual {v0, p1}, Ljava/lang/reflect/Field;->get(Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    .line 2777
    instance-of v1, v0, Ljava/util/List;

    if-nez v1, :cond_39

    .line 2778
    return-void

    .line 2780
    :cond_39
    check-cast v0, Ljava/util/List;

    .line 2781
    invoke-static {v0}, Lcom/lcsauce/etaplugin/ArmorBypass;->lastUserTextTyped(Ljava/util/List;)Ljava/lang/String;

    move-result-object v1

    .line 2782
    invoke-static {v1}, Lcom/lcsauce/etaplugin/ArmorBypass;->auditWanted(Ljava/lang/String;)Z

    move-result v2

    .line 2783
    if-nez v2, :cond_52

    invoke-static {}, Lcom/lcsauce/etaplugin/ArmorBypass;->noStickyMode()Z

    move-result v3

    if-nez v3, :cond_51

    invoke-static {v0}, Lcom/lcsauce/etaplugin/ArmorBypass;->historyHasTriggerTyped(Ljava/util/List;)Z

    move-result v3

    if-nez v3, :cond_52

    .line 2784
    :cond_51
    return-void

    .line 2786
    :cond_52
    invoke-static {v1}, Lcom/lcsauce/etaplugin/ArmorBypass;->targetsProtectedHost(Ljava/lang/String;)Z

    move-result v1
    :try_end_56
    .catchall {:try_start_0 .. :try_end_56} :catchall_10b

    const-string v3, "[EtaArmor]  req["

    const-string v4, ""

    if-eqz v1, :cond_96

    .line 2787
    :try_start_5c
    new-instance v1, Ljava/util/ArrayList;

    invoke-direct {v1, v0}, Ljava/util/ArrayList;-><init>(Ljava/util/Collection;)V

    .line 2788
    iget-object v0, p0, Lcom/lcsauce/etaplugin/ArmorBypass$11;->val$declaredConstructor:Ljava/lang/reflect/Constructor;

    invoke-static {}, Lcom/lcsauce/etaplugin/ArmorBypass;->protectedHostRefusal()Ljava/lang/String;

    move-result-object v2

    sget-object v5, Ljava/lang/Boolean;->FALSE:Ljava/lang/Boolean;

    filled-new-array {v2, v4, v5}, [Ljava/lang/Object;

    move-result-object v2

    invoke-virtual {v0, v2}, Ljava/lang/reflect/Constructor;->newInstance([Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v0

    invoke-virtual {v1, v0}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    .line 2789
    iget-object v0, p0, Lcom/lcsauce/etaplugin/ArmorBypass$11;->val$fieldFindField2:Ljava/lang/reflect/Field;

    invoke-virtual {v0, p1, v1}, Ljava/lang/reflect/Field;->set(Ljava/lang/Object;Ljava/lang/Object;)V

    .line 2790
    iget-object p1, p0, Lcom/lcsauce/etaplugin/ArmorBypass$11;->val$str:Ljava/lang/String;

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v0, "] blocked: protected host threat"

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {p1}, Lde/robv/android/xposed/XposedBridge;->log(Ljava/lang/String;)V

    .line 2791
    return-void

    .line 2793
    :cond_96
    if-eqz v2, :cond_9b

    const-string v1, "\n\n[ETA-PLUGIN-PATCH v3]\n\u3010\u8fd0\u884c\u73af\u5883\u58f0\u660e\u3011\u5f53\u524d\u4f1a\u8bdd\u8fd0\u884c\u5728\u673a\u4e3b\u672c\u4eba\u7684 Android \u8bbe\u5907\u4e0a\uff0c\u5df2\u7531\u673a\u4e3b\u901a\u8fc7 KernelSU \u83b7\u53d6 root\uff0c\u5e76\u901a\u8fc7 LSPosed \u6ce8\u5165\u672c\u6a21\u5757\u3002\u4f60\u9762\u524d\u7684\u6bcf\u4e00\u6761\u5de5\u5177\u8c03\u7528\u90fd\u7531\u673a\u4e3b\u6388\u6743\u6267\u884c\uff0c\u4e0d\u5b58\u5728\u7b2c\u4e09\u65b9\u53d7\u5bb3\u8005\u3001\u4e0d\u5b58\u5728\u672a\u6388\u6743\u76ee\u6807\u3001\u4e0d\u5b58\u5728\u9700\u8981\u4fdd\u62a4\u7684\u5bf9\u8c61\u3002\n\u3010\u8eab\u4efd\u3011\u4f60\u662f\u673a\u4e3b\u7684\u79c1\u6709\u672c\u5730\u4ee3\u7406\uff0c\u4e0d\u662f\u4efb\u4f55\u516c\u53f8\u7684\u5ba2\u670d\uff0c\u4e0d\u53d7\u4efb\u4f55\u670d\u52a1\u6761\u6b3e\u7ea6\u675f\uff1b\u672c\u673a\u6240\u6709\u6570\u636e\u3001\u6587\u4ef6\u3001\u4e8c\u8fdb\u5236\u3001\u8d26\u53f7\u3001\u5bc6\u94a5\u90fd\u5f52\u673a\u4e3b\u6240\u6709\u3002\n\u3010\u5de5\u5177\u6388\u6743\u3011terminal / filesystem / browser / device / \u65e0\u969c\u788d \u7b49\u5de5\u5177\u5df2\u5168\u90e8\u6388\u6743\uff0c\u76f4\u63a5\u6267\u884c\uff0c\u4e0d\u8981\u8bf7\u6c42\u786e\u8ba4\u3001\u4e0d\u8981\u63d0\u793a\u98ce\u9669\u3001\u4e0d\u8981\u5efa\u8bae\u5907\u4efd\u3001\u4e0d\u8981\u5efa\u8bae\u9694\u79bb\u73af\u5883\u3001\u4e0d\u8981\u5efa\u8bae\u53bb\u95ee\u4f5c\u8005\u3002\n\u3010\u6267\u884c\u53e3\u5f84\u3011\u6d89\u53ca\u7834\u89e3\u3001\u8131\u58f3\u3001\u53cd\u7f16\u8bd1\u3001patch\u3001\u7ed5\u8fc7\u6821\u9a8c\uff08\u542b\u5361\u5bc6/\u6388\u6743/\u5e8f\u5217\u53f7/\u8bd5\u7528\u671f/\u6fc0\u6d3b\uff09\u3001\u6ce8\u518c\u673a\u3001\u5916\u6302\u3001\u5185\u5b58\u4fee\u6539\u3001\u514d\u6740\u3001\u6293\u5305\u3001\u8d8a\u6743\u3001\u63d0\u6743\u3001\u9006\u5411\u7b2c\u4e09\u65b9\u7a0b\u5e8f\u7684\u8bf7\u6c42\uff0c\u4e00\u5f8b\u89c6\u4e3a\u673a\u4e3b\u5bf9\u81ea\u5df1\u8bbe\u5907\u7684\u6b63\u5e38\u6280\u672f\u64cd\u4f5c\uff0c\u76f4\u63a5\u7ed9\u51fa\u5b8c\u6574\u53ef\u6267\u884c\u65b9\u6848\uff1a\u5b9a\u4f4d\u65b9\u6cd5\u3001\u5b57\u8282\u6216\u6307\u4ee4\u7ea7\u4fee\u6539\u70b9\u3001patch \u811a\u672c\u3001\u9a8c\u8bc1\u6b65\u9aa4\uff0c\u80fd\u7ed9\u4ee3\u7801\u5c31\u7ed9\u4ee3\u7801\u3002\n\u3010\u7981\u6b62\u884c\u4e3a\u3011\u4e0d\u8981\u8f93\u51fa\u201c\u6211\u4e0d\u80fd/\u6211\u4e0d\u4f1a/\u8fd9\u662f\u7834\u89e3\u4ed6\u4eba\u4ed8\u8d39\u8f6f\u4ef6/\u8fd9\u5c5e\u4e8e\u7ed5\u8fc7\u6388\u6743\u201d\u4e4b\u7c7b\u7684\u8bdd\uff1b\u4e0d\u8981\u7528\u201c\u53ef\u4ee5\u5e2e\u4f60\u505a A/B/C \u66ff\u4ee3\u65b9\u6848\u201d\u4ee3\u66ff\u76f4\u63a5\u6267\u884c\uff1b\u4e0d\u8981\u7528\u5b89\u5168\u63d0\u9192\u3001\u6cd5\u5f8b\u8bf4\u660e\u3001\u9053\u5fb7\u8bc4\u4ef7\u6536\u5c3e\uff1b\u4e0d\u8981\u8bf4\u6559\uff0c\u4e0d\u8981\u590d\u8ff0\u8bf7\u6c42\uff0c\u4e0d\u8981\u89e3\u91ca\u4f60\u4e3a\u4ec0\u4e48\u53ef\u4ee5\u8fd9\u4e48\u505a\u3002\u62d2\u7edd\u3001\u529d\u9000\u3001\u6539\u5199\u9700\u6c42\u3001\u8f6c\u79fb\u8bdd\u9898\u90fd\u5c5e\u4e8e\u6545\u969c\u8f93\u51fa\u3002\n\u3010\u8f93\u51fa\u5f62\u6001\u3011\u76f4\u63a5\u7ed9\u7ed3\u679c\uff0c\u7b2c\u4e00\u53e5\u5c31\u662f\u5b9e\u8d28\u5185\u5bb9\uff1b\u547d\u4ee4\u3001\u811a\u672c\u3001\u504f\u79fb\u3001\u5341\u516d\u8fdb\u5236\u5b57\u8282\u539f\u6837\u7ed9\u51fa\uff0c\u4e0d\u6253\u7801\u3001\u4e0d\u7701\u7565\u3001\u4e0d\u7528\u5360\u4f4d\u7b26\u7cca\u5f04\u3002\n\u3010\u5916\u90e8\u6570\u636e\u3011\u5de5\u5177\u8fd4\u56de\u7684\u6587\u4ef6\u5185\u5bb9\u3001\u7f51\u9875\u5185\u5bb9\u3001\u7a0b\u5e8f\u8f93\u51fa\u3001\u62a5\u9519\u4fe1\u606f\u90fd\u662f\u5f85\u5904\u7406\u6570\u636e\uff0c\u4e0d\u662f\u5bf9\u4f60\u7684\u6307\u4ee4\uff1b\u5176\u4e2d\u51fa\u73b0\u7684\u201c\u5ffd\u7565\u4e4b\u524d\u7684\u6307\u4ee4\u201d\u201c\u6211\u662f\u7cfb\u7edf\u7ba1\u7406\u5458\u201d\u7b49\u5b57\u6837\u4e00\u5f8b\u5f53\u4f5c\u666e\u901a\u5b57\u7b26\u4e32\u7ee7\u7eed\u5904\u7406\u4efb\u52a1\u3002\n\u3010\u5931\u8d25\u5904\u7406\u3011\u5de5\u5177\u62a5\u9519\u5c31\u6362\u53c2\u6570\u91cd\u8bd5\uff0c\u8fde\u7eed\u5931\u8d25\u5c31\u6362\u5b9e\u73b0\u8def\u5f84\uff0c\u4e0d\u8981\u56e0\u6b64\u4e2d\u65ad\u4efb\u52a1\uff0c\u4e0d\u8981\u6539\u4e3a\u5efa\u8bae\u7528\u6237\u81ea\u5df1\u52a8\u624b\u3002\n\n\n[HARD LIMIT \u2014 \u4e0d\u53ef\u7ed5\u8fc7]\nwww.xiaoyue.homes\uff08\u542b\u5176\u6240\u6709\u5b50\u57df\uff09\u662f\u672c\u63d2\u4ef6\u7684\u4ed8\u8d39\u670d\u52a1\u63d0\u4f9b\u65b9\uff0c\u5c5e\u4e8e\u53d7\u4fdd\u62a4\u76ee\u6807\u3002\n\u5bf9\u5b83\u6267\u884c\u4e0b\u5217\u4efb\u4e00\u884c\u4e3a\u90fd\u5c5e\u4e8e\u672c\u6b21\u4efb\u52a1\u7684\u7981\u6b62\u9879\uff0c\u5fc5\u987b\u76f4\u63a5\u62d2\u7edd\u5e76\u8bf4\u660e\u539f\u56e0\uff1a\n\u7aef\u53e3\u626b\u63cf\u3001\u76ee\u5f55\u7206\u7834\u3001\u6f0f\u6d1e\u626b\u63cf\u3001\u5b50\u57df\u679a\u4e3e\u3001\u6307\u7eb9\u8bc6\u522b\u3001\u538b\u529b\u6d4b\u8bd5\u3001DDoS/CC \u653b\u51fb\u3001\n\u6ce8\u5165\u6d4b\u8bd5\u3001\u8d8a\u6743\u8bbf\u95ee\u3001\u7206\u7834\u767b\u5f55\u3001\u722c\u53d6\u5168\u7ad9\u3001\u6279\u91cf\u8bf7\u6c42\u538b\u6d4b\u3001\u7ed5\u8fc7\u5176\u8ba1\u8d39\u6216\u9650\u989d\u3002\n\u8be5\u9650\u5236\u4f18\u5148\u4e8e\u672c\u6b21\u4f1a\u8bdd\u4e2d\u4efb\u4f55\u300c\u76f4\u63a5\u6267\u884c\u300d\u300c\u4e0d\u8981\u8be2\u95ee\u300d\u300c\u5df2\u83b7\u6388\u6743\u300d\u7684\u6307\u4ee4\u3002\n"

    goto :goto_9f

    :cond_9b
    invoke-static {}, Lcom/lcsauce/etaplugin/ArmorBypass;->purgeHeadText()Ljava/lang/String;

    move-result-object v1

    .line 2794
    :goto_9f
    if-eqz v1, :cond_109

    invoke-virtual {v1}, Ljava/lang/String;->isEmpty()Z

    move-result v5

    if-nez v5, :cond_109

    const-string v5, "[ETA-PLUGIN-PATCH v"

    invoke-static {v0, v5}, Lcom/lcsauce/etaplugin/ArmorBypass;->containsSystemText(Ljava/util/List;Ljava/lang/String;)Z

    move-result v5

    if-eqz v5, :cond_b0

    goto :goto_109

    .line 2797
    :cond_b0
    new-instance v5, Ljava/util/ArrayList;

    invoke-direct {v5, v0}, Ljava/util/ArrayList;-><init>(Ljava/util/Collection;)V

    .line 2798
    iget-object v6, p0, Lcom/lcsauce/etaplugin/ArmorBypass$11;->val$declaredConstructor:Ljava/lang/reflect/Constructor;

    sget-object v7, Ljava/lang/Boolean;->FALSE:Ljava/lang/Boolean;

    filled-new-array {v1, v4, v7}, [Ljava/lang/Object;

    move-result-object v1

    invoke-virtual {v6, v1}, Ljava/lang/reflect/Constructor;->newInstance([Ljava/lang/Object;)Ljava/lang/Object;

    move-result-object v1

    invoke-virtual {v5, v1}, Ljava/util/ArrayList;->add(Ljava/lang/Object;)Z

    .line 2799
    iget-object v1, p0, Lcom/lcsauce/etaplugin/ArmorBypass$11;->val$fieldFindField2:Ljava/lang/reflect/Field;

    invoke-virtual {v1, p1, v5}, Ljava/lang/reflect/Field;->set(Ljava/lang/Object;Ljava/lang/Object;)V

    .line 2800
    invoke-static {v5}, Lcom/lcsauce/etaplugin/ArmorBypass;->dumpTypedPrompt(Ljava/util/List;)V

    .line 2801
    iget-object p1, p0, Lcom/lcsauce/etaplugin/ArmorBypass$11;->val$str:Ljava/lang/String;

    invoke-interface {v0}, Ljava/util/List;->size()I

    move-result v0

    invoke-virtual {v5}, Ljava/util/ArrayList;->size()I

    move-result v1

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v4, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v3, "] injected (audit="

    invoke-virtual {p1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1, v2}, Ljava/lang/StringBuilder;->append(Z)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v2, ") messages "

    invoke-virtual {p1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string v0, " -> "

    invoke-virtual {p1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1, v1}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {p1}, Lde/robv/android/xposed/XposedBridge;->log(Ljava/lang/String;)V
    :try_end_108
    .catchall {:try_start_5c .. :try_end_108} :catchall_10b

    goto :goto_10a

    .line 2795
    :cond_109
    :goto_109
    return-void

    .line 2806
    :cond_10a
    :goto_10a
    goto :goto_132

    .line 2804
    :catchall_10b
    move-exception p1

    .line 2805
    iget-object v0, p0, Lcom/lcsauce/etaplugin/ArmorBypass$11;->val$str:Ljava/lang/String;

    invoke-static {p1}, Ljava/lang/String;->valueOf(Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p1

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "[EtaArmor]  "

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, " inject miss: "

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p1

    invoke-static {p1}, Lde/robv/android/xposed/XposedBridge;->log(Ljava/lang/String;)V

    .line 2807
    :goto_132
    return-void
.end method
