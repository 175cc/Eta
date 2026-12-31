# EtaPlugin 2.34 适配 Eta 4.0.5-debug 的修复补丁

针对模块 `com.lcsauce.etaplugin` v2.34 (versionCode 66) 在宿主
`io.github.mangi.eta 4.0.5-debug` (versionCode 2026123101) 上所有钩子 MISS、
以及中途一版错误修改导致 `Runtime 运行失败` 的最终修复。

> 4.0.5 同步复核（2026-12-31）：8 个 debug 钩子的目标类/方法签名在 4.0.5 中全部保持不变，
> 钩子逻辑无需改动；已按 4.0.5 源码重新汇编 smali 并打包，启动日志版本区间更新为
> `eta 3.3.5~4.0.5`，沿用 WakeGuard 签名，可与已装同签名模块覆盖安装。
> `EtaPlugin-2.34-4.0.5-debugfix.apk` 的 SHA-256：`6904a0ee98f2ed5324447a48984f385e255a96cd6ae1bafb162e858c9c156ef1`。
> 4.0.3 起上游给 debug 包加了 `applicationIdSuffix = ".debug"`，本 fork 的 Android 13 重放脚本
> 会移除该后缀，产物包名仍为 `io.github.mangi.eta`，LSPosed 作用域与
> `/data/data/io.github.mangi.eta/files` 路径继续生效；若装的是上游未改包名的官方 debug 包
> （包名 `io.github.mangi.eta.debug`），本模块不适用。
>
> **适配范围声明**：本目录（EtaPlugin 2.34 修复版 APK、smali/源码、对照表）仅针对当前组合
> 「Eta 4.0.5-debug（Android 13 适配包，versionCode 2026123101）+ Android 13」验证；
> 不保证对其它 Eta 版本或其它宿主变体生效，上游升级后需重新核对 8 个 debug 钩子目标签名。

## 目录内容

| 路径 | 说明 |
|---|---|
| `EtaPlugin-2.34-4.0.5-debugfix.apk` | 4.0.5 重新汇编并签名的模块 APK（v2.34 / 66，签名 `CN=WakeGuard, O=YG`，与手机上已装模块同签名，可直接覆盖安装） |
| `对照表.md` | 原版模块（`ArmorBypass.java.orig`）的混淆类名/方法名与 Eta 4.0.2 debug 源码真实类名的完整对照，以及 p5 修复记录 |
| `src/ArmorBypass.java.orig` | 模块原版 `ArmorBypass`（jadx 反编译） |
| `src/ArmorBypass.java` | 修复后的 `ArmorBypass` 源码（完整文件，不依赖其它类的改动） |
| `src/ArmorBypass.patch` | 原版 → 修复版 的 unified diff |
| `smali/` | 由修复版源码 D8 出的 `ArmorBypass*.smali`（24 个文件），可直接拼回原 APK 的 smali 树重建 |
| `tools/build.sh` | 从原始模块 APK 重建的脚本（baksmali → 覆盖 smali → 汇编 → 重打包 → 签名） |
| `tools/SignApk.java` | 无 apksigner 时的 Java 签名器（依赖 apksig.jar 与 keystore） |
| `tools/xposed-stub/` | 编译 `ArmorBypass.java` 用的 Xposed API 最小桩源码 |

## 根因

模块靠**硬编码短类名**反射定位 Eta 内部类（`ba5` / `o00` / `pv` / `rn` / `sv6` …），
这些短名是 R8 **release 包**混淆产物。当前安装的宿主是 **debug 包**
（`app/build.gradle.kts`：debug `isMinifyEnabled = false`），类名和字段名都是源码真实名字
（`io.github.mangi.eta.agent.model.provider.ProviderRequest` 等），
21 个 dex 全量扫描里 `Lba5;` / `Ly25;` / `Lo00;` 命中数均为 0，所以所有旧钩子必然 MISS。

## 修复内容（全部在 `ArmorBypass.apply()` 的 debug 分支）

1. **变体探测**：`isRequestObject()` 兼容混淆版（`ba5`：字段 a/b/c/d/e，b/c 为 List 或 JSONArray）
   与 debug 版（`ProviderRequest`：字段 `messages`/`tools` 均为 `java.util.List`），
   新增 `isEtaDebug(classLoader)`。
2. **能力门禁**：hook `AgentToolCapabilities.unavailableCode(...)` before 恒 `setResult(null)` → 所有工具可用。
3. **权限对象**：hook `AgentRuntimePolicy.permissions(SharedPreferences)` after，
   返回的 `Permissions` 中所有 boolean 字段置 true。
4. **能力快照**：hook `AgentToolCapabilities$Companion.capture(Context)` after，
   返回的 `AgentToolCapabilities` 中所有 boolean 字段置 true。
   （判断逻辑复刻旧版 `forcePermissions`：返回值带 ≥5 个 boolean 字段才改写。）
5. **prefs 开关**：hook `io.github.mangi.eta.config.Prefs.isEnabled(String)` / `getString(String)`，
   `isAgentKey()` 命中的开关强制 true。
6. **提示词装配（破甲注入核心）**：hook `AgentPromptBuilder.buildSystemMessages(...)`
   - before：`args[3]`（`rootAvailable: Boolean`）置 true；
   - after：返回 `List<AgentMessage.System>`，无 `[ETA-PLUGIN-PATCH v` 时在末尾追加一条
     `AgentMessage.System(content = OVERRIDE, messageId = "", isCharacterPersona = false)`；
     返回的 `buildList` 不可变，复制到 `ArrayList` 后 `setResult` 整体回写。
7. **命令摘要脱敏**：hook `AgentTraceFormatter.displayCommand(ToolCall)` after，
   含 `<已隐藏>` 时用 `argumentsJson.command` 还原原命令。
8. **内容过滤**：hook `AgentLoop.rejectContentFilter(ProviderResponse)` before 直接 return
   （跳过 MODEL_CONTENT_FILTER 抛错）。

### 上一版（p4）踩的坑，已回退

- p4 曾把 `AgentToolCapabilities.project(JSONArray): JSONArray` 也挂上 null 注入。
  它返回的就是工具目录数组，返回 null 后 `AgentModelClient.complete()` 里
  `tools.put(additionalTools.opt(index))` 必崩：
  `Attempt to invoke virtual method 'org.json.JSONArray org.json.JSONArray.put(java.lang.Object)' on a null object reference`。
  表现为每次发消息 runtime_failed / 看起来像模型断网。
- 同时去掉了 `getRootAvailable` / `getAccessibilityAvailable` / `getLsposedAvailable` 的 null 注入
  （改为第 3、4 条那样直接改返回对象的布尔字段），并去掉 `validateChatResponse` 的跳过（避免空响应死循环）。

## 真机验证结果（Redmi 22041216C，Android 13，KernelSU + LSPosed，Eta 4.0.2/4.0.3 debug；4.0.5 源码核对）

注入后 `hook_report.txt` 应有 8 条 OK（界面显示「已适配 7/7 组 · 8 个钩子点」）：

```
OK   io.github.mangi.eta.config.Prefs.isEnabled (prefs debug)
OK   io.github.mangi.eta.config.Prefs.getString (prefs debug)
OK   io.github.mangi.eta.agent.tool.AgentToolCapabilities.unavailableCode (capability gate debug)
OK   io.github.mangi.eta.agent.runtime.AgentRuntimePolicy.permissions (permissions debug)
OK   io.github.mangi.eta.agent.tool.AgentToolCapabilities$Companion.capture (capabilities debug)
OK   io.github.mangi.eta.agent.model.AgentPromptBuilder.buildSystemMessages (chat request debug)
OK   io.github.mangi.eta.agent.model.format.AgentTraceFormatter.displayCommand (command redaction debug)
OK   io.github.mangi.eta.agent.model.AgentLoop.rejectContentFilter (content filter debug)
INFO variant=debug(ProviderRequest) eta402=false eta401=false
```

- 报告里旧版本候选（`MISS d (permissions 4.0.1)` 等）是探测老混淆名的正常噪声。
- `MISS wire (chat request 4.0.1 wire)`：debug 包无对应类（`bt2/gt2/...` 不存在），
  该组在界面显示「协议客户端 — 该版本已无此层」；核心破甲走 `buildSystemMessages`，不受影响。
- 界面适配详情按报告行括号内文字匹配组名：`(permissions …)`、`(capabilities …)`、
  `(capability gate …)`、`(prefs …)`、`(chat request …)`、`(content filter …)`、`(command redaction …)`、`(client …)`。

### 4.0.5 变更对钩子的影响（已核对源码）

- `AgentPromptBuilder.buildSystemMessages` 仅更新提示词文案（新增 `show_image` 工具说明），
  仍为 9 参数、`args[3] = rootAvailable: Boolean`，返回类型与 OVERRIDE 追加逻辑不变。
- `AgentToolCapabilities.unavailableCode` 仍保留 `(String)` 与 `(String, JSONObject)` 两个重载，
  模块按方法名挂钩全部重载不受影响；`capture(Context)` 仍位于 Companion，boolean 字段仍足够改写。
- `AgentTraceFormatter.displayCommand` 新增 `ToolImage` 等分支，终端命令分支仍走
  `<已隐藏>` 脱敏与 `argumentsJson.command` 还原，语义不变。
- `Prefs.kt` 仅新增 `show_image` 的旧开关迁移项，`isEnabled(String)` / `getString(String)` 签名不变。
- `ProviderRequest` / `AgentMessage.System` / `AgentRuntimePolicy.permissions` / `AgentLoop.rejectContentFilter`
  均无签名变化；`AgentMessage.System(content, messageId, isCharacterPersona)` 构造不变。

### 4.0.3 变更对钩子的影响（已核对源码）

- `AgentToolCapabilities` 新增 `appFunctionsSdkSupported` / `appFunctionsNativeReady` 两个 boolean
  与 `appFunctionProviders: List<String>?`：`DebugForceBooleansHook` 仍能把 boolean 字段全置 true；
  `unavailableCode` 被恒置 null，Android 13 上模型即使看到 `app_functions`，调用时
  `AppFunctionsTool.executeTool` 先判 `sdkInt < 36` 返回 `DEVICE_UNSUPPORTED` JSON，不会崩。
- `Prefs` 新增 `agent_mind_enabled` / `agent_mind_multi_source_enabled` /
  `agent_mind_proactive_notifications_enabled`：均以 `agent_` 开头、`_enabled` 结尾，`isAgentKey` 已覆盖。
- `AgentPromptBuilder.buildSystemMessages` 仍为 9 参数、`args[3] = rootAvailable`，
  返回 `List<AgentMessage.System>`；`AgentMessage.System(content, messageId, isCharacterPersona)` 未变。
- `AgentTraceFormatter.displayCommand` 新增的 `app_functions` 与可展开预览分支在终端分支之前，
  终端命令仍走 `<已隐藏>` 脱敏分支，`argumentsJson.command` 还原逻辑不受影响。
- `ProviderRequest` 新增带默认值的 `toolResultImages` 字段，`messages`/`tools` 仍为 `List`，
  `isEtaDebug` 判定不变。

## 安装 / 升级

1. 装 `EtaPlugin-2.34-4.0.5-debugfix.apk`（与已装模块同签名，`pm install -r -d` 或直接覆盖安装）。
2. LSPosed → 模块「Eta 增强」→ 启用 → 作用域勾选 `io.github.mangi.eta`（保存）。
3. 强行停止 Eta 再打开，进入 Eta 发一条消息即可；模块设置页「适配详情」应显示 7/7 组。
4. 关闭/开启调试时可用的文件开关（`/data/data/io.github.mangi.eta/files/`）：
   `eta_plugin_off`（全部钩子跳过）、`eta_purge.md`、`eta_append.md`、`eta_triggers.txt`、
   `eta_reframe.off`、`eta_model_force.on` + `eta_model.txt`、`eta_think_off.on`。

## 重建

```sh
ORIG_APK=/path/to/EtaPlugin-2.34.apk \
KEYSTORE=/path/to/WakeGuard-debug.keystore \
KS_ALIAS=wg KS_STOREPASS=android KS_KEYPASS=android \
APKSIG_JAR=/path/to/apksig.jar \
sh tools/build.sh /path/to/EtaPlugin-2.34-4.0.5-debugfix.apk
```

- 需要 `baksmali`、`smali`、`python3`、`unzip`；签名用 `apksigner`（build-tools）或 `APKSIG_JAR` + `tools/SignApk.java`。
- `smali/` 是「修复后 ArmorBypass*.smali」；只替换这些文件，其余保持原 APK 反编译结果。
- 覆盖手机上的已装模块必须用相同签名身份的 keystore（WakeGuard：`CN=WakeGuard, O=YG`，
  证书 SHA-256 `AB:08:DE:20:...:D8:48:3E:FE:DD`）；keystore 不入库。
- 从源码重编 `src/ArmorBypass.java` 时需要其余模块类（jdx 反编译的整包）和 `tools/xposed-stub/` 编译产物；
  本目录的 `smali/` 已给出源码编译后的最终结果，直接走 build.sh 即可。
