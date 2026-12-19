#!/bin/bash
# Tests bin/snooze with a stand-in `vim` that prints the arguments it gets.
set -uo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
fails=0

check() {
  if [[ $2 == "$3" ]]; then
    echo "ok   $1"
  else
    echo "FAIL $1"
    echo "     expected: $2"
    echo "     actual:   $3"
    fails=$((fails + 1))
  fi
}

mkdir -p "$work/bin" "$work/home" "$work/notes dir"
printf '#!/bin/bash\nprintf "%%s\\n" "$@"\n' >"$work/bin/vim"
chmod +x "$work/bin/vim"
run() { HOME="$work/home" PATH="$work/bin:/usr/bin:/bin" "$root/bin/snooze" "$@"; }

check "--path defaults to ~/todo.md" "$work/home/todo.md" "$(run --path)"
check "--path honors SNOOZE_FILE" "$work/notes dir/tasks.md" "$(SNOOZE_FILE="$work/notes dir/tasks.md" run --path)"
check "opens the file in vim, spaces and all" "$work/notes dir/tasks.md" "$(SNOOZE_FILE="$work/notes dir/tasks.md" run | tail -1)"
check "sets the snooze filetype" "1" "$(run | grep -c 'set filetype=snooze')"
out=$(SNOOZE_FILE="$work/missing/todo.md" run 2>&1); status=$?
check "missing folder is an error" "1:1" "$status:$(grep -c "doesn't exist" <<<"$out")"
check "SNOOZE_VIM adds its arguments" "-u|/my/vimrc|-c" "$(SNOOZE_VIM="vim -u /my/vimrc" run | head -3 | paste -sd'|' -)"
run --bogus >/dev/null 2>&1; status=$?
check "unknown option exits 2" "2" "$status"

echo
if [[ $fails == 0 ]]; then echo "All CLI tests passed."; else echo "$fails CLI tests failed."; exit 1; fi
