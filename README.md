# ONX Frost Glass

ONX Frost Glass（ONX 霜玻璃）是一款为 Obsidian 深色模式设计的冷色液态玻璃主题。它提供雾蓝环境光、悬浮玻璃面板、清晰的层级、长文排版优化，以及更适合长时间使用的设置界面。

![ONX Frost Glass 1.0.4 主界面：冷色玻璃侧栏、长文排版、表格与提示块](screenshot.png)

*ONX Frost Glass 1.0.4 · Obsidian 深色主界面*

## 特点

- 冷蓝液态玻璃：侧栏、编辑器与浮层使用统一的深蓝玻璃材质。
- 完整界面覆盖：设置、命令面板、菜单、文件树、标签页、代码块、表格与状态栏。
- 舒适合一搜索：设置搜索框采用 48px 高度、充足的左右留白与冷色焦点环。
- 中文长文优化：正文行高、段落间距、标题层级与内容宽度经过统一调整。
- 安装即用：优化规则已经合并到 `theme.css`，不需要额外 CSS 片段或插件。
- 保留 Style Settings：Border 主题原有的外观选项仍可通过 Style Settings 调整。

> 当前版本专注深色模式。亮色模式尚未适配。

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

### BRAT

安装 [BRAT](https://github.com/TfTHacker/obsidian42-brat)，选择 **Add Beta theme**，然后添加：

```text
https://github.com/lwljl/ONX
```

## 更新与发布

主题版本以 `manifest.json` 为唯一来源。GitHub Release 标签必须与版本号完全一致，例如：

```text
1.0.0
```

本地构建：

```powershell
./scripts/build.ps1
```

构建会校验版本、远程资源和 CSS 结构，并在根目录生成可直接安装的 `theme.css`，同时创建：

```text
dist/ONX-Frost-Glass-1.0.0.zip
```

推送同版本 Git 标签后，GitHub Actions 会自动创建 Release，并上传 `theme.css`、`manifest.json` 和压缩包。

## 项目结构

```text
src/theme.css             Border 基础与 ONX 主界面样式
src/onx-refinements.css   最终色彩、排版与控件优化
theme.css                 构建后的安装文件
manifest.json             Obsidian 主题清单
scripts/build.ps1         校验、构建与本地安装
```

## 致谢与许可

本项目基于 Akifyss 的 [Border](https://github.com/Akifyss/obsidian-border) 二次开发，并包含来自 subframe7536 的 [obsidian-theme-maple](https://github.com/subframe7536/obsidian-theme-maple) 的 MIT 许可片段。详见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。

ONX Frost Glass 的修改部分以 [MIT License](LICENSE) 发布。
