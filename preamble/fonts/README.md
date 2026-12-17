# 单色符号字体

`NotoEmoji-Regular.ttf` 是 Noto Emoji 可变字体的 `wght=400` 静态实例，由 `preamble/shared/fonts.tex` 相对路径加载，仅供 `⭐`（U+2B50）和 `🚩`（U+1F6A9）使用。保留同目录许可文件 `OFL-NotoEmoji.txt`（SIL OFL 1.1）。

- 下载日期：2026-10-12
- 原始字体：https://github.com/google/fonts/blob/main/ofl/notoemoji/NotoEmoji%5Bwght%5D.ttf
- 许可：https://github.com/google/fonts/blob/main/ofl/notoemoji/OFL.txt
- 原始 SHA-256：`de6c18832938afc99caf132b39d6a30a19bac7f2e812e28db2535b4608d27551`
- 静态实例 SHA-256：`bb0b7c50babec65b164ff346f0a0ea1786bf306c9f08730b9410cd0237da982f`

更新字体时用 `fontTools`（原用 4.60.2）生成静态实例，避免依赖 XeLaTeX 的可变字重选择：

```python
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont
font = TTFont("NotoEmoji[wght].ttf")
font = instantiateVariableFont(font, {"wght": 400}, inplace=True)
font.save("NotoEmoji-Regular.ttf")
```

仅映射上述两个单码位，不处理复合 emoji、变体选择符或 minted 代码中的 emoji。
