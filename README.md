# cp-library-v4-LaTeX

C.L. 的算法竞赛第四版笔记 LaTeX 版本。旨在分享本人整理的算法竞赛知识体系与模板，发挥一点余热。

- **[在线阅读](https://calculatelove.github.io/cp-library-v4-LaTeX/) · [下载 PDF](https://github.com/Calculatelove/cp-library-v4-LaTeX/releases/latest)**
- **以 “结论” 与 “Trick” 为主**。笔记中的内容经过了一定程度的抽象化：
  - 适合✅：给读者一个知识体系与代码模板的参考。
  - 适合✅：让读者简单检索知识点，了解算法竞赛中出现过某些技术。
  - 不适合❌：让读者从 0 开始学习一个知识点。
- 本人 ACM 时期在队内负责 **“0x40 数据结构”、“0x20 字符串”、“0x30 数学”**，这三部分的知识点会比其他部分更有价值。
- 本笔记的知识体系与代码模板 99.9% 由本人生成或者由本人蒸馏生成，排版部分与 AI 协作完成。
- 本笔记由 markdown 版本迁移而来，因而有部分 markdown 的习惯残留。
- ~~本笔记还有很多部分没有写完~~。

## PDF 版本说明

本项目的 PDF 有两个版本，竖版与横版的内容完全相同，只是排版有所区别：

| 版本 | 版式 | 适用 | 打印 |
| --- | --- | --- | --- |
| 竖版（[main-portrait.pdf](https://calculatelove.github.io/cp-library-v4-LaTeX/main-portrait.pdf)） | A4 纵向单栏 | 日常阅读 | 装订成册 |
| 横版（[main-landscape.pdf](https://calculatelove.github.io/cp-library-v4-LaTeX/main-landscape.pdf)） | A4 横向双栏 | 快速查阅 | 轻量化打印，XCPC 赛前应急 |

- 在线阅读与下载链接都对应最新的 Release，**可能晚于仓库中的源码**；历史版本见 [Releases](https://github.com/Calculatelove/cp-library-v4-LaTeX/releases)。PDF 扉页底部印有这份 PDF 所基于的 commit 信息，点击其中的哈希值可以在 GitHub 上查看该提交，据此判断手中的 PDF 是否最新。
- 在线阅读在电脑浏览器中内嵌浏览器自带的 PDF 阅读器，可在顶栏切换竖版与横版；在手机、平板等触屏设备上改为直接打开 PDF。
- **横版打印的时候请留意一下打印选项，确认正反面朝向符合阅读习惯**，建议先打印 1~2 页核对一下。

## 正文结构

正文位于目录 `contents/` 之中。

[0x10 基础](/contents/0x10%20基础/) · [0x20 字符串](/contents/0x20%20字符串/) · [0x30 数学](/contents/0x30%20数学/) · [0x40 数据结构](/contents/0x40%20数据结构/) · [0x50 动态规划](/contents/0x50%20动态规划/) · [0x60 图论](/contents/0x60%20图论/) · [0x70 计算几何](/contents/0x70%20计算几何/)

章节按 `0xPQ` 编号，其中 `0xP0` 是大类，`0xPQ` 是对应大类之下的章节。只有 `0x34` 内容较多，继续细分了四章。

章节文件保存知识点讲解与代码引用。独立的代码文件放在所属大类的 `code/` 中，图片放在所属大类的 `figures/` 中，需要时再引用。部分代码片段直接写在章节文件里。代码是笔记的一部分，不一定能单独编译，使用时需要结合上下文。

## 项目本地构建

如果想阅读本项目最新源码对应的 PDF，或者修改后自行生成 PDF，可以在本地构建（我的本地环境是 macOS）。需要准备：

- **TeX Live**（macOS 上即 [MacTeX](https://www.tug.org/mactex/)），建议使用较新的版本。代码高亮由 minted 宏包自带的 `latexminted` 完成，构建时无需开启 `-shell-escape`。
- **Python 3.8 及以上**：`latexminted` 本身是 Python 程序。
- **字体**：
  - 中文：宋体 Songti SC 与苹方 PingFang SC。
  - 代码字体：[Maple Mono NF CN](https://github.com/subframe7536/maple-font/releases)。
  - 其余字体随 TeX Live 或本仓库提供。

请确保终端中能运行 `xelatex`、`latexminted`、`python3`，然后在项目根目录运行：

```sh
./run.sh             # 依次构建竖版和横版（默认）
./run.sh portrait    # 仅构建竖版
./run.sh landscape   # 仅构建横版
```

生成的 PDF 位于 `build/` 顶层，文件名为 `main-portrait.pdf`、`main-landscape.pdf`。

- 整书存在已知的 Overfull、Underfull 等排版警告，不影响生成 PDF。
- 扉页的 commit 信息取自本地 Git 仓库。若 `build/` 以外有未提交的修改，扉页会标注 “含未提交修改”。不在 Git 仓库中（如直接下载 ZIP）时不显示。

## 项目复用建议

本项目个人 DIY 程度较高。所以本项目更多的是提供了一个排版的思路，然后让用户自家的大模型进行制作。

如果想要沿用本项目的排版，可以从以下位置开始修改：

| 修改内容 | 修改入口 |
| --- | --- |
| 书名、作者、仓库地址、扉页插图 | [main-portrait.tex](main-portrait.tex)、[main-landscape.tex](main-landscape.tex) |
| 正文、代码、图片 | [contents/](contents/) |
| 正文章节编排顺序 | [main-portrait.tex](main-portrait.tex)、[main-landscape.tex](main-landscape.tex) |

如果想要修改本项目的排版，可以从以下位置开始修改：

| 修改内容 | 修改入口 |
| --- | --- |
| 宏包 | [packages.tex](preamble/packages.tex) |
| 竖版的页面布局 | [layout-portrait.tex](preamble/layout-portrait.tex) |
| 横版的页面布局 | [layout-landscape.tex](preamble/layout-landscape.tex) |
| 自定义命令与环境 | [mystyle.tex](preamble/mystyle.tex) |
| 两版共用的字体、颜色、正文、目录、代码、扉页等排版 | [preamble/shared/](preamble/shared/) |

## 致谢

本项目参考 [fstqwq/Nemesis](https://github.com/fstqwq/Nemesis) 与 [skip2004/ICPC-Templates](https://github.com/skip2004/ICPC-Templates)，同时也是我们队正式参赛使用的两份模板。

章节编号参考《算法竞赛进阶指南》，同时也是带我入门的经典好书。

在此向前辈们的付出表示感谢！
