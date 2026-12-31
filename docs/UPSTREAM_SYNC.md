# 上游同步与本地构建（Android 13）

这套机制把「上游有更新」变成一套固定本地流程：预检 → 合并 → 应用版本门补丁 → 重放构建常量
→ 本地 lint / assembleDebug → 校验 APK → 重建补丁基线。全程不依赖 GitHub Actions，
APK 全部在本地产出。

> **当前适配基线**：Eta `v4.0.5`（versionCode `2026123101`，上游 `fbeb93f0`）。
> 本补丁、脚本与模块适配仅对该版本验证；上游更新后必须按本文流程重新同步适配，不保证直接兼容。

## 本地环境

- JDK 25（`JAVA_HOME` 指向 Temurin 25）
- Android SDK：`D:\Program Files\Android\Sdk`
  - platform `android-37.2`、build-tools `37.0.0` / `36.0.0`、NDK `30.0.16248370`、platform-tools `37.0.4`
- 用户环境变量：`ANDROID_HOME`、`ANDROID_SDK_ROOT`、`GRADLE_USER_HOME=D:\Program Files\Android\gradle-home`
- Gradle 依赖镜像：`D:\Program Files\Android\gradle-home\init.d\mirrors.gradle`（google / mavenCentral / pluginPortal → 阿里云）
- Gradle 发行包：Gradle 9.9.3，wrapper 已预置在 `gradle-home\wrapper\dists`

## 为什么需要本地预检

完整构建能回答「编译通过吗」，但回答不了「为什么」——一次完整的 lint + assembleDebug 要十几分钟，
而失败的根因往往只是上游动了一个被 Android 13 补丁覆盖的文件。

本地预检几秒内给出五类判断，不需要 JDK、Android SDK 或 Gradle：

| 检查项 | 回答的问题 | 失败后果 |
|---|---|---|
| 差异规模 | 上游新增多少提交、动了哪些文件 | — |
| 冲突风险 | 上游改的文件是否与补丁覆盖的文件重合 | 构建时补丁打不上 |
| 漏门风险 | 上游新代码是否用了 API 34+ 符号却无版本门（`SDK_INT >= 34` 及更高阈值均视为有效门） | Lint 报 NewApi，或 Android 13 上崩溃 |
| 构建常量 | 上游是否抬高 minSdk / eta_api / versionCode（4.0.3 起 versionCode/versionName 在 `version.properties`），重放脚本的结构前提是否还在 | 重放脚本报错退出，构建失败 |
| 补丁试应用 | 在临时工作树里真跑一次 `git apply --check --3way` | 精确列出冲突文件 |

## 日常本地构建流程（上游无更新，或已合并好）

以下命令都在仓库根目录执行。Windows 的 PowerShell 里 `bash` 不在 PATH 时，用完整路径调用 Git Bash。

```powershell
# 1. 把 Android 13 补丁压到工作区（改动只在工作区，不提交）
& 'D:\Program Files\Git\bin\bash.exe' scripts/apply-android13-patch.sh patches/android13-support.patch

# 2. 重放构建常量（minSdk 33、移除 debug 的 .debug 包名后缀、占位符、-Xmx3g、eta_api=33）
python scripts\replay-android13.py .
python scripts\pack_native.py .

# 3. Lint（NewApi 是唯一质量门：任何漏门的 API 34 调用都会在这里报错）
.\gradlew.bat :app:lintDebug

# 4. 构建 Debug APK
.\gradlew.bat :app:assembleDebug
#    产物：app\build\outputs\apk\debug\Eta-v<上游版本>-debug.apk

# 5. 拆 APK 校验 minSdk=33、包名、原生库
& 'D:\Program Files\Git\bin\bash.exe' scripts/verify-apk.sh `
  app/build/outputs/apk/debug/Eta-v4.0.5-debug.apk 33 io.github.mangi.eta

# 6. 构建完成后丢弃构建期适配改动，保持工作区对上游「只新增文件」，Sync fork 才能一直干净
git checkout HEAD -- app scripts/build-terminal-native.sh
```

说明：

- 本地构建使用 `C:\Users\eCAN\.android\debug.keystore` 签名，同一台机器签名固定，后续本地包可直接覆盖安装。
- 若要保留适配后的工作区不还原，可跳过第 6 步，但提交前必须还原，避免把 30 多个上游源码改动带进 main。
- 第 6 步不会删除 `app\build\` 下的 APK，只还原受版本控制的源文件。

## 上游有更新时的完整流程

```powershell
# 1. 本地预检（默认会先 fetch upstream；--no-fetch 使用缓存引用）
python scripts\preflight-upstream.py

# 2. 无风险时合并上游（fork 只新增文件，这一步通常本身无冲突）
git fetch upstream
git merge upstream/main

# 3. 在合并结果上应用 Android 13 版本门补丁（冲突在这一步暴露）
& 'D:\Program Files\Git\bin\bash.exe' scripts\apply-android13-patch.sh patches/android13-support.patch
```

预检退出码为 1 时会列出具体文件和原因（含补丁冲突、漏门调用、重放前提缺失、无法验证补丁应用）。
如果第 3 步列出冲突文件，保留上游新逻辑，同时给新增的 API 34 调用补版本门，三种写法（详见脚本提示）：

- a) 包一层 `@ChecksSdkIntAtLeast(api = UPSIDE_DOWN_CAKE)` 的 `isSupported()`
- b) `if (Build.VERSION.SDK_INT < 34)` 提前返回降级结果
- c) 双路径：`>=34` 走新 API，`else` 走 `@Suppress("DEPRECATION")` 旧 API

解完冲突后 `git add -- <冲突文件>`，继续：

```powershell
# 4. 重放构建常量并重建 native 归档
python scripts\replay-android13.py .
python scripts\pack_native.py .

# 5. 以上游最新代码为新基线重建补丁，收窄后续冲突面
python scripts\regenerate-a13-patch.py

# 6. 只保留补丁与脚本/文档改动；适配后的源码 / gradle / 归档全部丢弃。
#    git apply --3way 与 git add 会把适配结果写进暂存区，必须先取消暂存。
git reset -q -- .
git checkout HEAD -- app scripts/build-terminal-native.sh
git add patches/android13-support.patch scripts docs README.md README_EN.md
git commit -m "chore(sync): 合并上游并更新 Android 13 适配"

# 7. 重跑预检，确认风险清零
python scripts\preflight-upstream.py

# 8. 按「日常本地构建流程」应用补丁、lint、assembleDebug、verify-apk.sh 并安装验证
```

> 预检退出码 2 表示 fetch / remote / 引用不可用，不能把旧缓存结果当作最新结论；用 `--no-fetch`
> 才会明确使用本地缓存的 `upstream/main`。

## 本地构建做了什么

1. `apply-android13-patch.sh`：把 `patches/android13-support.patch` 三方合并进工作区，
   补齐 31 个文件的 API 34 运行时版本门（冲突时保留标记并失败，不产出坏包）。
2. `replay-android13.py`：
   - `app/build.gradle.kts`：`minSdk = 33`、移除上游 4.0.3 的 debug `.debug` 包名后缀、
     注入 Manifest 权限占位符、单元测试 JVM `-Xmx3g`；
   - `scripts/build-terminal-native.sh`：`eta_api=33`。
3. `pack_native.py`：按 `scripts/build-terminal-native.sh` 的内嵌清单重建
   `app/src/main/assets/native-sources/eta-native-build.tgz`（LF 归一化）。
4. `:app:lintDebug`：唯一质量门，`NewApi` 会拦住漏门的 API 34 调用。
5. `:app:assembleDebug`：产出 `Eta-v<版本>-debug.apk`。
6. `verify-apk.sh`：拆 APK 校验 `minSdkVersion=33`、包名 `io.github.mangi.eta`、原生库 `arm64-v8a`。

## 包名与签名的固定规则

- 上游 4.0.3 起 debug 默认 `applicationIdSuffix = ".debug"`；`replay-android13.py` 会移除，
  让 Debug 与 Release 共用 `io.github.mangi.eta`。这是刻意行为：否则无法覆盖安装原版，
  LSPosed 模块作用域与 `/data/data/io.github.mangi.eta/files` 路径也会对不上。
- 本地 debug 签名来自 `C:\Users\eCAN\.android\debug.keystore`；该文件不删除则签名永久一致。
- 若提供 `ETA_RELEASE_STORE_FILE` / `ETA_RELEASE_STORE_PASSWORD` / `ETA_RELEASE_KEY_ALIAS` /
  `ETA_RELEASE_KEY_PASSWORD`（环境变量或根目录 `local.properties`），上游 4.0.3 会让 debug 复用
  这套固定签名，可用于切换成自己的长期签名（首次切换需覆盖安装旧包，必要时先卸载）。

## 为什么不修改上游已有文件

本仓库对 main 只做「新增文件」（补丁、脚本、文档、模块目录），以及对 README / README_EN
顶部 fork 说明的少量改动；不改任何上游源码与构建文件。这样 `Sync fork` 永远能快进合并，
不会出现 "Unable to sync fork: merge conflicts"。

## 无法自动兜住的情况

- **上游改了 `applicationId`**：`verify-apk.sh` 会拦下并报「包名不符」，但改动是否可接受只能人工判断。
- **上游把某个 API 34 调用挪到新位置，而补丁上下文也变了**：三方合并可能「成功」但漏改；
  Lint 能拦住大部分，`@Suppress("NewApi")` 包裹的调用它不查，只能靠真机验证对应功能。
  预检的「漏门风险」专门针对这类情况。
