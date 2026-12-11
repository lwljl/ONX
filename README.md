# ONX Frost Glass

**一款为 Obsidian 深色模式设计的冷色液态玻璃主题。**

ONX Frost Glass 将侧栏、编辑器、设置、命令面板与浮层收进同一套安静的霜蓝玻璃体系。它保留 Obsidian 的工作方式，只重新梳理长时间阅读与写作时最容易被打断的视觉细节。

![最新版本](https://img.shields.io/github/v/release/lwljl/ONX?style=flat-square&label=release&color=6f8fc8)
![Obsidian](https://img.shields.io/badge/Obsidian-1.15%2B-6f8fc8?style=flat-square)
![深色模式](https://img.shields.io/badge/mode-dark-1f3247?style=flat-square)
![许可证](https://img.shields.io/github/license/lwljl/ONX?style=flat-square&color=6f8fc8)

[下载最新版](https://github.com/lwljl/ONX/releases/latest) · [快速安装](#30-秒安装) · [常见问题](#常见问题) · [提交反馈](https://github.com/lwljl/ONX/issues)

![ONX Frost Glass 1.0.15：冷色玻璃侧栏、中文长文排版、Callout 与右侧大纲](screenshot.png)

*ONX Frost Glass 1.0.15 · Obsidian 桌面深色模式*

## 为什么是 ONX

ONX 不是在一层深色背景上堆叠发光效果，而是用克制的雾蓝环境光、细边界和半透明材质，建立稳定、连续、可以长时间停留的工作界面。

| 你会得到 | 设计重点 |
| --- | --- |
| 统一的冷色玻璃体系 | 导航栏、文件树、编辑器、浮层与状态栏共享同一套材质与强调色 |
| 为中文长文优化 | 更舒展的行高、段落间距、标题层级与正文宽度，减少连续阅读的压迫感 |
| 完整的界面覆盖 | 设置、命令面板、菜单、标签页、表格、代码块和提示块保持一致 |
| 更从容的设置搜索 | 36px 紧凑搜索框、充足的左右留白和清晰的冷色焦点环 |
| 安装即用 | 界面优化已合并进单个 `theme.css`，不依赖额外 CSS 片段 |
| 可选的连续动效 | ONX Motion 让文件树与标签页的选中高亮连续滑动，并遵循系统“减少动态效果”设置 |
| 可选 Windows 启动入口 | 直接从桌面打开指定仓库，日常使用不必反复经过仓库选择页 |

### 冷色，但不冷硬

深蓝背景负责压低干扰，霜蓝强调色负责指出层级。面板之间只用必要的细线分隔，让玻璃感服务于结构，而不是抢走正文的注意力。

### 安静，但足够清晰

当前版本修复了侧栏 6 个以上标签时激活项被窗口控件裁切、以及多行标题色条只覆盖第一行的问题；同时重新平衡了玻璃材质：框架面使用更透的 tint 且不再为非可见区域支付模糊成本，阅读面保持不透明，浮层保留强模糊。`1.0.13` 进一步统一了设置与社区搜索框的圆角、柔化了焦点光晕，并让命令面板的清除按钮只在有内容时出现；`1.0.14` 让社区主题搜索在宽弹窗下更舒展，收回了粗体的蓝色、柔化了正文对比度，并在系统要求减少透明效果时切换为实体表面；`1.0.15` 将窗口控制图标收进按钮中心，隐藏设置独立窗口重复的标题文字，把三颗窗口按钮收进不与内容重叠的 30px 控制带，并让设置面板以 16px 圆角与外框贴合。安装包仍保持即装即用，主题本身不会修改 `Obsidian.exe`。ONX Motion 是仓库内附带、可以独立停用的普通本地社区插件。

### 推荐字体（可选）

主题本身不捆绑字体，排版参数会跟随 Obsidian 的字体设置。README 截图中的中文与标题使用 **霞鹜文楷等宽（LXGW WenKai Mono）**；安装字体后，在 **设置 → 外观 → 字体** 中将界面字体与正文字体都设为 `霞鹜文楷等宽`，即可接近截图的等宽阅读效果。也可以继续使用 Obsidian 默认字体，主题的 16px / 1.66 行高 / 48rem 行长不会改变。

字体项目：[LXGW WenKai](https://github.com/lxgw/LxgwWenKai)（SIL Open Font License）。

## 30 秒安装

### 方式一：手动安装（推荐）

1. 打开 [最新 Release](https://github.com/lwljl/ONX/releases/latest)，下载 `theme.css` 与 `manifest.json`。
2. 在你的 Obsidian 仓库中创建主题目录：

   ```text
   <你的仓库>/.obsidian/themes/ONX Frost Glass/
   ```

   Windows 路径为：

   ```text
   <你的仓库>\.obsidian\themes\ONX Frost Glass\
   ```

3. 将 `theme.css` 和 `manifest.json` 放入该目录。
4. 打开 Obsidian，进入 **设置 → 外观 → 主题**，选择 **ONX Frost Glass**。

> 文件夹名称必须保持为 `ONX Frost Glass`，两个文件必须直接放在该文件夹内。

### 方式二：Windows 一键安装

下载或克隆本仓库源码，关闭 Obsidian 后双击根目录的 `Install-ONX.cmd`，按提示输入仓库路径。

脚本会：

- 构建并安装当前版本主题。
- 同时安装可选的 ONX Motion 配套插件。
- 在 Obsidian 未运行时自动选中 ONX，并启用 ONX Motion。
- 在桌面与开始菜单创建带 ONX 图标的直达仓库快捷方式。

也可以在 PowerShell 中运行：

```powershell
.\scripts\install.ps1 -VaultPath "D:\path\to\your-vault"
```

只安装主题、不需要滑动动效时，在命令末尾加上：

```powershell
.\scripts\install.ps1 -VaultPath "D:\path\to\your-vault" -ThemeOnly
```

只想安装主题、不创建快捷方式时，可以执行：

```powershell
.\scripts\build.ps1 -InstallTo "D:\path\to\your-vault"
```

如果希望同时部署配套插件：

```powershell
.\scripts\build.ps1 -InstallTo "D:\path\to\your-vault" -WithCompanionPlugin
```

### 方式三：BRAT

安装 [BRAT](https://github.com/TfTHacker/obsidian42-brat)，选择 **Add Beta theme**，然后添加：

```text
https://github.com/lwljl/ONX
```

### 可选：安装 ONX Motion

ONX Motion 只增强文件树和标签页切换时的连续高亮，不是主题渲染的必需组件。手动安装时，将仓库中的 `plugin/onx-motion` 整个文件夹复制到：

```text
<你的仓库>/.obsidian/plugins/onx-motion/
```

重启 Obsidian，在 **设置 → 第三方插件** 中关闭受限模式（如果尚未关闭），然后启用 **ONX Motion**。插件只监听工作区切换，不联网，也不会修改仓库笔记。它遵循系统的 `prefers-reduced-motion` 设置；需要完全静止的界面时也可以随时停用。

## 兼容性

| 项目 | 当前状态 |
| --- | --- |
| Obsidian | 1.15.0 及以上 |
| 模式 | 深色模式 |
| 平台 | 以桌面端为主要验证环境 |
| ONX Motion | 可选；仅提供文件树与标签页切换动效 |
| Style Settings | 可选；用于调整 Border 原有外观选项 |
| 亮色模式 | 尚未适配 |
| 移动端 | 尚未进行完整适配 |

## 更新主题

- **手动安装：** 下载新 Release，替换主题目录中的 `theme.css` 与 `manifest.json`，然后重启 Obsidian。
- **Windows 一键安装：** 关闭 Obsidian 后重新运行 `Install-ONX.cmd`。
- **BRAT：** 在 BRAT 中检查更新。

主题版本以 `manifest.json` 为唯一来源。

从 `1.0.9` 升级后，可以用 `theme.css` 文件头的版本注释确认版本。`1.0.11` 将桌面设置与社区搜索框调整为更协调的紧凑高度；`1.0.12` 修复了多行标题色条与侧栏标签裁切，并让框架面的玻璃材质更可见；`1.0.13` 统一了搜索框圆角与焦点光晕，并在空输入时隐藏命令面板的清除按钮；`1.0.14` 放宽社区搜索宽度、收回粗体蓝色并增加减少透明效果时的实体表面；`1.0.15` 修正窗口按钮图标居中与 popout 控件内边距，隐藏设置独立窗口重复的标题文字，并让设置面板圆角与外框贴合。

## 常见问题

### 为什么首次打开 Obsidian 时，仓库选择页没有变成主题样式？

仓库选择器会在任何仓库载入前由 Obsidian 本体显示。社区主题只有在进入仓库后才会加载，因此它无法修改这个窗口。这是 Obsidian 的平台边界，不是主题渲染故障。

ONX 不会为了改色而修改 `Obsidian.exe` 或注入非官方运行时代码。若使用 Windows 安装脚本，桌面和开始菜单中的 ONX 快捷方式会直接打开指定仓库，避开日常的仓库选择页。

### 安装后为什么在主题列表里看不到 ONX？

请检查主题目录是否准确，并确认 `theme.css` 与 `manifest.json` 直接位于：

```text
<你的仓库>/.obsidian/themes/ONX Frost Glass/
```

同时确认 Obsidian 版本不低于 `1.15.0`，然后重启应用。

### 需要安装 CSS 片段或其他主题吗？

主题本身不需要任何 CSS 片段，界面与排版优化都包含在 `theme.css` 中。Style Settings 仅用于可选的细节调整。文件树与标签页的连续滑动高亮需要配合同仓库提供的 ONX Motion 插件；不安装插件时，会保留完整的静态选中样式。

### 安装后文件树或标签页没有滑动效果？

先确认 `.obsidian/plugins/onx-motion/` 中存在 `main.js`、`manifest.json` 和 `styles.css`，再在 **设置 → 第三方插件** 中启用 **ONX Motion** 并重启 Obsidian。如果系统启用了“减少动态效果”，插件会按无障碍设置自动关闭动画。

### 会提供亮色模式吗？

当前版本专注深色模式。亮色模式会单独设计、单独验证，不会通过简单反转颜色来完成。

## 项目结构

```text
src/theme.css             Border 基础与 ONX 主界面样式
src/onx-refinements.css   冷色体系、排版与控件优化
theme.css                 构建后的安装文件
manifest.json             Obsidian 主题清单
plugin/onx-motion/        可选的滑动选中高亮插件源码
Install-ONX.cmd           Windows 双击安装入口
scripts/build.ps1         校验、构建、打包与本地安装
scripts/install.ps1       Windows 完整产品安装、配置与直达仓库快捷方式
assets/onx.ico            启动快捷方式使用的 Windows 图标
```

## 从源码构建

```powershell
.\scripts\build.ps1
```

构建会校验版本、远程资源与 CSS 结构，在根目录生成 `theme.css`，并创建：

```text
dist/ONX-Frost-Glass-1.0.15.zip
dist/ONX-Motion-1.1.1.zip
dist/ONX-Frost-Glass-1.0.15-complete.zip
```

主题 ZIP 仍只包含 `theme.css` 与主题清单；插件与完整产品包单独发布，避免把执行代码伪装成纯主题文件。

## 致谢与许可

本项目基于 Akifyss 的 [Border](https://github.com/Akifyss/obsidian-border) 二次开发，并包含来自 subframe7536 的 [obsidian-theme-maple](https://github.com/subframe7536/obsidian-theme-maple) 的 MIT 许可片段。详见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。

ONX Frost Glass 的修改部分以 [MIT License](LICENSE) 发布。
