#!/usr/bin/env bash
# 从项目根目录构建整书 PDF；用法：./run.sh [portrait|landscape|code|all]，默认 portrait。
set -euo pipefail
SECONDS=0

case "${1:-portrait}" in
    portrait|landscape|code) targets=("${1:-portrait}") ;;
    all) targets=(portrait landscape code) ;;
    *)
        printf '用法：./run.sh [portrait|landscape|code|all]\n' >&2
        exit 1
        ;;
esac

if [[ "${1:-}" == code || "${1:-}" == all ]]; then
    python3 scripts/generate-code.py
fi

commit_info="$(bash scripts/commit-info.sh)"
if [[ "${commit_info##*$'\n'}" == dirty ]]; then
    printf '提示：build/ 以外有未提交修改，扉页将标注“含未提交修改”。\n' >&2
fi

build_target() {
    local target="$1"
    local job="main-$target" output_dir="build/$target"
    local source_file="$job.tex"
    if [[ "$target" == code ]]; then
        source_file="$output_dir/$job.tex"
    fi

    mkdir -p "$output_dir"
    if [[ -n "$commit_info" ]]; then
        printf '%s\n' "$commit_info" > "$output_dir/$job.commit"
    else
        rm -f "$output_dir/$job.commit"
    fi

    bash scripts/xelatex-converge.sh "$source_file" "$output_dir"
    mv -f "$output_dir/$job.pdf" "build/$job.pdf"
}

format_duration() {
    local s="$1"
    if (( s >= 60 )); then
        printf '%d 分 %d 秒' $((s / 60)) $((s % 60))
    else
        printf '%d 秒' "$s"
    fi
}

summary=''
for target in "${targets[@]}"; do
    started=$SECONDS
    build_target "$target"
    elapsed=$((SECONDS - started))
    case "$target" in
        portrait) label=竖版 ;;
        landscape) label=横版 ;;
        code) label=代码版 ;;
    esac
    summary+=$'\n'"- ${label}：$(format_duration "$elapsed")（build/main-${target}.pdf）"
done

printf '\n构建完成，总耗时：%s%s\n' "$(format_duration "$SECONDS")" "$summary"
