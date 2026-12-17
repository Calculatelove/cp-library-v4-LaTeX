# 项目协作约定

这是 C.L. 个人维护的算法竞赛第四版笔记（LaTeX），以结论、Trick 与代码模板为主。正文与代码由用户撰写，AI 协助排版、构建与检查。同一套正文输出两版：竖版 `portrait`（A4 纵向单栏）与横版 `landscape`（A4 横向双栏）。项目运行在固定 macOS 环境，所有脚本和编译均从项目根目录执行。

## 维护风格与协作

- **个人自用，追求成品精致、允许实现朴素**：优先采用直接、易读、好改的写法；可以依赖现有环境、目录结构、加载顺序和写作习惯，允许合理硬编码和少量重复，约定不满足时直接报错，不为假想需求提前设计抽象、兼容或兜底机制。
- **聚焦当前任务**：改动围绕目标进行，不顺带扩大重构范围；具体参数和实现以源码为准，仅在使用方式、入口或必要约束变化时同步更新文档，不把随正文变化的页数、警告数或验证记录写入文档。
- **决策分工**：普通技术与实现选择由 AI 自主决定；涉及实际功能取舍、使用习惯、视觉效果、正文接口、个人偏好或重要设计决定时，先与用户讨论，有不确定之处一次只问一个问题。

## 操作边界

- **正文保护**：除非用户明确要求，不改动 `contents/` 下的正文、公式、代码、注释、图片与文件名（不润色、纠错、增删、概括、翻译或重排）；疑似错误单独报告。
- **文档与 Git**：根目录 `README.md` 由用户维护，不要修改；不擅自 `git commit` 或 `git push`。
- **工作区保真**：修改前先查看实际文件与未提交改动；以当前工作区为准，不覆盖用户修改，不擅自恢复已撤下的历史实现。
- **工作方式**：不使用 superpowers 插件，不建 `docs/` 设计稿、实施计划或过程记录；不维护独立测试框架与常驻样张体系。
- **术语**：印书名、作者的第一页称“扉页”（`titlepage`）；“封面”专指外封（项目暂无外封）。

## 项目结构与约定

- **双入口**：`main-portrait.tex` 与 `main-landscape.tex` 手写维护，除布局一行外逐行相同；只放文档类声明、依次 `\input` 的三个导言区文件（`packages.tex`、`layout-<版本>.tex`、`mystyle.tex`）、书籍元信息、`\maketitle`、`\tableofcontents` 与章节引用。
- **导言区**（`preamble/`）：
  - `packages.tex` 维护宏包与加载顺序；`layout-<版本>.tex` 放各版参数与专用行为。
  - `shared/` 放两版共用实现，各版差异通过参数或在各自布局中覆盖，不在共用文件里按版本分支。
  - `mystyle.tex` 提供 `\Highlight`、`\InputCode`、`quoteblock`、`\Separator` 四个自定义接口；新增接口或改变视觉效果须先经用户确认。
  - 字体缺失时直接报错，不静默替换、不复制字体或硬编码系统字体路径；若 macOS 沙箱挡住系统字体服务，换到可访问系统字体的环境编译，不为此改换字体。
- **正文与资源**：章节在 `contents/0xP0 类名/`（只含正文），代码在各大类 `code/`，图片在 `figures/`；路径相对项目根目录，保留真实文件名（含中文、空格与大小写）。
- **保持结构简洁**：不引入 `setup.tex`、`layout-common.tex`、`contents/chapters.tex`、`tests/` 或 `\InputChapter` 等额外封装，也不在 `contents/` 下建说明文件。
- **构建与发布**：产物在被 Git 忽略的 `build/`（最终 PDF 在顶层，辅助文件在 `build/<版本>/`）；PDF 不提交进 Git，由用户自行编译并发布到 GitHub Release，网页 `site/index.html` 由 `.github/workflows/pages.yml` 连同最新 Release 的两版 PDF 部署到 GitHub Pages。

## 按需查阅

- 修改 `contents/` 中的正文、代码或图片：`WRITING.md`
- 将 LaTeX 笔记转换为博客用 Markdown：`WRITING.md`、[convert-markdown/README.md](convert-markdown/README.md)（本地工作区，被 Git 忽略）
- 扉页配图与项目内单色符号字体：`preamble/shared/titlepage.tex`、`preamble/fonts/README.md`
- 构建脚本、网页与 Pages 部署：`run.sh`、`scripts/`、`site/index.html`、`.github/workflows/pages.yml`

## 构建与验证

- **构建入口**：从根目录运行 `./run.sh [portrait|landscape]`（无参数默认依次构建两版，并在编译前检查两入口除布局行外一致；指定 `portrait` 或 `landscape` 时单独构建对应版本）。依赖 XeLaTeX 与 `latexminted`，由 macOS 自带 bash 3.2 执行，**不开启不受限 `-shell-escape`**；不用根目录单轮 `xelatex` 替代脚本。终端为 C 区域设置时加 `LC_ALL=zh_CN.UTF-8`。
- **按影响验证**：排版改动根据实际影响选择对应版本构建整书（修改共用文件本身不强制两版同时构建）；需要局部反复预览时可在 `build/` 下构造临时样张，用完不长期保留。升级 `minted`、Pygments 或 TeX Live 时，先删除 `build/` 下输出目录中的 `_minted*` 缓存再重建。
- **验收与汇报**：编译通过不等于验收通过，需查看末轮警告汇总并目视检查受影响 PDF 页面（标题、颜色作用范围、缺字、重叠、溢出、代码内容及跨页/跨栏）。汇报时明确区分已完成、未实现和未验证的部分。
