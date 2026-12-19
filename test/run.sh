#!/bin/bash
# Runs the tests in headless Vim with no user config. Exits non-zero if any fail.
set -uo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
results=$(mktemp)
trap 'rm -f "$results"' EXIT

vim -Nu NONE -i NONE -n -es \
  --cmd 'set encoding=utf-8' \
  --cmd "set runtimepath^=$root" \
  --cmd "let g:snooze_test_results = '$results'" \
  -S "$root/test/runner.vim"
status=$?

cat "$results"
exit $status
