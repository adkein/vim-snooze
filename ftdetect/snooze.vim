" `set filetype`, not `setfiletype`: filetype.vim has already made *.md files markdown
execute 'autocmd BufRead,BufNewFile ' . join(get(g:, 'snooze_filenames', ['todo.md', '*.todo.md']), ',') . ' set filetype=snooze'
