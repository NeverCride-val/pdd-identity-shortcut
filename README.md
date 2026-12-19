# 拼多多身份码 · 一键快捷入口

> 一个零权限、无界面、单次点击即可直达拼多多「身份码」页面的 Android 小工具。
> A zero-permission, no-UI Android shortcut that opens Pinduoduo's parcel identity-code page in one tap.

![platform](https://img.shields.io/badge/Android-5.0%2B-3DDC84?logo=android&logoColor=white)
![license](https://img.shields.io/badge/license-MIT-blue)
![size](https://img.shields.io/badge/APK-46%20KB-brightgreen)
![permissions](https://img.shields.io/badge/permissions-none-success)

---

## 项目定位

去驿站取件时，打开拼多多 → 找到「取快递」→ 切到「身份码」，通常要点三四下。
本项目把这一步压缩成**一次点击**：桌面点图标，直接落到拼多多身份码页面。

它不替代拼多多，也不与拼多多存在任何隶属关系；本质是一个**深链跳板**——
把 `pinduoduo://` 协议交给系统路由，由拼多多自己去打开对应页面。

设计上刻意做了减法：

- **没有界面**：Activity 使用系统 `Theme.NoDisplay`，全程不绘制窗口，不会闪白屏，也不会在「最近任务」里留下卡片。
- **没有权限**：清单中不申请任何权限，没有网络能力，没有 Service / 广播 / 定时任务。
- **没有数据**：不读取、不存储、不上传任何内容，退出后任务栈一并移除。

## 核心功能

| 功能 | 说明 |
| --- | --- |
| 一键直达 | 点击桌面图标，直接打开拼多多「身份码」页面 |
| 三级降级 | 主深链 → 简化深链 → 启动拼多多主界面，逐级兜底 |
| 无界面启动 | `Theme.NoDisplay`，不绘制任何 UI，无闪屏 |
| 无后台残留 | `finishAndRemoveTask()` + `excludeFromRecents` + `noHistory` |
| 未安装提示 | 检测不到拼多多时弹出 Toast 提示，不崩溃 |
| 零权限 | 不申请任何权限，无网络请求 |

降级顺序（全部包在 `try/catch` 中，失败自动尝试下一项）：

1. `pinduoduo://com.xunmeng.pinduoduo/mdkd/package` —— 直达身份码页
2. `pinduoduo://com.xunmeng.pinduoduo/`
3. `pinduoduo://`
4. 以上全部失败 → `getLaunchIntentForPackage("com.xunmeng.pinduoduo")` 打开拼多多主界面
5. 仍未找到拼多多 → Toast 提示「未检测到拼多多，请先安装并启用拼多多」

## 适用场景

- 经常去驿站 / 快递柜取件，需要频繁出示拼多多身份码
- 希望把「取件码」固化到桌面，减少在应用内逐层点击
- 老人机 / 简易桌面场景：桌面一个大图标，点一下就能出码
- 作为 Android 深链跳转与「无界面 Activity」的最小示例学习参考

## 安装与使用

### 方式一：下载安装

1. 打开本仓库的 [Releases](../../releases) 页面，下载最新的 `*.apk`
2. 在手机上点击安装；首次安装需允许「未知来源 / 安装未知应用」
3. 安装完成后，桌面会出现橙色「码」图标，**点一下**即可

> 安装包为自签名，未上架任何应用商店。若提示「签名冲突」，请先卸载旧版本再安装。

### 方式二：自行构建

见下方「从源码构建」。

## 示例与说明

应用本身没有任何界面，因此不存在「应用截图」——点图标后看到的就是拼多多自己的页面。

| 图标 | 跳转流程 |
| --- | --- |
| ![icon](docs/icon.png) | 点击图标 → 构造 VIEW Intent → 系统路由 → 拼多多身份码页 |

跳转流程示意：

```
桌面点击图标
      │
      ▼
MainActivity（Theme.NoDisplay，无窗口）
      │  onCreate
      ▼
Intent(ACTION_VIEW, pinduoduo://com.xunmeng.pinduoduo/mdkd/package)
      │  startActivity + finishAndRemoveTask
      ▼
系统路由到拼多多 ──► 身份码页（一次点击到位）
      │
      └─ 失败 → 依次尝试简化深链 → 拼多多主界面 → Toast 提示
```

核心逻辑（等价 Kotlin 描述）：

```kotlin
val deepLinks = listOf(
    "pinduoduo://com.xunmeng.pinduoduo/mdkd/package",
    "pinduoduo://com.xunmeng.pinduoduo/",
    "pinduoduo://"
)

for (url in deepLinks) {
    try {
        startActivity(
            Intent(Intent.ACTION_VIEW, Uri.parse(url))
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        )
        finishAndRemoveTask()
        return
    } catch (e: Exception) {
        // 换下一个深链
    }
}
// 全部失败：打开拼多多主界面，或提示未安装
```

## 技术参数

| 项目 | 值 |
| --- | --- |
| 应用名 | 拼多多身份码 |
| 包名 | `com.example.pddidentity` |
| 版本 | 1.4（versionCode 5） |
| 最低系统 | Android 5.0（API 21） |
| 目标 SDK | 33 |
| 权限 | 无 |
| 体积 | 约 46 KB |
| 语言 | smali（无 Gradle、无 Android Studio 依赖） |

## 目录结构

```
.
├── AndroidManifest.xml          # 清单：无界面 Activity、包可见性、图标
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
│       └── MainActivity.smali   # 全部业务逻辑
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
