<p align="center">
  <img src="assets/app-icon.png" width="128" height="128" alt="Layby app icon">
</p>

<h1 align="center">Layby</h1>

<p align="center"><a href="README.md">English</a> | 简体中文</p>

<p align="center">给待会还会用到的文件，一个随手可取的地方。</p>

Layby 是一个基于 Swift 和 SwiftUI / AppKit 编写的 macOS 文件暂存工具。把文件拖进浮动停放区，松开鼠标，找到目标窗口后再拖出去。也可以从不同文件夹收集文件，最后一起拖走。

<p align="center">
  <img src="assets/demo_0.gif" alt="Layby 演示">
</p>

## 功能

- **随手呼出**：拖拽文件时摇晃鼠标、按住修饰键，或拖到刘海区域；也支持全局快捷键和菜单栏入口。
- **集中暂存**：接收文件、文件夹，以及来源应用通过 File Promise 提供的文件。可以拖动整个堆叠，也可以展开后选择部分文件拖出。
- **查看和选择**：在缩略图网格与文件列表之间切换，支持多选、键盘导航、复制和在 Finder 中显示。把文件拖到 Finder 时会按文件名排好序落地，不再堆叠在一起。
- **浏览文件夹**：双击进入文件夹，逐层返回，直接预览、复制或拖出其中的文件。
- **快速查看**：选中文件后按空格，使用 macOS 原生 Quick Look 预览。
- **收起、停靠与贴边**：停放区可以收成迷你胶囊，收起后仍能接收文件；拖到任意屏幕顶部中央可吸附固定；也可以贴到屏幕左右边缘，收成一个纤细的贴边小标签，点击或拖出即可恢复。
- **快捷操作与文件服务**：用应用打开、在 Finder 中显示、快速查看、隔空投送、邮件、信息、备忘录、提醒事项，以及复制/粘贴到剪贴板，均一键可达；此外还能通过已安装应用提供的完整 macOS Services 目录处理文件。可用项目取决于本机安装的应用与系统权限。
- **开机自启动**：可在设置中开启登录时自动启动 Layby，如需系统授权会引导你完成相应设置。
- **多语言**：跟随系统语言，也可以在设置中切换，即时生效。

## 安装

需要 **macOS 15.6 或更新版本**。

### Homebrew 安装

通过 Layby 的 Homebrew tap 安装：

```sh
brew trust gonnabeafreeman/layby && \
brew tap gonnabeafreeman/layby && \
brew install --cask gonnabeafreeman/layby/layby
```

安装完成后，你可以在「应用程序」文件夹里找到它。

### 手动安装

前往 [GitHub Releases](https://github.com/gonnabeafreeman/Layby/releases) 下载对应版本的预构建应用压缩包或 `.dmg` 文件，无需从源码编译。请选择发布附件中的应用文件，不要下载 GitHub 自动生成的 `Source code` 源码压缩包。

- **应用压缩包**：解压后，将 `Layby.app` 拖入「应用程序」文件夹。
- **DMG**：双击打开 `.dmg`，将其中的 `Layby.app` 拖入「应用程序」文件夹，复制完成后推出磁盘映像。

### 首次打开：允许未经认证的应用

Release 中的预构建应用**未使用 Apple Developer ID 证书签名，也未经过 Apple 公证**，因此首次打开时，macOS 可能提示无法验证开发者或 Apple 无法检查此应用是否包含恶意软件。确认应用来自本项目的 Releases 页面后，按以下步骤打开：

1. 在「应用程序」中双击 `Layby.app`。
2. 出现无法验证开发者或未经认证的提示时，点击**「取消」**（部分 macOS 版本显示为「完成」），不要选择「移到废纸篓」。
3. 打开 ** → 系统设置 → 隐私与安全性**，向下滚动到「安全性」区域。
4. 找到 Layby 被阻止打开的提示，点击**「仍要打开」**。
5. 如有要求，使用密码或 Touch ID 验证，并在再次弹出的确认窗口中点击**「打开」**。

完成后，macOS 会记住该应用的例外许可，之后可以正常双击打开。如果没有看到「仍要打开」，先再次尝试打开 `Layby.app`，再回到「隐私与安全性」查看。

操作说明参考 [Apple 官方指南](https://support.apple.com/zh-cn/102445)。

## 使用

1. 在 Finder 或其他应用中开始拖拽文件，摇晃鼠标，或按住 **Shift** 呼出停放区。
2. 把文件放进去，再切换到目标文件夹或应用。
3. 拖动文件堆叠，一次取出全部文件；点击底部文件数量按钮，可以展开网格或列表，挑选需要的文件。

默认全局快捷键是 **⌃⌥空格**（Control + Option + Space）。呼出方式、修饰键、快捷键和摇晃灵敏度均可在设置中调整。没有刘海的显示器，可以启用「无刘海时使用屏幕顶部中央」。

单击顶部横条可收起或展开，拖动横条可移动窗口。把窗口拖到任意屏幕顶部中央附近后松手即可固定（有刘海时位于刘海下方，否则位于菜单栏下方）；需要移走时，按住横条继续向外拖离。

### 键盘与鼠标操作

以下文件操作用于展开后的网格或列表。

| 操作                | 效果                                                 |
| ------------------- | ---------------------------------------------------- |
| ⌘ 单击 / Shift 单击 | 切换选中 / 连续范围选择                              |
| 方向键              | 移动选择                                             |
| ⌘A                  | 全选当前层已就绪的文件                               |
| ⌘C                  | 复制选中文件，可在 Finder 中粘贴                     |
| 空格                | 打开或关闭快速查看                                   |
| 双击文件夹          | 浏览文件夹内容                                       |
| Delete              | 从停放区移除选中项，不删除原文件；浏览文件夹时不生效 |
| Esc                 | 优先关闭快速查看，否则关闭并清空停放区               |
| ⌘W                  | 关闭并清空停放区                                     |

### 文件会怎样处理？

普通文件保留在原位置，Layby 保存的是文件引用。默认拖出使用复制操作，成功拖出后条目仍会留在停放区，方便再次使用。若要移动原文件，按住 **⌘⇧ Command + Shift** 开始将文件拖到 Finder 文件夹；可在设置的「拖出文件到 Finder」中更换快捷键，也可以把默认操作改为「移动」，此时按住快捷键则改为复制。移动只在拖到 Finder（包括桌面）时生效：默认移动时，拖到其他应用始终复制，拖到其他磁盘可能仍会复制，临时副本始终复制；按住快捷键移动时，其他应用不接受拖入。只有目标执行移动且原路径文件确实离开后，Layby 才移除对应条目；Layby 不会自行删除原文件；Finder 等待你处理同名文件或仍在复制时，条目会一直保留。取消或失败会保留条目。移动后停放区里没有其他项目时，窗口会自动关闭。来源应用通过 File Promise 生成的临时副本不支持移动其原件。

**关闭停放区会清空全部条目，下次打开为空。** 收起为胶囊则会保留内容、选择和当前浏览位置。停放区内容不会在重启应用后恢复。

来源应用通过 File Promise 传入的文件会先保存为临时副本，相关操作结束后清理。已交给文件服务的临时副本会保留到本次应用退出，以便外部应用异步读取。移除条目或清空停放区不会删除用户的原文件。

目前接收的是文件和文件夹，不支持直接暂存纯文本或网页链接。

### 拖拽呼出没有反应？

在 Layby 设置中检查对应呼出方式是否启用。如果在其他应用中摇晃文件没有反应，可以前往「系统设置 → 隐私与安全性 → 辅助功能」允许 Layby，再回到设置中重新检查。全局快捷键和手动投放仍可使用。

设置中的应用排除列表按 Bundle ID 匹配，仅关闭指定应用中的摇晃和修饰键呼出。

## 从源码构建

项目不依赖第三方库。应用由 Xcode 工程构建，`Package.swift` 用于运行测试。

### Xcode

使用支持 macOS 27 SDK 的 Xcode，打开工程：

```sh
open Layby.xcodeproj
```

选择 `Layby` scheme 和 `My Mac`，按 `⌘R` 运行。如遇签名问题，在 Signing & Capabilities 中选择自己的开发团队。

### 命令行

安装包含 macOS 27 SDK 的 Xcode 或 Command Line Tools 后，在仓库根目录运行：

```sh
bash scripts/build-local.sh
open build/local/Layby.app
```

脚本通过 Xcode 工程构建应用，确保 Sparkle 及其安装服务被正确嵌入并签名。默认输出为 `build/local/Layby.app`，可通过 `LAYBY_BUILD_DIR` 指定输出目录。

## 测试与开发

```sh
swift test
```

测试覆盖拖拽触发、文件生命周期、选择与导航、文件夹浏览、窗口布局、胶囊、多屏顶部吸附和文件服务。部分测试使用原生窗口及剪贴板，需要已登录且可访问桌面的 macOS 环境。若 Command Line Tools 的 Testing 宏加载失败，可参考[测试运行说明](docs/mini-capsule.md#验证)。

另外提供两个原生界面测试脚本，运行时会短暂显示测试窗口或菜单：

```sh
bash scripts/test-quick-look.sh
bash scripts/test-services-popup.sh
```

代码按职责放在 `Layby/` 下：`Activation/` 处理呼出，`Shelf/` 管理状态与界面，`Files/` 负责文件访问和目录浏览，`Platform/` 对接原生窗口、拖放、Quick Look 与 Services，`Settings/` 管理偏好和语言。

交互细节见 [文件夹浏览](docs/folder-browsing.md)、[快速查看](docs/quick-look.md)、[迷你胶囊](docs/mini-capsule.md)、[刘海吸附](docs/notch-docking.md) 和 [文件服务](docs/file-services.md)。

欢迎提交 Issue 或 PR。反馈拖拽问题时，请附上 macOS 版本、来源应用、使用的呼出方式和复现步骤；涉及刘海或多显示器时，也请说明屏幕配置。

## Star 趋势

[![Star History Chart](https://api.star-history.com/svg?repos=gonnabeafreeman/layby&type=date&legend=top-left)](https://www.star-history.com/?repos=gonnabeafreeman%2Flayby&type=date&legend=top-left)
