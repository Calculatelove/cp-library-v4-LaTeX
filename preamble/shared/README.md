# 共用实现

本目录存放两版复用的排版实现，由竖版、横版布局文件按依赖顺序 `\input`，入口不直接引用。

这里只放实现，不放各版参数。纸张、字号、间距、标题样式、栏距、扉页版面等参数写在各版布局文件中。修改约束、命名规则与验收范围见 `../AGENTS.md`：根据具体行为判断受影响的版本。

| 文件 | 内容 |
| --- | --- |
| `fonts.tex` | 正文与导航字体、随字体族切换的双引号分类，单色符号（⭐、🚩）映射，数学字体与 `\mathrm`，等宽与代码字体 |
| `colors.tex` | 页眉页脚灰、目录点线、代码四色、扉页文字与细框 |
| `text.tex` | 段落、列表，以及代码卡片与引用块的前后距（`book-box-spacing`） |
| `toc.tex` | 关闭标题自动编号，目录深度与书签，目录条目排版（`\BookTOCEntry`） |
| `code.tex` | Pygments 词法配色、minted 默认设置 |
| `code-card.tex` | `\InputCode` 的文件名、标题栏、图标、边框和外侧行号 |
| `titlepage.tex` | 扉页与提交信息读取（`\TitlePageReadCommit`），元信息命令（`\EnglishTitle`、`\TitlePageImage`、`\RepositoryURL`） |

## 载入顺序

需要保持的依赖：

- `toc.tex` 在载入 `fonts.tex` 之后载入，目录缩进单位按正文字体测量。
- `code.tex`、`code-card.tex` 和扉页使用 `colors.tex` 中的颜色；扉页的强调色由代码的灰蓝色派生。

## 参数

- 扉页：各版布局在载入 `titlepage.tex` 后定义 `\BookTitlePageTop`，给出书名基线距纸张顶边的距离；标题区与配图的内部间距、配图区尺寸及底部信息区距底边距离两版共用。
- 代码字号默认值见 `code.tex`；某版要不同时，在载入 `code.tex` 之后用 `\setminted{fontsize=…}` 覆盖。
- 代码卡片与引用块的前后距：各版布局在载入 `text.tex` 后调用 `\BookSetBoxSpacing{前距}{后距}` 定义 `book-box-spacing` 样式，供代码卡片与引用块使用。
- 目录字号与点线、代码配色、页眉字号等目前两版相同，直接共用。某版需要不同时，再增加参数或在该版布局中覆盖。
