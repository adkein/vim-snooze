# vim-snooze

A todo list for Vim kept as plain markdown, one heading per day. Anything you don't get to, you snooze to a later day with one keystroke.

```markdown
## 2026-12-21 Mon

* ^ Renew passport

## 2026-12-19 Sat

* ^ Call the bank
* ~ Draft the newsletter
* v Tidy the garage
* . Pay rent
* x Return the library book
```

- **Newest day at the top.** Today sits near the top of the file and the past scrolls away below.
- **Priorities** are the character after `* `: `^` urgent, `~` soon, `v` whenever, `.` done, `x` dropped. They're drawn as colored squares, and each day keeps its items sorted by them.
- **Quick entry:** type just `* new item`, on your phone for example, and it becomes `* ^ new item` the next time you save in Vim.
- **Snooze** an item (or a selection) to tomorrow with `\s`, or `3\s` for three days from now. The day is created if it doesn't exist yet. `\u` pulls an item back a day. Both repeat with `.`.
- **Folding** hides what you don't need: runs of days with nothing open collapse to a single line with a bar per day, and everything older than your oldest open item collapses into "the distant past".
- **It's just markdown,** so the file reads fine anywhere, and diffs and syncs like any text file.

## Install

With [vim-plug](https://github.com/junegunn/vim-plug):

```vim
Plug 'adkein/vim-snooze'
```

Or with Vim's built-in packages:

```sh
git clone https://github.com/adkein/vim-snooze ~/.vim/pack/plugins/start/vim-snooze
vim -u NONE -c 'helptags ~/.vim/pack/plugins/start/vim-snooze/doc' -c q
```

Then open a file named `todo.md` or `something.todo.md`. To use other names, see `:help g:snooze_filenames`.

### The `snooze` command

`bin/snooze` opens your todo file in Vim, at today, from anywhere. Put it on your PATH, for example:

```sh
ln -s ~/.vim/pack/plugins/start/vim-snooze/bin/snooze ~/.local/bin/
```

It opens `$SNOOZE_FILE`, or `~/todo.md` if that isn't set, so tell it where your list lives in your shell's startup file:

```sh
export SNOOZE_FILE=~/notes/todo.md
```

If you start Vim with options, through an alias for example, tell `snooze` too, since aliases don't reach scripts:

```sh
export SNOOZE_VIM="vim -u ~/dotfiles/vimrc"
```

`snooze --path` prints the path.

Tested with Vim 9.1, and needs at least 8.2. It has no dependencies and calls no external programs. Neovim should work, but it isn't tested.

## Use

The mappings are local to snooze files. `\` is the default `<LocalLeader>`.

| Keys | Action |
|---|---|
| `\s` | Snooze the item or selection to the next day (`3\s`: three days) |
| `\u` | Move it back a day |
| `\1` – `\5` | Set the priority (`^ ~ v . x`) and re-sort the day |
| `\t` | Jump to today, adding its heading if it's missing |
| `\a` | Add a day at the top |

The commands behind them, plus `:SnoozeSort` and `:SnoozeClean`, are in `:help snooze`. All the mappings can be remapped, and the colors overridden.

## Tests

```sh
./test/run.sh
```

The tests run in headless Vim with no user config, with today fixed at 2026-12-19.

## License

[MIT](LICENSE)
