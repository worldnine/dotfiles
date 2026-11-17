#!/bin/sh
# 各ハーネスの指示ファイルにある「他のエージェントに作業を振るとき」節が
# 同じ文面かどうかを検査する。片方だけ直して食い違うのを防ぐ。
# 使い方: ./check-agent-rules.sh   （食い違いがあれば差分を出して exit 1）
set -eu

dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
files="pi/AGENTS.md claude/.claude/CLAUDE.md codex/.codex/AGENTS.md gemini/.gemini/GEMINI.md"
heading="## 他のエージェントに作業を振るとき"

tmp=$(mktemp -d "${TMPDIR:-/tmp}/agent-rules.XXXXXX")
trap 'rm -rf "$tmp"' EXIT HUP INT TERM

first=""
for f in $files; do
  path="$dir/$f"
  [ -f "$path" ] || { echo "見つからない: $path" >&2; exit 2; }
  out="$tmp/$(echo "$f" | tr '/' '_')"
  awk -v h="$heading" '
    $0 == h { inside = 1; print; next }
    inside && /^## / { exit }
    inside { print }
  ' "$path" | sed -e '/^$/d' >"$out"
  if [ ! -s "$out" ]; then
    echo "節が見つからない: $path ($heading)" >&2
    exit 2
  fi
  if [ -z "$first" ]; then
    first="$out"
  elif ! cmp -s "$first" "$out"; then
    echo "食い違い: $path" >&2
    diff -u "$first" "$out" | head -40 >&2
    exit 1
  fi
done

echo "一致: $(echo "$files" | wc -w | tr -d ' ')ファイルの委譲規約"
