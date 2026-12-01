# 鼠须管 · 数学输入

![platform](https://img.shields.io/badge/platform-macOS%2026%2B-lightgrey)
![input method](https://img.shields.io/badge/input-Squirrel%20%2F%20Rime-52837F)
![preview](https://img.shields.io/badge/preview-AppKit-8E8E93)

## 项目简介

在鼠须管里用 Caps Lock 切换中英文。两种模式都能用反斜杠输入数学符号，边打边看候选。选中后直接上屏 Unicode，可用于普通文档、笔记和代码编辑器。

候选窗采用 macOS 标准 Liquid Glass，按系统外观切换浅色和深色。候选竖排，数学符号旁显示对应的 LaTeX 命令。中文由雾凇拼音提供，词语上屏后可由 librime-predict 给出下一词候选。

![标准 Liquid Glass 在浅色和深色正文上的竖排候选预览](docs/standard-glass.png)

上图是原生 AppKit 预览，字体和选中样式会随实际应用环境而变化。

## 安装

适用于 macOS 26 及以上版本，并需要支持标准玻璃的鼠须管构建。已验证 macOS 27.2 上的官方 Nightly 1.1.2（2026 年 11 月 27 日构建）。[鼠须管 Nightly](https://github.com/rime/squirrel/releases/tag/latest) · [标准玻璃对应的上游改动](https://github.com/rime/squirrel/pull/1202)

1. 安装鼠须管。在「系统设置 → 键盘 → 文字输入 → 编辑」中添加「鼠须管」。
2. 备份已有的 `~/Library/Rime`。没有这个目录时，可从鼠须管菜单打开「用户设定」。
3. 下载并解压雾凇拼音的 `full.zip`，将里面的文件放入 `~/Library/Rime`。跳过 `squirrel.yaml` 和 `weasel.yaml`，外观由本仓库的主题配置提供。[雾凇拼音下载](https://github.com/iDvel/rime-ice/releases/tag/nightly)
4. 将本仓库 `rime/` 里的文件和子目录合并到 `~/Library/Rime`，保留原有词库。已有同名的 `.custom.yaml` 时，将需要的配置项合并到现有 `patch` 下。`default.custom.yaml` 里的方案列表可保留你的其他输入方案。
5. 下载联想库 `predict.db`，改名为 `predict-zhs.db` 后放进 `~/Library/Rime`。已有同名词库时可继续用它。上游联想库的候选可能包含繁体。[librime-predict 词库下载](https://github.com/rime/librime-predict/releases/tag/data-1.0)
6. 从鼠须管菜单点「重新部署」，通过方案菜单选择「雾凇拼音 · 数学」。如果 Caps Lock 被系统用于切换到 ABC，在「系统设置 → 键盘 → 文字输入 → 编辑」中关闭这项系统切换，让鼠须管处理 Caps Lock。

已有方案、只想用玻璃主题时，合并 `rime/squirrel.custom.yaml` 后重新部署即可。

## 使用

| 操作 | 效果 |
| --- | --- |
| Caps Lock | 在「雾凇拼音 · 数学」中切换中文和英文 |
| 输入 LaTeX 前缀 | 显示匹配的符号和命令 |
| Tab / Shift+Tab | 在数学候选中向下 / 向上选 |
| 空格 / 候选序号 | 确认高亮候选 / 直接选择对应候选 |
| Page Up / Page Down | 候选翻页 |
| 回车 | 保留正在输入的 LaTeX 源码 |

| 输入 | 常用候选 |
| --- | --- |
| `\for`、`\ex`、`\del` | ∀、∃、δ |
| `\eps` | ε、ϵ |
| `\in` | ∈、∉、∞、∩ |
| `\sub` | ⊂、⊆、⊊、⊃、⊇ |
| `\mathbb`、`\mathbb{R}` | 黑板粗体候选、ℝ |
| `\aleph`、`\inf` | ℵ、∞ |

要添加常用符号或别名，编辑用户目录下的 `math-data/local.tsv`。每行依次填写符号和输入码，可在第三列写候选注释。各列用 Tab 分隔，保存后重新部署。没有适合的 Unicode 表示时，按回车保留原命令。

## 本地验收

- 在「文本编辑」里输入 `nihao` 后按空格得到「你好」。
- 输入 `\sub`，按 Tab 再按空格得到 ⊆。
- 按 Caps Lock 切到英文，输入 `hello` 和 `\for`，可得到 `hello ∀`。
- 要复查常用数学输入，可以试着键入「∀ε > 0，∃δ > 0，∀x ∈ ℝ」。

## 源码和词库

- `rime/` 存放主题、配套方案、键位和符号表。
- `Liquid Glass/Preview.swift` 是独立的候选窗预览，默认展示标准玻璃。
- `rime/math-data/upstream.tsv` 与上游 `latex.dict.yaml` 内容一致。词库使用 GPL-3.0，仓库保留了原许可证。[rime_latex 源码](https://github.com/shenlebantongying/rime_latex/blob/c9b6db72fe79bcc801c3cc269593294a2869feee/latex.dict.yaml) · [词库许可证](rime/math-data/LICENSE)
