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

## Use it from your phone

The list is a plain markdown file, so any app that syncs files can show it on your phone. A free way to do it on an iPhone and a Mac is [Obsidian](https://obsidian.md) with iCloud Drive. The phone and Vim then edit the same file, and nothing converts it in between.

1. **On the iPhone,** install Obsidian, create a new vault, and turn on **Store in iCloud** before creating it. Create the vault from the phone: Obsidian on iOS only opens vaults in its own iCloud folder.
2. **On the Mac,** the vault appears under
   `~/Library/Mobile Documents/iCloud~md~obsidian/Documents/<vault name>/`.
   Point `snooze` at a `todo.md` there:

   ```sh
   export SNOOZE_FILE="$HOME/Library/Mobile Documents/iCloud~md~obsidian/Documents/Notes/todo.md"
   ```

3. **Keep the file on the Mac:** in Finder, right-click iCloud Drive's **Obsidian** folder and choose **Keep Downloaded**, so macOS never swaps the file for a placeholder.
4. **If your terminal gets "Operation not permitted"** on that folder, macOS is protecting iCloud Drive. Give your terminal app access under System Settings → Privacy & Security → Full Disk Access (or Files and Folders → iCloud Drive), then quit and reopen the terminal. If it was updated since you granted access, turn the switch off and on again.
5. **Optional Vim settings** that help with a synced file, in `~/.vim/after/ftplugin/snooze.vim`:

   ```vim
   " no swap file syncing alongside the list, reload changes made on the phone,
   " and save in place so iCloud sees an edit rather than a new file
   setlocal noswapfile autoread backupcopy=yes
   ```

On the phone, add items as `* buy milk`. Typing `^ ~ v` is fiddly on a phone keyboard, and plain items get the default priority (`^`) the next time you save in Vim. Snoozing works by moving the line under another day's heading.

If the phone doesn't show an edit made on the Mac, close Obsidian fully (swipe it away in the app switcher) and reopen it. Opening the file in the Files app also makes iCloud fetch the latest version. Avoid having unsaved edits to the list in two places at once: whichever saves last wins.

## Tests

```sh
./test/run.sh
```

The tests run in headless Vim with no user config, with today fixed at 2026-12-19.

## License

[MIT](LICENSE)
