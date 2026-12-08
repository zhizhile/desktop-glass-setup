# 番茄版安装说明

这里保存了番茄桌面的主题、两个可移动组件、回收站图标和文件夹卡片补丁。先[下载本项目](https://github.com/zhizhile/desktop-glass-setup/archive/refs/heads/main.zip)并解压；下面路径中的 `tomato-desktop` 指解压后的同名文件夹。

## 1. 安装基础应用

1. 从 [Atrium Desktop 发布页](https://github.com/wynter-yaxley/atrium-desktop/releases/latest)和 [PecoFence 发布页](https://github.com/DayuanJiang/PecoFence/releases/latest)安装 Windows 版本。
2. 在 Atrium 设置中保持任务栏为「液态玻璃」，打开小组件，把时钟、电池、日历和天气放在喜欢的位置。小组件可单独选择「原色」材质，天气位置由自己设置。
3. 在 PecoFence 里创建文件夹、程序和文档分区。分区可拖动、缩放；文件内容仍由自己的电脑管理。

更多基础设置见[原版安装指南](../INSTALL.md)。

## 2. 使用暖色分区主题

把 [tomato-scrapbook.json](tomato-scrapbook.json) 复制到 `%APPDATA%\PecoFence\themes`（没有文件夹就创建），在 PecoFence 设置的自定义主题中选 `tomato-scrapbook`。每个分区仍可单独调整颜色和大小。

## 3. 启动网易云唱片和番茄贴纸

确保 `player.ps1`、`sticker.ps1` 和同目录下的两张 PNG 保持在一起。打开 Windows PowerShell，切换到 `tomato-desktop` 文件夹，分别运行：

```powershell
powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File .\player.ps1
powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File .\sticker.ps1
```

每条命令会保持运行；也可以在分别打开的 PowerShell 窗口中启动。登录后希望自动显示时，可自行在 Windows「启动」文件夹创建指向这两条命令的快捷方式，并把工作目录设为 `tomato-desktop`。移动或缩放后，组件会在同目录生成本机布局 JSON；这些文件没有包含在仓库中。

打开网易云音乐并播放歌曲；如果不显示歌曲，请在网易云的设置中开启 Windows 系统媒体控制。唱片的播放、暂停和切歌取决于播放器向 Windows 提供的能力。拖动组件空白处移动，拖动右下角调整大小；右键贴纸可换图或关闭并取消开机启动。

## 4. 使用回收站图标

在 Windows「设置 → 个性化 → 主题 → 桌面图标设置」中选中回收站，点击「更改图标」，选择 [可爱回收站-透明.ico](可爱回收站-透明.ico)。可分别为「满」和「空」选择此文件。图标大小和悬停效果由桌面程序的设置决定；不同系统可能需要刷新桌面。

## 5. 可选：编译彩色文件夹卡片

原版 PecoFence 本身不包含这套卡片。补丁针对 **v0.5.5**：它只更改普通分区里真实文件夹的绘制，桌面排列区域里的回收站保持原样。项目没有提供编译好的定制安装包；更新原版 PecoFence 后需要重新制作定制版。

需要 Git、Rust 稳定版及 Windows C++ 构建工具，具体环境见 [PecoFence 开发说明](https://github.com/DayuanJiang/PecoFence/blob/v0.5.5/docs/DEVELOPMENT.md)。在 PowerShell 中运行：

```powershell
git clone --branch v0.5.5 --depth 1 https://github.com/DayuanJiang/PecoFence.git
cd PecoFence
git apply --check "<解压位置>\tomato-desktop\pecofence-v0.5.5-folder-cards.patch"
git apply "<解压位置>\tomato-desktop\pecofence-v0.5.5-folder-cards.patch"
cargo build --release -p pecofence
```

将 `<解压位置>` 换成实际路径。先备份自己的 PecoFence 配置和原程序，退出 PecoFence 后再按上游的打包说明使用编译结果；如果补丁检查失败，请确认源码确为 v0.5.5。该修改在原电脑的隔离实例通过 147 项功能检查，鼠标实拖和其他电脑兼容性尚未逐项验证。

## 文件和隐私

这里不提供壁纸、个人待办、位置和桌面文件。`pecofence-v0.5.5-folder-cards.patch` 基于 PecoFence 的 Apache-2.0 源码，许可证保存在 [LICENSE-PecoFence.txt](LICENSE-PecoFence.txt)。
