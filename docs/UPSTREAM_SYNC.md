# 上游同步：本地预检 + 云端构建

这套机制的目标是让「上游有更新」这件事变成两步，且两步都能一句话完成。

## 为什么需要本地预检

云端构建能回答「编译通过吗」，但回答不了「为什么失败」。一次 push 到看到失败结论
要几分钟，而绝大多数失败的根因很简单：上游动了一个被 Android 13 补丁覆盖的文件。

本地预检几秒内给出四类判断，不需要 JDK、Android SDK 或 Gradle：

| 检查项 | 回答的问题 | 失败后果 |
|---|---|---|
| 差异规模 | 上游新增多少提交、动了哪些文件 | — |
| 冲突风险 | 上游改的文件是否与补丁覆盖的文件重合 | 构建时补丁打不上 |
| 漏门风险 | 上游新代码是否用了 API 34 符号却无版本门 | Lint 报 NewApi，或 Android 13 上崩溃 |
| 构建常量 | 上游是否抬高 minSdk / eta_api / versionCode，重放脚本的结构前提是否还在 | 重放脚本报错退出，构建失败 |
| 补丁试应用 | 在临时工作树里真跑一次 `git apply --check --3way` | 精确列出冲突文件 |

## 日常流程（无风险时）

```powershell
# 1. 本地预检
python scripts\preflight-upstream.py

# 输出「未发现风险」时，直接去 GitHub 点 Sync fork
# 推送后 Actions 的 Eta Build (Android 13) 自动开跑并发布到 Release
```

## 有风险时的流程

预检退出码为 1 时会列出具体文件和原因（含补丁冲突、漏门调用、重放前提缺失、无法验证补丁应用），按下面顺序处理；退出码为 2 表示 fetch、remote 或引用不可用，不能把旧缓存结果当作最新结论。默认命令会先 fetch，如需明确使用缓存版本才传 `--no-fetch`：

```powershell
# 1. 本地合并上游（fork 只新增文件，这一步通常本身无冲突）
git fetch upstream
git merge upstream/main

# 2. 在合并结果上应用 Android 13 版本门补丁（冲突在这一步暴露）
bash scripts/apply-android13-patch.sh patches/android13-support.patch
#    若列出冲突文件：保留上游新逻辑，同时给新增的 API 34 调用补版本门
#    三种写法（详见脚本提示）：
#      a) 包一层 @ChecksSdkIntAtLeast(api = UPSIDE_DOWN_CAKE) 的 isSupported()
#      b) if (Build.VERSION.SDK_INT < 34) 提前返回降级结果
#      c) 双路径：>=34 走新 API，else 走 @Suppress("DEPRECATION") 旧 API
#    解完：git add -- <冲突文件>

# 3. 重放构建常量并重建 native 归档
python scripts\replay-android13.py .
python scripts\pack_native.py .

# 4. 以上游最新代码为新基线重建补丁，收窄后续冲突面
python scripts\regenerate-a13-patch.py

# 5. 只提交补丁文件；适配后的源码 / gradle / 归档仅用于本地生成，全部丢弃，
#    保持仓库对上游「只新增文件」，Sync fork 才能一直干净。
#    git apply --3way 与 git add 会把适配结果写进暂存区，必须先取消暂存，
#    否则 commit 会把 32 个源码文件一起提交。
git reset -q -- .
git add patches/android13-support.patch
git commit -m "chore(sync): 合并上游并更新 Android 13 适配"
git reset --hard HEAD

# 6. 重跑预检，确认风险清零
python scripts\preflight-upstream.py

# 7. 推送，Actions 自动按新补丁构建并发布
git push origin main
```

## 云端构建做了什么

`.github/workflows/eta-a13-build.yml` 在每次 push 到 main 或手动触发时运行：

1. 检出 main（上游最新 + 本仓库新增文件）
2. `apply-android13` 复合 action：打补丁、压回 minSdk 33 / eta_api 33、重建归档、校验
3. `setup-build-a13` 复合 action：从项目配置推导 JDK / SDK platform / NDK 并安装
4. Lint（唯一质量门，`NewApi` 会拦住漏门的 API 34 调用）
5. 构建 Debug APK
6. `verify-apk.sh` 拆 APK 校验 minSdk=33、包名、原生库
7. `check-version-monotonic.py` 拦截 versionCode 回退
8. 发布到固定 Release：`android13-latest`，资产名 `Eta<版本>-android13-debug.apk` + 固定别名

## 为什么不修改上游已有文件

本仓库对 main 只做「新增文件」，不改任何上游已有的文件。这样 `Sync fork` 永远能
快进合并，不会出现 "Unable to sync fork: merge conflicts"。

代价是上游自带的 `android-release.yml` 在 fork 里必然失败（它依赖仓库没有的签名
Secrets），已在仓库设置里手动禁用。`pr-check.yml` 同理。

## 无法自动兜住的情况

- **上游改了 `applicationId`**：`verify-apk.sh` 会拦下并报「包名不符」，但这个改动
  是否可接受只能人工判断——它会让产物变成另一个应用，无法覆盖原版。
- **上游把某个 API 34 调用挪到新位置，而补丁上下文也变了**：三方合并可能「成功」
  但漏改。Lint 能拦住大部分，但 `@Suppress("NewApi")` 包裹的调用它不查，只能靠
  真机验证对应功能。预检的「漏门风险」检查专门针对这类情况。