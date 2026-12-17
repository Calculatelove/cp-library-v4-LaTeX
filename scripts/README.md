# 脚本

本目录存放构建用的工具脚本，统一从项目根目录运行。根目录 `run.sh`、网页 `site/` 与 Pages 部署的说明也写在本文件。

| 文件 | 用途 |
| --- | --- |
| `commit-info.sh` | 输出扉页使用的提交信息 |
| `xelatex-converge.sh` | 用 XeLaTeX 编译到目录与交叉引用稳定，并汇总末轮警告 |

## 整书构建

```sh
./run.sh             # 默认 portrait
./run.sh landscape
./run.sh all
```

- 最终 PDF 为 `build/main-<版本>.pdf`，辅助文件与 minted 缓存保留在 `build/<版本>/`，按版本隔离。根目录 `build/` 被 Git 忽略；PDF 由用户在提交后编译，发布到 GitHub Release。
- `all` 在正式编译前先检查 `main-portrait.tex` 与 `main-landscape.tex` 各自恰好引用对应布局文件且其余内容逐行一致，然后按竖版、横版依次构建，遇到失败停止；单独构建 `portrait` 或 `landscape` 时不做入口一致性检查。
- 编译前调用 `commit-info.sh`，把提交信息写入 `build/<版本>/main-<版本>.commit` 供扉页读取；不在 Git 仓库中或尚无提交时不生成，`build/` 以外有未提交修改时在终端提示。
- 编译由 `xelatex-converge.sh` 完成，结束时打印末轮警告汇总；完整日志保留在各版本输出目录的 `.log` 文件中。
- 收敛并生成非空 PDF 后，将 PDF 移到 `build/` 顶层并替换同名成品；编译失败时返回非零，保留上一次成功的顶层 PDF。成功或失败均保留本版辅助文件、日志、提交信息文件与 minted 缓存（用户确认：减少重复构建耗时并方便排查警告）。产物均被 Git 忽略。
- 旧的 `.aux`、`.toc` 可能引用已删除或改名的宏，导致首轮编译报错；遇到这种情况，删除受影响的 `build/<版本>/` 后重新构建。升级 minted、Pygments 或 TeX Live 后的缓存清理见 `preamble/AGENTS.md`。
- 全部目标成功后，在输出末尾集中显示各版耗时、PDF 路径与总耗时；失败、帮助与用法错误不输出这份汇总（用户确认：避免信息被后续编译输出顶掉）。
- 不要用根目录的单轮 XeLaTeX 代替这个脚本，以免污染根目录或留下未收敛的产物。

### 整书警告

整书有已知的 Overfull、Underfull 等警告。页数以及警告的数量和位置都随正文变化，正文几乎每次提交都会改变它们，所以不写进文档（用户确认）。

- 按 `preamble/AGENTS.md` 选择需要构建的版本，查看末轮警告并抽查受影响页面（整书不做自动逐页比较或越栏扫描，取舍与理由见该文件）。
- 日志中 xeCJK 的字体族重定义提示是预期的；不应出现缺字或字体替换。

## 网页与部署

`site/index.html` 是展示两版 PDF 的网页：顶部导航栏切换竖版、横版，下方内嵌浏览器自带的 PDF 阅读器，外观随浏览器而异；触屏设备、窄窗口或不能内嵌 PDF 的浏览器改为直接打开 PDF 的链接。网页按相对路径引用同目录的 `main-<版本>.pdf`，仓库中不存放 PDF。

本地预览：

```sh
./run.sh all
cp site/index.html build/
```

然后用 Chrome 直接打开 `build/index.html`，不需要本地服务。`build/` 被 Git 忽略，预览文件留着也不会让扉页标注未提交修改。

部署由 `.github/workflows/pages.yml` 完成：

- 发布 Release、向 main 推送 `site/` 或该 workflow 的改动、在 Actions 页手动运行（Run workflow）时部署。
- 每次都取默认分支上的网页与最新 Release（不含草稿与预发布）的两个 PDF；两版缺一或 SHA-256 与 Release 记录不符时失败，网站保留上一次部署。
- Release 附件沿用 `build/` 中的原名 `main-portrait.pdf`、`main-landscape.pdf`；GitHub 会改写含特殊字符的附件名。

以下情况不会自动部署，要在 Actions 页手动运行：

- 在已发布的 Release 中替换附件；
- Release 的 tag 指向的提交中还没有该 workflow（release 事件只运行 tag 所指提交中的 workflow 文件）。

首次启用时，在仓库 Settings → Pages → Build and deployment 把 Source 设为 GitHub Actions，再手动运行一次。默认网址为 `https://calculatelove.github.io/cp-library-v4-LaTeX/`。Pages 允许浏览器缓存约 10 分钟，部署后若仍是旧版，稍等或强制刷新。

修改网页后，按本地预览检查浅色、深色、版本切换与窄窗口；workflow 的改动只能推送后由实际运行验证。

## 扉页提交信息

`commit-info.sh` 只依赖 Bash 与 git，结果输出到标准输出：

```sh
bash scripts/commit-info.sh
```

输出四行：提交日期（按提交自身的时区，`YYYY-MM-DD`）、短哈希、提交说明首行、`clean` 或 `dirty`。取最新提交（HEAD），只改 `build/` 的提交同样计入；`build/` 以外有未提交修改（含未跟踪文件）时为 `dirty`（用户要求）。不在 Git 仓库中或尚无提交时不输出内容并返回 0，扉页随之省略提交信息。根目录 `run.sh` 在构建前调用它，写入 `build/<版本>/main-<版本>.commit`，每次构建时重新生成，成功后随辅助文件保留；读取与排版见 `preamble/shared/titlepage.tex`。

提交说明原样输出，不做 TeX 转义；扉页按原样逐行读取。

## 编译收敛

`xelatex-converge.sh` 是根目录 `run.sh` 调用的编译循环，只依赖 Bash 与 XeLaTeX（minted 另需 `latexminted`）：

```sh
bash scripts/xelatex-converge.sh <tex 文件> <输出目录>
```

- 两个路径都相对于项目根目录。
- 自动重复编译（至少两轮、最多八轮）直到目录与交叉引用稳定；未能收敛或没有生成有效 PDF 时失败。
- 将 XeLaTeX 输出直接打印到终端，并逐轮提示；收敛后汇总末轮日志的警告。
- 只编译、不清理：失败时辅助文件与日志都保留在输出目录。需要清理时手动删除对应输出目录。
- 使用默认的受限 shell escape；失败时返回非零。

## 修改须知

以下约定在修改脚本或网页时须保持；本目录不设长期单元测试，改动后按实际影响做针对性的临时验证。

- `site/index.html` 与 `pages.yml`：PDF 只经 Release 部署到 Pages，不提交进 Git；阅读器用浏览器自带的，不引入 PDF.js；组装写在 workflow 中，不另写脚本（均为用户确认：保持仓库与部署简单）。初始缩放沿用浏览器默认，不加整页显示之类的打开参数（用户确认）。浏览器标签页的标题由网页设为“算法竞赛小记-版本名”，不改 PDF 自身的标题（用户确认）。
- bash 3.2 兼容：`$变量名` 后紧跟中文等非 ASCII 字符时写成 `${变量名}`，否则在 UTF-8 区域设置下，bash 会把多字节字符的前几个字节读进变量名，在 `set -u` 下报 unbound variable。也不要用关联数组、`${var,,}`、`mapfile` 等 bash 4 才有的写法。
