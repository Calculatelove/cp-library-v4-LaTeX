# 项目协作约定

本文件每次会话自动载入，只放全局规则。子目录的规则与说明不会自动载入，按“任务导航”主动读取。

## 项目目标

C.L. 的算法竞赛第四版笔记，已由 Markdown 迁移为 LaTeX，内容侧重结论、Trick 与代码模板。正文与代码由用户撰写，agent 协助排版、构建与检查。同一套正文输出三版：竖版（A4 纵向单栏）、横版（A4 横向双栏）、代码版（只收录代码及其所属标题，版式同横版）。

## 维护原则（用户确认）

这是个人维护的轻量级算法竞赛笔记。追求成品的精致，允许实现的朴素。优先选直接、易读、好改的写法，可以依赖现有环境和写作约定，约定不满足时可以直接报错。等有实际需求再做抽象、兼容或兜底。改动聚焦当前任务，按需补充测试和文档，不顺带扩大重构范围。

## 操作边界

- 不改动正文表述：不润色、纠错、增删、概括、翻译或重排正文、公式、代码、注释与文件名；疑似错误单独报告。只在用户要求时修改正文。
- 根目录 `README.md` 由用户维护，不要修改。
- 不擅自提交或推送。
- 修改前查看实际文件与未提交的改动；不覆盖用户的整理或清空，不擅自恢复历史实现。
- 用户确认过的规则持续有效。有不确定之处一次只问一个问题；普通实现选择在授权范围内自主决定。
- 术语：印书名、作者的第一页称“扉页”（title page，文件与宏名用 `titlepage`）；“封面”专指外封，项目暂无外封。
- 不使用 superpowers 插件，不建 `docs/` 设计稿或实施计划。

## 关键结构

- 入口：`main-portrait.tex`、`main-landscape.tex` 手写，除布局一行外逐行相同。代码版入口由 `scripts/generate-code.py` 在构建时以横版为模板生成到 `build/code/main-code.tex`，不手改、不入 Git（用户确认）。
- 入口只含：不带排版选项的文档类声明；依次 `\input` 的 `preamble/packages.tex`、`preamble/layout-<版本>.tex`、`preamble/mystyle.tex`；标题、作者、日期、英文书名、扉页配图等元信息；`\maketitle`、`\tableofcontents` 与章节。某版确需不同的设置放进该版布局。
- 正文：章节在 `contents/0xP0 类名/`，代码在各大类的 `code/`，图片在 `figures/`；章节文件只含正文。
- 导言区：各版参数在 `layout-<版本>.tex`，三版共用的实现在 `preamble/shared/`，四个自定义接口在 `mystyle.tex`。
- 不创建 `setup.tex`、合并各版参数的 `layout-common.tex`、`contents/chapters.tex`、`contents/code-index.tex` 或顶层的 `tests/` 目录（工具测试在 `scripts/tests/`，样张在 `preamble/tests/`），也不加 `\InputChapter` 之类的封装；`contents/` 下不建 README 等说明文件。
- 从根目录编译，路径一律相对项目根目录；保留真实文件名，包括中文、空格与大小写。
- 产物在被 Git 忽略的 `build/`：最终 PDF 在顶层，辅助文件在 `<版本>/`；PDF 由用户提交后自行编译，发布到 GitHub Release。
- 网页：`site/index.html`，由 `.github/workflows/pages.yml` 连同最新 Release 的三版 PDF 部署到 GitHub Pages；PDF 不提交进 Git。

## 任务导航

| 要改的内容 | 先读 |
| --- | --- |
| `contents/` 中的正文、代码或图片 | `WRITING.md` |
| 将 LaTeX 笔记转换为博客用 Markdown | `WRITING.md`、[convert-markdown/README.md](convert-markdown/README.md)（本地转换工作区，被 Git 忽略） |
| `preamble/` 中的排版 | `preamble/AGENTS.md`、`preamble/README.md`；改 `shared/` 另读 `preamble/shared/README.md` |
| 样张与 PDF 目视检查 | `preamble/tests/README.md` |
| 构建、生成与检查脚本 | `scripts/README.md` |
| `site/` 网页与 Pages 部署 | `scripts/README.md` |
| 扉页配图、项目内字体 | `assets/README.md`、`preamble/fonts/README.md` |

## 验证入口

- `scripts/check.sh`：单元测试，含手写入口一致性和代码版收录检查；每次改动后运行。
- `scripts/check.sh --full`：另编译常用样张并检查日志，PDF 以目视验收为主（用户确认），不重建整书。
- `./run.sh [portrait|landscape|code|all]`：构建整书，默认竖版；结束时打印末轮警告汇总。用法见 `scripts/README.md`；排版改动按 `preamble/AGENTS.md` 的分级范围验收。
- 不用根目录单轮 XeLaTeX 代替脚本，以免污染根目录或留下未收敛的产物。依赖 XeLaTeX 与 `latexminted`，不开启不受限 shell escape。
- 用户的终端是 UTF-8 区域设置，脚本由 macOS 自带的 bash 3.2 执行；agent 的终端若是 C 区域设置，验证时加 `LC_ALL=zh_CN.UTF-8`。
- 编译通过不等于验收通过，还要检查 PDF 的标题、颜色范围、缺字、溢出、代码内容与跨页。汇报时分清已完成、未实现、未验证。

## 维护约定

- 手册是操作指南，回答改哪里、如何运行、如何验收与常见问题；不作为配置副本、现状清单或工作记录（用户确认：减少维护联动）。
- 全局行为边界放本文件，排版边界放 `preamble/AGENTS.md`，正文写法放 `WRITING.md`；操作方法放对应 README，局部实现原因放源码注释，历史过程交给 Git。同一说明只维护一处，其他地方按需链接。
- 具体配置以源码为准，不重复记录视觉参数。不在文档、注释或生成文件里写随正文变化的页数、警告数量与位置、章节数、来源行号（用户确认：正文几乎每次提交都在变，这类内容很快失效），也不写测得耗时。操作必需的格式、依赖、资源来源与许可可以保留。
- 只有使用方式、修改入口、必要约束或故障处理改变时才更新手册。普通视觉调整、内部重构和测试增补不自动要求更新文档；改变了文档承诺的行为或用户确认的决定时，同步原位更新。
- 用户确认的设计决定保留为简短约束，标明“用户确认”，必要时附一句理由。精简不得改变决定含义或降低验收要求；否决方案仅在容易再次误用时简述，不保留完整讨论和调试过程。
- 测试手册只说明选择、运行和必要的人工检查，不复述断言、资源清单或逐页安排。验证命令、结果、自动与人工检查范围及未验证部分写在回复中，不写入手册（用户确认：减少逐次维护成本）；实际影响使用的已知限制保留。
- 文档按操作需要设置，不因新增目录、脚本或测试自动新增 README；简单目录由上级简述（用户确认）。不为这些编辑原则新增专用检查工具。
- 原位修改并删除失效内容，不追加完成记录，不用“本轮、本次、当时、仍为”等相对说法。
- AGENTS.md 保持简短、不重复。Codex 默认以 32 KiB 的 `project_doc_max_bytes` 预算合并载入项目根目录到工作目录路径上的规则，超出部分会被截断；根文件与适用子目录规则合计应在此预算内。取消根文件单独的体量目标，不设专用检查（用户确认：靠简短与去重控制体量）。
