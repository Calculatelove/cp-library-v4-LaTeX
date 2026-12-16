#!/usr/bin/env bash
# 用 XeLaTeX 反复编译 .tex 至目录与交叉引用稳定，并汇总末轮警告。
# 用法：scripts/xelatex-converge.sh [--quiet] [--strict] <tex 文件> <输出目录>
set -euo pipefail

quiet=false
strict=false
while (( $# > 0 )); do
    case "$1" in
        --quiet) quiet=true; shift ;;
        --strict) strict=true; shift ;;
        *) break ;;
    esac
done

source_file="$1"
output_dir="$2"
job="$(basename -- "$source_file" .tex)"
log="$output_dir/$job.log"
console="$output_dir/$job-console.txt"
cmd=(xelatex -interaction=nonstopmode -halt-on-error -file-line-error -output-directory="$output_dir" "$source_file")

mkdir -p "$output_dir"

max_passes=8
prev_state=''
converged=false
for ((pass = 1; pass <= max_passes; pass++)); do
    if [[ "$quiet" == true ]]; then
        if ! "${cmd[@]}" > "$console" 2>&1; then
            tail -40 "$console" >&2
            printf '\n%s 编译失败，请检查 %s。\n' "$job" "$log" >&2
            exit 1
        fi
    else
        printf '\n正在编译 %s（第 %s/%s 轮）……\n' "$source_file" "$pass" "$max_passes"
        if ! "${cmd[@]}"; then
            printf '\n%s 编译失败，请检查 %s。\n' "$job" "$log" >&2
            exit 1
        fi
    fi

    state=''
    for ext in aux toc out lof lot; do
        if [[ -f "$output_dir/$job.$ext" ]]; then
            state+="$(cksum "$output_dir/$job.$ext")"$'\n'
        fi
    done

    # minted 首轮可能只输出占位，至少编译两轮。
    if (( pass >= 2 )) && [[ "$state" == "$prev_state" ]] &&
        ! grep -Eq 'Rerun to get|Rerun LaTeX|Please rerun LaTeX|Label\(s\) may have changed' "$log"; then
        converged=true
        break
    fi
    prev_state="$state"
done

if [[ "$converged" != true ]]; then
    printf '\n%s 编译 %s 轮后仍未稳定，请检查 %s。\n' "$job" "$max_passes" "$log" >&2
    exit 1
fi
if [[ ! -s "$output_dir/$job.pdf" ]]; then
    printf '\n未生成非空 PDF：%s/%s.pdf。\n' "$output_dir" "$job" >&2
    exit 1
fi

count() { grep -cE "$1" "$log" || true; }
overfull=$(count '^Overfull \\[hv]box')
underfull=$(count '^Underfull \\[hv]box')
missing=$(count 'Missing character:')
fonts=$(count 'Font shape .*undefined|Some font shapes were not available')
others="$(grep -oE '^(Package [A-Za-z0-9_.-]+|Class [A-Za-z0-9_.-]+|LaTeX) Warning' "$log" |
    sed -E 's/^(Package|Class) //; s/ Warning$//' | sort | uniq -c |
    awk '{ printf "%s%s %s", (NR > 1 ? "，" : ""), $2, $1 }' || true)"

summary="Overfull ${overfull}，Underfull ${underfull}，缺字 ${missing}，字体替换 ${fonts}"
if [[ -n "$others" ]]; then
    summary+="；其他：${others}"
fi

if [[ "$strict" == true ]] &&
    grep -Eq 'Missing character:|Overfull|Font shape .*undefined|Some font shapes were not available|headheight is too small' "$log"; then
    printf '%s：日志检查未通过（%s），请检查 %s。\n' "$job" "$summary" "$log" >&2
    exit 1
fi

if [[ "$quiet" == true ]]; then
    printf '%s：%s 轮收敛（%s）\n' "$job" "$pass" "$summary"
else
    printf '\n目录与交叉引用已稳定（共 %s 轮）。\n末轮警告：%s\n' "$pass" "$summary"
fi
