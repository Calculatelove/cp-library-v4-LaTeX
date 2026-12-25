# 正文写作约定

适用于 `contents/` 中的章节、代码与图片。转换博客用 Markdown 时另读 [convert-markdown/README.md](convert-markdown/README.md)（本地目录，被 Git 忽略）；转换兼容处理只作用于 Markdown 输出，不回改源稿。

## 保真

- 不润色、纠错、增删、概括、翻译或重排原文（含数学结论、标点、代码、注释、文件名与“待填坑。”等占位）；疑似错误单独报告。
- 不自行加“定义”“定理”“证明”“注意”等标签，不把高亮改成定理环境。
- 只改写法时不动内容；分不清某个符号是标记还是字面内容时，先看上下文，仍有歧义再问。

## 章节文件

- 每个编号对应一个文件 `contents/0xP0 类名/0xPQ 类名 主题.tex`，只写正文。
- 通常每个文件只有一个一级标题。`0x34` 在同一文件中按质数、约数、取整、同余分为四章，标签依次为 `sec:0x34a` 至 `sec:0x34d`。
- 新增章节时同时加入 `main-portrait.tex` 与 `main-landscape.tex`。

## 标题

- 层级依次为 `\section`、`\subsection`、`\subsubsection`、`\paragraph`、`\subparagraph`。
- 导言区已关闭自动编号，编号写在标题文字里；次级标题不加编号。
- 一级标题写成 `\section{0x31\ 数学\ 多项式}`，下一行紧跟 `\label{sec:0x31}`。汉字之间写 `\ `（xeCJK 会吃掉汉字间的普通空格）；数字、拉丁字母与汉字之间 xeCJK 会自动加间距。
- 需要内部链接时给目标标题加含编号的唯一标签（如 `\label{sec:0x11-common-formulas}`），链接用 `\hyperref[标签]{原文链接文字}`，不用 `\ref`。

## 正文

- 空行分段，不写 `\par`；段内显式换行用 `\newline{}`，不用 `\\`。
- 粗体 `\textbf{…}`，强调 `\emph{…}`，删除线（如“待填坑。”）`\sout{…}`；空章节和只有名称的条目保留。
- 高亮 `\Highlight{…}` 为不可拆分的短语框，可含粗体与行内公式；较长时注意横版是否溢出。
- 颜色 `\textcolor{red}{…}`，作用范围不扩大到后文；公式内已有的 `{\color{…}…}` 原样保留。
- 列表用 `itemize` / `enumerate`，需保留字面序号时写 `\item[3.]`。内部每层缩进 4 空格（含段落与公式）；子列表起止与外层 `\item` 对齐，内部再缩进一级。
- 引用块用 `quoteblock` 环境，不用标准 `quote`。
- 分隔线 `\Separator{}`；链接 `\href{地址}{显示文字}`，裸地址 `\url{…}`。
- 表格参照 `0x11 基础 Misc.tex` 的常用常数表；脚注等未用过的写法先确认。

## 特殊字符与标点

- 普通文本转义：`\#`、`\$`、`\%`、`\&`、`\_`、`\{`、`\}`、`\textasciitilde{}`、`\textasciicircum{}`、`\textbackslash{}`；不换行空格用 `~`。
- 中英文标点、全半角括号、引号、大小写和 `...` 原样保留，不改 `\ldots` 或替换引号、连接号。

## 数学

- 行内 `$…$`；行间写成三行（`\[`、内容、`\]` 各占一行），不用 `equation`、`align` 等编号环境，原有 `\tag{…}` 保留。
- `\[` 紧接引出它的那一行（正文、`\item` 或标题），**前面不空行**——空行会另起一段并排出看不见的空行，导致公式上方空白偏大甚至与引出行分页。`\]` 后按段落关系决定是否空行。
- 顶层有 `\\` 无 `&` 时包 `gathered`，有 `&` 时包 `aligned`；已有 `aligned`、`cases` 或矩阵环境时不再包。
- 二元运算符与关系符两侧留空格（`\sum_{i = 1}^n`、`n + 1`），复杂度写 `\mathcal{O}(…)`；已有 `O(…)`、`\mathrm` 等写法不统一改写。
- 集合写 `\mathbb{N}`、`\mathbb{Z}`、`\mathbb{R}`，不建别名。`\mathrm` 可直接作上下标（`^\mathrm{mid}`），导言区已兼容。

## 图片

放在所属大类的 `figures/`，居中并按 `\textwidth` 比例给宽度（双栏按当前栏宽解释），不加图题、编号或浮动体，原始来源写在注释里：

```latex
% 原 HTML：<img src="https://…/tw7xcqnu.png" style="zoom:50%;" />
\begin{center}
\includegraphics[width=0.6\textwidth]{contents/0x30 数学/figures/0x34 rho 形图.png}
\end{center}
```

## 行内代码与代码块

- 行内代码用 `\texttt{…}`（按上文转义，如 `\texttt{std::stable\_sort()}`）；含连续空格或较多特殊字符时可用 `\verb`。
- 有对应文件时写 `\InputCode{0x11 日期公式.cpp}`，只填真实文件名（含编号和扩展名）。从当前章节所在目录的 `code/` 下读取文件，扩展名去掉开头的点作为 minted 语言。
- 默认显示文件名，另需显示名时写 `\InputCode[显示名]{文件名}`。正文不重复写文件名，也不加引出冒号。
- 无对应文件：`\begin{minted}{cpp}`……`\end{minted}`，原样保留缩进与 Makefile 制表符。
- 语言标识用 `cpp`、`bash`、`make`、`python`；不开启 `mathescape`、`texcomments`、`escapeinside`。
- 引用文件前核对版本一致；已有内嵌代码不自动改为文件引用。

## 代码风格

新写或按要求改写 C++ 代码时沿用以下习惯（`code/` 文件与内嵌代码一致）；已有代码不为统一风格而修改。

### 格式

- 缩进 4 空格；左大括号不换行，`} else {` 写在同一行。
- 跨行循环体与分支加大括号；短语句可与 `if`、`for`、`while` 写在一行不加括号，如 `if (n == 0) return 1;`。
- `if`、`for`、`while` 后空一格；二元运算符、赋值、三目运算符两侧及逗号后留空格；`++`、`--` 与操作数之间也空一格，如 `i ++`、`stk[++ top]`。
- 运算符重载写 `operator + (`，lambda 写 `[&] (int x)`，模板写 `template <class T>`；`&`、`*` 贴变量名（`int &x`、`const char *s`）。
- 同一步操作用逗号连成一句（`l = i, r = i + x - 1;`）；固定搭配写在一行（`int u = q.front(); q.pop();`）。

### 语言与惯用写法

- GCC + C++23（见 `0x11 基础 Misc.tex` 的 `CXXFLAGS`），可用 `<=>`、`.contains()`、`const auto &` 形参、结构化绑定、`std::__lg`、`__builtin_popcount`、`__int128`；递归 lambda 写 `std::function<…> f = [&] (…) {…}`。
- 标准库名一律带 `std::`，不写 `using namespace std`；`sqrt`、`memset`、`getchar` 等 C 函数不带。类型别名用 `using`（`i64`、`i128`），常量用 `const`，少用宏。
- 取模值存 `int`，乘法写 `1ll * a * b % mod`；加减乘取负规范化用 `0x11 取模.cpp` 的 `add`、`dec`、`mul`、`neg`、`norm`，求逆写 `qpow(x, mod - 2, mod)`。
- 布尔值写 `0`、`1`；最低位 `& 1`，中点 `(l + r) >> 1`，线段树左右儿子 `p * 2`、`p * 2 + 1`；判非空 `while (q.size())`，判空 `if (b.empty())`。

### 组织

- `code/` 中是笔记片段，直接使用缺省源、`0x11 取模.cpp` 定义与 `N`、`n`、`a[]` 等外部变量，不为了能单独编译而修改。
- trie、自动机、可持久化结构等节点池写成 `namespace`，静态数组 `t[]` 配 `nodeCount`、`newnode()`、`init()`。`newnode()` 按字段含义初始化，根编号固定时在 `init()` 里注明（`// 根节点为 1`）。
- 只需按成员顺序赋初值的 `struct` 用聚合初始化，如 `Func(0, inf)`，省去手写构造函数。需要默认值时可用一个带默认参数的构造函数，如 `frac(i64 _p = 0, i64 _q = 1) : p(_p), q(_q) {}`。
- 带预处理的工具写成 `struct`，含 `X() {}` 与 `X(参数) { init(参数); }`，需要时紧跟全局实例（`} bc;`）。数学对象（`poly`、`frac`、`point`）重载运算符。
- `int`、`i64` 等作为输入时按值传，原地修改时用引用，如 `add(int &x, int y)`。大对象只读时用 `const` 引用。`conv` 需要修改副本，`std::vector` 按值传，`dft` 原地变换则按引用传。
- 字符串算法多写 `auto f(const auto &s)` 返回 `std::vector`。

### 命名

- 函数名多为全小写短词（`init`、`build`、`ask`、`upd`、`extend`）；多词时小驼峰（`findPrimitiveRoot`）与下划线（`build_fail`）都用，派生变体常加下划线后缀（`kmp_match`、`mul_bf`）。
- 数学对象类型名小写（`poly`、`point`），数据结构大驼峰（`SparseTable`、`MaxFlow`），命名空间用简称（`SAM`、`AC`、`trie`）。
- 常见单字母变量：`p`、`q` 节点，`u`、`v` 点，`l`、`r`、`mid` 区间，`fact`、`facv` 阶乘与阶乘逆元。常量用 `mod`、`N`、`SIZE`，数组上限留余量（如 `1000100`）。

### 注释与文件

- 中文注释：`//` 后空一格，行尾注释与代码间空一格，中英文与数字间加空格，句末不加句号。
- 文件开头一般写一行算法名，默认约定写括号里（`// 凸包（默认：逆时针）`）。
- 按需注明数组含义、下标起点、按题目调整的量、前置条件与变体改法；备选实现与 `assert` 可注释保留。
- 文件末尾不加换行；改已有文件时保留原换行符，新文件用 LF。

## 路径

- 相对项目根目录，保留真实文件名（中文、空格、全角括号、大小写）；路径不转义，下划线写 `_`。
- 只改文件名大小写时用 `git mv -f`，否则 macOS 下 Git 不会记录。
