# ONX Frost Glass

ONX Frost Glass（ONX 霜玻璃）是一款为 Obsidian 深色模式设计的冷色液态玻璃主题。它提供雾蓝环境光、悬浮玻璃面板、清晰的层级、长文排版优化，以及更适合长时间使用的设置界面。

![ONX Frost Glass 1.0.5 主界面：冷色玻璃侧栏、长文排版、表格与提示块](screenshot.png)

*ONX Frost Glass 1.0.5 · Obsidian 深色主界面*

## 特点

- 冷蓝液态玻璃：侧栏、编辑器与浮层使用统一的深蓝玻璃材质。
- 完整界面覆盖：设置、命令面板、菜单、文件树、标签页、代码块、表格与状态栏。
- 舒适合一搜索：设置搜索框采用 48px 高度、充足的左右留白与冷色焦点环。
- 中文长文优化：正文行高、段落间距、标题层级与内容宽度经过统一调整。
- 安装即用：优化规则已经合并到 `theme.css`，不需要额外 CSS 片段或插件。
- 干净启动：附带的 Windows 安装脚本会创建直达仓库的 ONX 启动快捷方式，不再反复经过 Obsidian 默认仓库选择器。
- 保留 Style Settings：Border 主题原有的外观选项仍可通过 Style Settings 调整。

> 当前版本专注深色模式。亮色模式尚未适配。

## 关于 Obsidian 启动页

Obsidian 的仓库选择器是在任何仓库载入前由应用本体显示的启动界面。社区主题只有在进入仓库后才会载入，因此 `theme.css` 不能修改这个窗口；这是 Obsidian 的平台边界，不是主题渲染故障。

ONX 不会为了改色而修改 `Obsidian.exe` 或注入非官方运行时代码，因为这会影响应用更新与完整性。使用下面的 Windows 启动入口可直接打开指定仓库，避开日常的默认启动页。

## 安装

### 手动安装

1. 从 [Releases](https://github.com/lwljl/ONX/releases) 下载 `theme.css` 和 `manifest.json`。
2. 在 Obsidian 仓库中创建 `.obsidian/themes/ONX Frost Glass/`。
3. 将两个文件放入该目录。
4. 打开 **设置 → 外观 → 主题**，选择 **ONX Frost Glass**。

也可以在 PowerShell 中直接安装到指定仓库：

```powershell
./scripts/build.ps1 -InstallTo "D:\path\to\your-vault"
```

### Windows 一键安装与启动入口

关闭 Obsidian 后，双击仓库根目录的 `Install-ONX.cmd`，按提示输入仓库路径；也可以在 PowerShell 中直接运行：

```powershell
./scripts/install.ps1 -VaultPath "D:\docs\ONX"
```

脚本会完成以下工作：

1. 构建主题并安装到 `<仓库>/.obsidian/themes/ONX Frost Glass/`。
2. 在没有运行中的 Obsidian 时，把主题写入仓库外观配置。
3. 在桌面和开始菜单创建 **ONX Frost Glass** 快捷方式。快捷方式使用 `obsidian://open?vault=ONX` 直接进入仓库，并带有 ONX 图标。

如果安装时 Obsidian 正在运行，脚本仍会更新主题文件，但不会改写外观配置，以免被运行中的应用覆盖。重启 Obsidian 后再次运行安装脚本，或手动在 **设置 → 外观 → 主题** 中选择 **ONX Frost Glass**。

### BRAT

安装 [BRAT](https://github.com/TfTHacker/obsidian42-brat)，选择 **Add Beta theme**，然后添加：

```text
https://github.com/lwljl/ONX
```

## 更新与发布

主题版本以 `manifest.json` 为唯一来源。GitHub Release 标签必须与版本号完全一致，例如：

```text
1.0.5
```

本地构建：

```powershell
./scripts/build.ps1
```

构建会校验版本、远程资源和 CSS 结构，并在根目录生成可直接安装的 `theme.css`，同时创建：

```text
dist/ONX-Frost-Glass-1.0.5.zip
```

推送同版本 Git 标签后，GitHub Actions 会自动创建 Release，并上传 `theme.css`、`manifest.json` 和压缩包。

## 项目结构

```text
src/theme.css             Border 基础与 ONX 主界面样式
src/onx-refinements.css   最终色彩、排版与控件优化
theme.css                 构建后的安装文件
manifest.json             Obsidian 主题清单
Install-ONX.cmd           Windows 双击安装入口
scripts/build.ps1         校验、构建与本地安装
scripts/install.ps1       Windows 主题安装、配置与直达仓库快捷方式
assets/onx.ico            启动快捷方式使用的 Windows 图标
```

## 致谢与许可

本项目基于 Akifyss 的 [Border](https://github.com/Akifyss/obsidian-border) 二次开发，并包含来自 subframe7536 的 [obsidian-theme-maple](https://github.com/subframe7536/obsidian-theme-maple) 的 MIT 许可片段。详见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。

ONX Frost Glass 的修改部分以 [MIT License](LICENSE) 发布。
