#!/usr/bin/env bash
# examples/*.lisp を SBCL で実行し、tests/expected/*.out と照合する。
set -eu

cd "$(dirname "$0")/.."

if ! command -v sbcl >/dev/null 2>&1; then
  echo "sbcl が見つかりません" >&2
  exit 1
fi

tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT

fail=0
count=0

for f in examples/*.lisp; do
  name=$(basename "$f" .lisp)
  expected="tests/expected/$name.out"
  count=$((count + 1))

  if [ ! -f "$expected" ]; then
    echo "FAIL: $f (期待値 $expected がありません)" >&2
    fail=1
    continue
  fi

  if ! sbcl --script "$f" > "$tmp" 2>&1; then
    echo "FAIL: $f (実行エラー)" >&2
    cat "$tmp" >&2
    fail=1
    continue
  fi

  if diff -u "$expected" "$tmp" >/dev/null; then
    echo "ok: $name"
  else
    echo "FAIL: $name" >&2
    diff -u "$expected" "$tmp" >&2 || true
    fail=1
  fi
done

echo "$count ファイルを確認しました"
exit "$fail"
