# 安装与配置指南

想复现彩色文件夹、网易云唱片和番茄贴纸，可直接查看[番茄版安装说明](tomato-desktop/INSTALL.md)。

## 1. 安装

1. 从 [Atrium 最新发布页](https://github.com/wynter-yaxley/atrium-desktop/releases/latest)下载 Windows x64 压缩包，解压后运行 `Atrium.exe`。
2. 从 [PecoFence 最新发布页](https://github.com/DayuanJiang/PecoFence/releases/latest)下载便携版或安装版，按发布页说明启动。
3. 根据 Windows 提示和项目说明完成安装。建议先查看各项目的系统要求。

## 2. 调整 Atrium

从 Atrium 托盘图标打开设置中心。

- **材质**选择「液态玻璃」。这套桌面的参考值为透明度 95%、模糊 50%、折射强度 30 px、折射边缘宽度 24 px、色散 30%、高光 80%、阴影 30%。
- **小组件**打开桌面小组件，将时钟和电池放在第一排、日历放在第二排、天气放在第三排。天气位置可在「时钟与天气位置」中设置。
- **任务栏**按喜好调整大小、显示方式以及固定的应用。

设置页面的名称或选项可能随 Atrium 版本变化。这里的参数来自 Atrium 3.2.0 的本机配置。仓库中的 `atrium-widgets.json` 记录了这四个组件及其格子位置，可作为布局参考。

## 3. 调整 PecoFence

首次启动后，可将桌面内容分到「程序」「文件夹」和「文件与文档」区域。将分区拖到桌面右侧，避开左侧小组件。分区图标大小可在分区设置中调整，参考值为 36。

这份布局使用了 PecoFence 的虚拟分区。移动到文件夹分区（Portal）可能会移动实际文件，请先核对目标文件夹。实际分区尺寸请根据屏幕分辨率调整。

## 4. 自己换风格

Atrium 支持调整材质、染色、透明度、模糊、折射和小组件排列。PecoFence 支持调整分区主题、颜色、透明度、图标尺寸和排列。两者的设置分别保存，改动后可以在桌面上查看效果。

## 数据与来源

仓库只记录可手动复现的外观配置，不包含原始配置文件、个人文件、桌面快捷方式列表、壁纸或地理位置。使用本仓库前可分别查阅 [Atrium Desktop](https://github.com/wynter-yaxley/atrium-desktop) 和 [PecoFence](https://github.com/DayuanJiang/PecoFence) 的说明与许可证。
