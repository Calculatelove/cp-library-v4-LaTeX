#!/usr/bin/env bash
# 不带参数时编译常用样张，也可指定样张名。
# 每份样张由 scripts/xelatex-converge.sh 编译至收敛，并严格检查日志；产物在 preamble/tests/build/landscape/。
set -euo pipefail
cd "$(dirname "$0")/../../.."
if (( $# == 0 )); then
    set -- titlepage toc-layout code-cards flow interfaces
fi
for test in "$@"; do
    bash scripts/xelatex-converge.sh --quiet --strict \
        "preamble/tests/landscape/$test.tex" preamble/tests/build/landscape
done
