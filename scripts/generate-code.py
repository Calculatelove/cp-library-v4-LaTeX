#!/usr/bin/env python3
"""以横版入口为模板，生成 build/code/main-code.tex。"""
from pathlib import Path
import re
import sys

HEADING_LEVELS = {
    'section': 1,
    'subsection': 2,
    'subsubsection': 3,
    'paragraph': 4,
    'subparagraph': 5,
}
LAYOUT_LINE = r'\input{preamble/layout-landscape.tex}'
CODE_LAYOUT_LINE = r'\input{preamble/layout-code.tex}'
BEGIN_LINE = r'\begin{document}'
EDITION_LABEL = r'\EditionLabel{代码版}'
HEADER = '% 自动生成：python3 scripts/generate-code.py'

CHAPTER_RE = re.compile(r'^\\input\{(contents/[^{}]+)\}$')
HEADING_RE = re.compile(r'^\\(section|subsection|subsubsection|paragraph|subparagraph)(?:\[[^\]]*\])?\{.+\}$')
INPUT_CODE_RE = re.compile(r'^\\InputCode(?:\[[^\]]*\])?\{[^{}]+\}\{([^{}]+)\}$')
MINTED_BEGIN_RE = re.compile(r'^\\begin\{minted\}(?:\[[^\]]*\])?\{[^{}]+\}$')
UNSUPPORTED_RE = re.compile(
    r'\\(?:(?:section|subsection|subsubsection|paragraph|subparagraph)\*'
    r'|inputminted|lstinputlisting|verb\b|include\b|input\b|iffalse\b'
    r'|begin\{(?:verbatim|lstlisting|Verbatim|comment)\})'
)


def extract_chapter(root, chapter):
    """提取一章中的代码及其所属标题，返回 (输出行列表, 引用的代码文件集合, 文件数, 内嵌数)。"""
    lines = (root / chapter).read_text(encoding='utf-8').splitlines()
    out, refs = [], set()
    stack, emitted = [], set()
    files = inline = 0

    def emit_code(lineno, raw):
        if not stack or stack[0][0] != 1:
            raise ValueError(f'{chapter}:{lineno}: 代码缺少所属一级标题')
        for _, hline, heading in stack:
            if hline not in emitted:
                out.extend([heading, ''])
                emitted.add(hline)
        out.extend([raw, ''])

    i = 0
    while i < len(lines):
        lineno = i + 1
        stripped = lines[i].strip()
        if stripped.startswith('%'):
            i += 1
            continue

        if m := HEADING_RE.match(stripped):
            level = HEADING_LEVELS[m[1]]
            while stack and stack[-1][0] >= level:
                stack.pop()
            stack.append((level, lineno, stripped))
            i += 1
            continue

        if m := INPUT_CODE_RE.match(stripped):
            path = m[1]
            if not (root / path).is_file():
                raise ValueError(f'{chapter}:{lineno}: 代码文件不存在：{path}')
            emit_code(lineno, stripped)
            refs.add(path)
            files += 1
            i += 1
            continue

        if MINTED_BEGIN_RE.match(stripped):
            block = [stripped]
            i += 1
            while i < len(lines) and lines[i].strip() != r'\end{minted}':
                block.append(lines[i])
                i += 1
            if i >= len(lines):
                raise ValueError(f'{chapter}:{lineno}: minted 未闭合')
            block.append(lines[i])
            emit_code(lineno, '\n'.join(block))
            inline += 1
            i += 1
            continue

        # 防止格式异常或不支持的命令导致标题或代码被静默忽略。
        code_part = re.split(r'(?<!\\)%', stripped, 1)[0]
        if (re.match(r'^\\(section|subsection|subsubsection|paragraph|subparagraph)\b', code_part)
                or r'\InputCode' in code_part
                or r'\begin{minted}' in code_part
                or UNSUPPORTED_RE.search(code_part)):
            raise ValueError(f'{chapter}:{lineno}: 不支持或格式异常的命令：{stripped}')
        i += 1

    return out, refs, files, inline


def generate(root=Path('.')):
    """返回 (代码版入口内容, 文件数, 内嵌数, 未收录代码文件列表)。"""
    source_lines = (root / 'main-landscape.tex').read_text(encoding='utf-8').splitlines()
    stripped_lines = [line.strip() for line in source_lines]
    if stripped_lines.count(LAYOUT_LINE) != 1 or stripped_lines.count(BEGIN_LINE) != 1:
        raise ValueError('main-landscape.tex 中布局行或 \\begin{document} 应恰好各有一行')

    out = [HEADER]
    chapters, refs = [], set()
    total_files = total_inline = 0

    for lineno, line in enumerate(source_lines, 1):
        stripped = line.strip()
        if stripped == LAYOUT_LINE:
            out.append(CODE_LAYOUT_LINE)
        elif stripped == BEGIN_LINE:
            while out and not out[-1].strip():
                out.pop()
            out.extend([EDITION_LABEL, '', line])
        elif m := CHAPTER_RE.match(stripped):
            chapter = m[1]
            if chapter in chapters:
                raise ValueError(f'main-landscape.tex:{lineno}: 章节重复：{chapter}')
            chapters.append(chapter)
            block, chapter_refs, files, inline = extract_chapter(root, chapter)
            out.extend(block)
            refs |= chapter_refs
            total_files += files
            total_inline += inline
        elif not stripped.startswith('%') and r'\input{contents/' in stripped:
            raise ValueError(f'main-landscape.tex:{lineno}: 章节引用须单独占一行：{stripped}')
        else:
            out.append(line)

    if not chapters:
        raise ValueError('main-landscape.tex 中没有章节引用')
    if total_files == 0 and total_inline == 0:
        raise ValueError('没有找到代码')

    discovered = {str(p.relative_to(root)) for p in (root / 'contents').rglob('*.tex')
                  if re.match(r'0x[0-9A-Fa-f]{2}\s', p.name)}
    for path in sorted(discovered - set(chapters)):
        print('警告：横版入口未引用章节：' + path, file=sys.stderr)

    unused = sorted(str(p.relative_to(root)) for p in (root / 'contents').rglob('*')
                    if p.is_file() and 'code' in p.parts and str(p.relative_to(root)) not in refs)

    collapsed = []
    for line in out:
        if line == '' and collapsed and collapsed[-1] == '':
            continue
        collapsed.append(line)
    return '\n'.join(collapsed).rstrip('\n') + '\n', total_files, total_inline, unused


def main():
    try:
        result, files, inline, unused = generate()
        destination = Path('build/code/main-code.tex')
        destination.parent.mkdir(parents=True, exist_ok=True)
        destination.write_text(result, encoding='utf-8')
        print(f'合计：文件 {files}，内嵌 {inline}')
        for path in unused:
            print('未收录（正文未引用）：' + path)
    except (ValueError, OSError) as e:
        print(f'生成失败：{e}', file=sys.stderr)
        return 1
    return 0


if __name__ == '__main__':
    sys.exit(main())
