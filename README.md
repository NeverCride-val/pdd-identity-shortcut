# 拼多多身份码 · 一键快捷入口

> 一个零权限、无界面、单次点击即可直达拼多多「取快递 / 身份码」页面的 Android 小工具。
> A zero-permission, no-UI Android shortcut that opens Pinduoduo's parcel identity-code page in one tap.

![platform](https://img.shields.io/badge/Android-5.0%2B-3DDC84?logo=android&logoColor=white)
![license](https://img.shields.io/badge/license-MIT-blue)
![size](https://img.shields.io/badge/APK-46%20KB-brightgreen)
![permissions](https://img.shields.io/badge/permissions-none-success)

---

## 项目定位

去驿站取件时，打开拼多多 → 找到「取快递」→ 切到「身份码」，通常要点三四下。
本项目把这一步压缩成**一次点击**：桌面点图标，直接落到拼多多取快递页（含身份码入口）。

它不替代拼多多，也不与拼多多存在任何隶属关系；本质是一个**深链跳板**——
把 `pinduoduo://` 协议交给系统路由，由拼多多自己去打开对应页面。

设计上刻意做了减法：

- **没有界面**：Activity 使用系统透明主题，全程不绘制任何内容，不会闪白屏，也不会在「最近任务」里留下卡片。
- **没有权限**：清单中不申请任何权限，没有网络能力，没有 Service / 广播 / 定时任务。
- **没有数据**：不读取、不存储、不上传任何内容，退出后任务栈一并移除。

## 核心功能

| 功能 | 说明 |
| --- | --- |
| 一键直达 | 点击桌面图标，直接打开拼多多取快递 / 身份码页面 |
| 冷启动预热 | 先拉起拼多多主界面预热进程，再发深链，解决冷启动时拼多多只落首页的问题 |
| 多次补发 | 深链在 0ms / 1.2s / 2s 各发一次，适应不同机型的启动耗时 |
| 三级降级 | 主深链 → 简化深链 → 启动拼多多主界面，逐级兜底 |
| 无界面启动 | 透明主题，不绘制任何 UI，无闪屏 |
| 无后台残留 | `finishAndRemoveTask()` + `excludeFromRecents` + `noHistory` |
| 未安装提示 | 检测不到拼多多时弹出 Toast 提示，不崩溃 |
| 零权限 | 不申请任何权限，无网络请求 |

### 为什么需要「预热 + 补发」

实测发现拼多多对深链的处理分两种情况：

- **拼多多已在后台/前台**：直接发 `pinduoduo://com.xunmeng.pinduoduo/mdkd/package` 就能路由到取快递页。
- **拼多多处于冷启动（进程未运行）**：单独发深链时，拼多多会忽略路径直接落到**首页**。

因此 App 采用「先拉起拼多多主界面预热进程 → 再发深链」的顺序，并在 1.2s、2s 各补发一次，
覆盖不同性能机型的启动耗时。全部完成后再 `finishAndRemoveTask()` 退出，避免过早结束把启动请求一起取消。

## 适用场景

- 经常去驿站 / 快递柜取件，需要频繁出示拼多多身份码
- 希望把「取件码」固化到桌面，减少在应用内逐层点击
- 老人机 / 简易桌面场景：桌面一个大图标，点一下就能出码
- 作为 Android 深链跳转、进程预热与「无界面 Activity」的最小示例学习参考

## 安装与使用

### 方式一：下载安装

1. 打开本仓库的 [Releases](../../releases) 页面，下载最新的 `*.apk`
2. 在手机上点击安装；首次安装需允许「未知来源 / 安装未知应用」
3. 安装完成后，桌面会出现橙色「码」图标，**点一下**即可

> 安装包为自签名，未上架任何应用商店。若提示「签名冲突」，请先卸载旧版本再安装。

### 方式二：自行构建

见下方「从源码构建」。

## 示例与说明

应用本身没有自己的界面，点图标后看到的就是拼多多自己的页面。

| 图标 | 跳转流程 |
| --- | --- |
| ![icon](docs/icon.png) | 点击图标 → 预热拼多多 → 发深链 → 系统路由 → 取快递 / 身份码页 |

跳转流程示意：

```
桌面点击图标
      │
      ▼
MainActivity（透明主题，无可见界面）
      │  onCreate
      ├─► ① startActivity(拼多多主界面)      预热进程
      ├─► ② sendDeepLink()                   立即发深链
      │
      ├─ 1200ms 后 ─► sendDeepLink()         补发（冷启动已就绪）
      ├─ 2000ms 后 ─► sendDeepLink()         再补发
      └─ 2800ms 后 ─► finishAndRemoveTask()  结束自己
                             │
                             ▼
                拼多多「取快递 / 身份码」页
```

核心逻辑（等价 Kotlin 描述）：

```kotlin
val pddLaunch = packageManager.getLaunchIntentForPackage("com.xunmeng.pinduoduo")
if (pddLaunch == null) {
    Toast.makeText(this, "未检测到拼多多，请先安装并启用拼多多", Toast.LENGTH_LONG).show()
    finishAndRemoveTask()
    return
}

// ① 预热：冷启动时先把拼多多进程拉起来
startActivity(pddLaunch.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
// ② 立即发深链（热启动时这一发就能命中）
sendDeepLink()

// ③ 补发两次，覆盖冷启动耗时
handler.postDelayed(::sendDeepLink, 1200)
handler.postDelayed(::sendDeepLink, 2000)
// ④ 延迟退出，避免取消刚发起的启动
handler.postDelayed(::finishAndRemoveTask, 2800)

fun sendDeepLink() {
    listOf(
        "pinduoduo://com.xunmeng.pinduoduo/mdkd/package",
        "pinduoduo://com.xunmeng.pinduoduo/",
        "pinduoduo://"
    ).forEach { url ->
        try {
            startActivity(
                Intent(Intent.ACTION_VIEW, Uri.parse(url))
                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            )
            return
        } catch (_: Exception) {
            // 换下一个深链
        }
    }
}
```

## 技术参数

| 项目 | 值 |
| --- | --- |
| 应用名 | 拼多多身份码 |
| 包名 | `com.example.pddidentity` |
| 版本 | 1.5（versionCode 6） |
| 最低系统 | Android 5.0（API 21） |
| 目标 SDK | 33 |
| 权限 | 无 |
| 体积 | 约 46 KB |
| 语言 | smali（无 Gradle、无 Android Studio 依赖） |

## 目录结构

```
.
├── AndroidManifest.xml          # 清单：透明主题 Activity、包可见性、图标
├── build.sh                     # 一键构建脚本（smali + aapt2 + apksigner）
├── docs/
│   └── icon.png                 # README 展示用图标
├── res/
│   ├── drawable-xxxhdpi/
│   │   └── ic_launcher_fg.png   # 自适应图标前景
│   ├── mipmap-anydpi-v26/
│   │   └── ic_launcher.xml      # 自适应图标声明（API 26+）
│   ├── mipmap-{m,h,xh,xxh,xxxh}dpi/
│   │   └── ic_launcher.png      # 传统图标（API < 26）
│   └── values/
│       ├── colors.xml           # 图标背景色
│       └── strings.xml          # 应用名
├── smali/
│   └── com/example/pddidentity/
│       ├── MainActivity.smali   # 跳转逻辑：预热、深链、延迟退出
│       ├── MainActivity$1.smali # 延迟补发深链的 Runnable
│       └── MainActivity$2.smali # 延迟结束 Activity 的 Runnable
├── tools/
│   └── make_icon.py             # 图标生成脚本（PIL）
├── LICENSE
└── README.md
```

## 从源码构建

无需 Gradle，直接用 smali + aapt2 手工打包，便于在手机端（如 Termux / proot Linux）构建。

**依赖**：`smali`、`aapt2`、`zipalign`、`apksigner`、`zip`、`java`

```bash
KEYSTORE=/path/to/your.keystore KS_PASS=yourpass ./build.sh
# 产物：build/app-release.apk
```

构建流程：`smali → classes.dex`、`aapt2 compile/link` 资源与清单、合并 dex、
`zipalign` 对齐、`apksigner` 签名并校验。

如需重新生成图标：

```bash
python3 tools/make_icon.py   # 依赖 Pillow
```

## 隐私与安全

- 不申请任何 Android 权限（清单中无 `uses-permission`）
- 无 `INTERNET` 权限，代码中没有任何网络请求
- 不读写存储、不读取短信 / 通知 / 剪贴板
- 不包含第三方统计、广告或追踪 SDK
- 退出即移除任务栈，不在「最近任务」留痕

## 已知限制

- 依赖拼多多自身注册的 `pinduoduo://` 协议；若拼多多改协议或移除页面，跳转会降级到拼多多主界面
- 冷启动路径依赖固定延时（1.2s / 2s），极慢机型上仍可能只到首页
- 应用分身 / 多开环境下可能打开主应用而非分身
- 拼多多未登录时会落在登录页，这是拼多多自身的行为
- 目标 SDK 为 33；如需上架应用商店，需要自行提升并调整合规配置

## 贡献方式

欢迎提交 Issue 与 Pull Request。提交前请：

1. 保持项目的三条底线：**零权限、无界面、不联网**
2. 本地用 `./build.sh` 构建通过，并在真机上验证跳转正常
3. 修改行为时，在 PR 描述中说明原因与验证方式
4. 不要提交签名文件、构建产物或与项目无关的二进制文件

## 背景说明

本项目源自对某快递取件码应用实现方式的分析：其「一键打开拼多多身份码」功能，
是通过拼接 `pinduoduo://` 深链并交给系统路由实现的。本项目为**独立重新实现**，
不含任何第三方应用的代码或资源，仅复用了公开的协议格式与思路。

## 免责声明

- 本项目为个人自用工具，**与拼多多（上海寻梦信息技术有限公司）无任何关联**
- 「拼多多」等商标归其权利人所有，本项目仅作技术描述之用
- 请遵守拼多多的用户协议与相关法律法规，不要用于自动化刷取、绕过验证等用途
- 使用本工具产生的任何后果由使用者自行承担

## 许可证

本项目采用 [MIT License](LICENSE) 发布。
