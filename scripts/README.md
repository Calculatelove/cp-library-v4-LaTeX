# 脚本

本目录存放构建与检查用的工具脚本，从任意工作目录运行都以项目根目录解析路径。工具的单元测试在 `tests/`；导言区样张在 `preamble/tests/`。根目录 `run.sh`、网页 `site/` 与 Pages 部署的说明也写在本文件。

| 文件 | 用途 |
| --- | --- |
| `check.sh` | 一键检查：默认快速检查，`--full` 另编译常用样张并检查日志 |
| `generate-code.py` | 以横版为模板生成 `build/code/main-code.tex` |
| `commit-info.sh` | 输出扉页使用的提交信息 |
| `xelatex-converge.sh` | 用 XeLaTeX 编译到目录与交叉引用稳定；根目录 `run.sh` 与 `preamble/tests` 各组的 `run.sh` 共用 |
| `tests/` | 代码版生成、扉页提交信息与入口一致性的单元测试 |

保留现有简短脚本的分工，不继续合并入口，也不添加自动判断改动影响范围的工具（用户确认：避免为简化操作引入新的维护机制）；验证范围按 `preamble/AGENTS.md` 选择。

## 一键检查

```sh
scripts/check.sh          # 单元测试，含两个手写入口的一致性、代码版的收录内容和顺序
scripts/check.sh --full   # 另编译常用样张并检查日志
```

快速检查只需 Python 3 和 git，代码版入口在内存中生成并核对，不写文件。`--full` 不构建整书，样张选择和 PDF 目视检查见 [样张指南](../preamble/tests/README.md)。检查失败时会继续运行后续步骤，最后汇总。

## 整书构建

```sh
./run.sh             # 默认 portrait
./run.sh landscape
./run.sh code
./run.sh all
./run.sh --help
```

- 最终 PDF 为 `build/main-<版本>.pdf`，辅助文件与 minted 缓存保留在 `build/<版本>/`，按版本隔离。根目录 `build/` 被 Git 忽略；PDF 由用户在提交后编译，发布到 GitHub Release。
- `code` 与 `all` 先运行 `generate-code.py` 生成代码版入口，生成失败则不启动编译。`all` 按竖版、横版、代码版依次构建，遇到失败停止。
- 每个版本编译前调用 `commit-info.sh`，把提交信息写入 `build/<版本>/main-<版本>.commit` 供扉页读取；不在 Git 仓库中时不生成，`build/` 以外有未提交修改时在终端提示。
- 编译由 `xelatex-converge.sh` 完成，结束时打印末轮警告汇总；完整日志保留在各版本输出目录的 `.log` 文件中。
- 收敛并生成非空 PDF 后，将 PDF 移到 `build/` 顶层并替换同名成品；编译失败时返回非零，保留上一次成功的顶层 PDF。成功或失败均保留本版辅助文件、日志、提交信息文件与 minted 缓存（用户确认：减少重复构建耗时并方便排查警告）。产物均被 Git 忽略。
- 旧的 `.aux`、`.toc` 可能引用已删除或改名的宏，导致首轮编译报错；遇到这种情况，删除受影响的 `build/<版本>/` 后重新构建。升级 minted、Pygments 或 TeX Live 后的缓存清理见 `preamble/AGENTS.md`。
- 全部目标成功后，在输出末尾集中显示各版耗时、PDF 路径与总耗时；失败、帮助与用法错误不输出这份汇总（用户确认：避免信息被后续编译输出顶掉）。
- 不要用根目录的单轮 XeLaTeX 代替这个脚本，以免污染根目录或留下未收敛的产物。

### 整书警告

整书有已知的 Overfull、Underfull 等警告。页数以及警告的数量和位置都随正文变化，正文几乎每次提交都会改变它们，所以不写进文档（用户确认）。

- 按 `preamble/AGENTS.md` 选择需要构建的版本，查看末轮警告并抽查受影响页面（整书不做自动逐页比较或越栏扫描，取舍与理由见该文件）。
- 日志中 xeCJK 的字体族重定义提示是预期的，缺字与字体替换的判断见 `preamble/tests/README.md` 的“查看效果”。

## 网页与部署

`site/index.html` 是展示三版 PDF 的网页：顶部导航栏切换竖版、横版、代码版，下方内嵌浏览器自带的 PDF 阅读器，外观随浏览器而异；触屏设备、窄窗口或不能内嵌 PDF 的浏览器改为直接打开 PDF 的链接。网页按相对路径引用同目录的 `main-<版本>.pdf`，仓库中不存放 PDF。

本地预览：

```sh
./run.sh all
cp site/index.html build/
```

然后用 Chrome 直接打开 `build/index.html`，不需要本地服务。`build/` 被 Git 忽略，预览文件留着也不会让扉页标注未提交修改。

部署由 `.github/workflows/pages.yml` 完成：

- 发布 Release、向 main 推送 `site/` 或该 workflow 的改动、在 Actions 页手动运行（Run workflow）时部署。
- 每次都取默认分支上的网页与最新 Release（不含草稿与预发布）的三个 PDF；三版缺一或 SHA-256 与 Release 记录不符时失败，网站保留上一次部署。
- Release 附件沿用 `build/` 中的原名 `main-portrait.pdf`、`main-landscape.pdf`、`main-code.pdf`；GitHub 会改写含特殊字符的附件名。

以下情况不会自动部署，要在 Actions 页手动运行：

- 在已发布的 Release 中替换附件；
- Release 的 tag 指向的提交中还没有该 workflow（release 事件只运行 tag 所指提交中的 workflow 文件）。

首次启用时，在仓库 Settings → Pages → Build and deployment 把 Source 设为 GitHub Actions，再手动运行一次。默认网址为 `https://calculatelove.github.io/cp-library-v4-LaTeX/`。Pages 允许浏览器缓存约 10 分钟，部署后若仍是旧版，稍等或强制刷新。

修改网页后，按本地预览检查浅色、深色、版本切换与窄窗口；workflow 的改动只能推送后由实际运行验证。

## 代码版生成

运行 `./run.sh code` 或 `./run.sh all` 会自动生成 `build/code/main-code.tex`。只想查看入口时运行 `python3 scripts/generate-code.py`。入口是构建产物，不手改、不提交（用户确认）。

以横版入口为模板，换用代码版布局，在导言区末尾加 `\EditionLabel{代码版}`，将各章引用替换为该章的代码及所属标题。保留标题层级、可选短标题和原有顺序，省略无代码的分支。代码只收录 `\InputCode` 和完整的 minted 环境，参数、缩进、空行和注释原样保留，不标注来源或行号（用户确认）。

章节引用须单独占一行。生成器只解析 [正文约定](../WRITING.md) 中的静态写法，不展开宏。遇到缺失文件、未闭合参数或不支持的代码环境等会报错。未引用的编号章节会警告，未引用的代码文件只列出、不收录。

## 扉页提交信息

`commit-info.sh` 只依赖 Bash 与 git，结果输出到标准输出：

```sh
bash scripts/commit-info.sh
python3 -B scripts/tests/test_commit_info.py
```

输出四行：提交日期（按提交自身的时区，`YYYY-MM-DD`）、短哈希、提交说明首行、`clean` 或 `dirty`。取最新提交（HEAD），只改 `build/` 的提交同样计入；`build/` 以外有未提交修改（含未跟踪文件）时为 `dirty`（用户要求）。不在 Git 仓库中、找不到 git 或尚无提交时不输出内容，在标准错误说明原因并返回 0，扉页随之省略提交信息。根目录 `run.sh` 在每个版本编译前调用它，写入 `build/<版本>/main-<版本>.commit`，每次构建时重新生成，成功后随辅助文件保留；读取与排版见 `preamble/shared/titlepage.tex`。

提交说明原样输出，不做 TeX 转义；扉页按原样逐行读取。

## 编译收敛

`xelatex-converge.sh` 是根目录 `run.sh` 与 `preamble/tests/*/run.sh` 共用的编译循环，只依赖 Bash 与 XeLaTeX（minted 另需 `latexminted`）：

```sh
bash scripts/xelatex-converge.sh [--quiet] [--strict] <tex 文件> <输出目录>
```

- 两个路径都相对于项目根目录；脚本先回到项目根目录再编译。
- 自动重复编译（至少两轮、最多八轮）直到目录与交叉引用稳定；未能收敛或没有生成有效 PDF 时失败。
- 默认把 XeLaTeX 输出直接打印到终端，并逐轮提示（根目录 `run.sh` 使用）。`--quiet` 把输出写入 `<输出目录>/<文件名>-console.txt`，失败时显示日志末尾（样张使用）。
- `--strict` 在收敛后检查日志，有缺字、Overfull、字体替换或页眉高度不足时失败（样张使用；整书有已知的 Overfull，不用此项）。
- 收敛后汇总末轮日志的警告；`--quiet` 只显示非零项。
- 只编译、不清理：失败时辅助文件与日志都保留在输出目录。需要清理时手动删除对应输出目录。
- 使用默认的受限 shell escape；返回 0 表示成功，1 表示编译失败、达到编译轮数上限仍未收敛、PDF 为空或严格检查不通过，2 表示用法错误或源文件不存在。

## 修改须知

以下约定在修改脚本或网页时须保持；`run.sh` 与 `xelatex-converge.sh` 没有单元测试，改动后要手工验证相应分支。

- `site/index.html` 与 `pages.yml`：PDF 只经 Release 部署到 Pages，不提交进 Git；阅读器用浏览器自带的，不引入 PDF.js；组装写在 workflow 中，不另写脚本（均为用户确认：保持仓库与部署简单）。初始缩放沿用浏览器默认，不加整页显示之类的打开参数（用户确认）。浏览器标签页的标题由网页设为“算法竞赛小记-版本名”，不改 PDF 自身的标题（用户确认）。
- bash 3.2 兼容：`$变量名` 后紧跟中文等非 ASCII 字符时写成 `${变量名}`，否则在 UTF-8 区域设置下，bash 会把多字节字符的前几个字节读进变量名，在 `set -u` 下报 unbound variable。也不要用关联数组、`${var,,}`、`mapfile` 等 bash 4 才有的写法。
