#!/usr/bin/env bash
# 输出扉页使用的四行提交信息：提交日期、短哈希、提交说明首行、clean 或 dirty。
set -euo pipefail

info="$(git log -1 --format='%cd%n%h%n%s' --date=format:%Y-%m-%d HEAD 2>/dev/null || true)"
[[ -n "$info" ]] || exit 0

if [[ -n "$(git status --porcelain --untracked-files=normal -- . ':(exclude)build')" ]]; then
    printf '%s\ndirty\n' "$info"
else
    printf '%s\nclean\n' "$info"
fi
