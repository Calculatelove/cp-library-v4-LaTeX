#!/usr/bin/env bash
# 从项目根目录构建整书 PDF；用法：./run.sh [portrait|landscape]，默认构建两版。
set -euo pipefail
SECONDS=0

check_entries() {
    local portrait_layout='\input{preamble/layout-portrait.tex}'
    local landscape_layout='\input{preamble/layout-landscape.tex}'
    local portrait_count landscape_count
    portrait_count="$(grep -cxF "$portrait_layout" main-portrait.tex || true)"
    landscape_count="$(grep -cxF "$landscape_layout" main-landscape.tex || true)"
    if (( portrait_count != 1 || landscape_count != 1 )); then
        printf '入口检查失败：main-portrait.tex 与 main-landscape.tex 必须各自恰好引用一次对应布局文件。\n' >&2
        exit 1
    fi
    if ! diff -u \
        <(sed 's|^\\input{preamble/layout-portrait\.tex}$|\\input{preamble/layout-landscape.tex}|' main-portrait.tex) \
        main-landscape.tex >&2; then
        printf '入口检查失败：main-portrait.tex 与 main-landscape.tex 除布局行外不一致。\n' >&2
        exit 1
    fi
}

usage() {
    printf '用法：./run.sh [portrait|landscape]\n' >&2
    exit 1
}

case "$#" in
    0)
        check_entries
        targets=(portrait landscape)
        ;;
    1)
        case "$1" in
            portrait|landscape) targets=("$1") ;;
            *) usage ;;
        esac
        ;;
    *) usage ;;
esac

commit_info="$(bash scripts/commit-info.sh)"
if [[ "${commit_info##*$'\n'}" == dirty ]]; then
    printf '提示：build/ 以外有未提交修改，扉页将标注“含未提交修改”。\n' >&2
fi

build_target() {
    local target="$1"
    local job="main-$target" output_dir="build/$target"

    mkdir -p "$output_dir"
    if [[ -n "$commit_info" ]]; then
        printf '%s\n' "$commit_info" > "$output_dir/$job.commit"
    else
        rm -f "$output_dir/$job.commit"
    fi

    bash scripts/xelatex-converge.sh "$job.tex" "$output_dir"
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
    esac
    summary+=$'\n'"- ${label}：$(format_duration "$elapsed")（build/main-${target}.pdf）"
done

printf '\n构建完成，总耗时：%s%s\n' "$(format_duration "$SECONDS")" "$summary"
