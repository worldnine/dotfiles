#!/bin/sh
# herdr 同梱の公式スキルと、dotfiles のコピーの差分を検知する。
# 使い方:
#   ./sync-check.sh       差分があれば表示して終了コード 1
#   ./sync-check.sh --update  herdr --skill で丸ごと差し替える
set -eu

dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
target="$dir/SKILL.md"

if ! command -v herdr >/dev/null 2>&1; then
  echo "herdr が見つからない。同梱スキルを取得できない。" >&2
  exit 2
fi

tmp=$(mktemp "${TMPDIR:-/tmp}/herdr-skill.XXXXXX")
trap 'rm -f "$tmp"' EXIT HUP INT TERM
herdr --skill >"$tmp" 2>/dev/null

if [ "${1:-}" = "--update" ]; then
  cp "$tmp" "$target"
  echo "更新した: $target ($(wc -l <"$target" | tr -d ' ') 行)"
  exit 0
fi

if diff -q "$tmp" "$target" >/dev/null 2>&1; then
  echo "一致: $target"
  exit 0
fi

echo "差分あり: バイナリ同梱版 ($(herdr --version 2>/dev/null | head -1)) と $target" >&2
diff "$target" "$tmp" | head -60 >&2
echo "" >&2
echo "差し替えるには: $0 --update" >&2
exit 1
