if exists('b:current_syntax')
  finish
endif

runtime! syntax/markdown.vim
unlet! b:current_syntax

syntax match snoozeDay /^##\s\+\d\{4}-\d\d-\d\d\>.*$/
execute 'syntax match snoozeToday /^##\s\+' . snooze#date_string(snooze#today()) . '\>.*$/'

" The bullet, space and priority together draw as one square, three characters wide.
" Defined after markdown's, so these win over its list marker at the start of the line.
syntax match snoozePriority1 /^\* \^\ze /
syntax match snoozePriority2 /^\* \~\ze /
syntax match snoozePriority3 /^\* v\ze /
syntax match snoozePriority4 /^\* \.\ze /
syntax match snoozePriority5 /^\* x\ze /
" A lookbehind, so it starts after the square rather than competing with it
syntax match snoozeDoneText /\%(^\* [.x] \)\@<=.*$/

" fg and bg match, so the text disappears into a colored square; override these in your vimrc
highlight default snoozePriority1 ctermfg=131 ctermbg=131 guifg=#af5f5f guibg=#af5f5f
highlight default snoozePriority2 ctermfg=172 ctermbg=172 guifg=#d78700 guibg=#d78700
highlight default snoozePriority3 ctermfg=186 ctermbg=186 guifg=#d7d787 guibg=#d7d787
highlight default snoozePriority4 ctermfg=245 ctermbg=245 guifg=#8a8a8a guibg=#8a8a8a
highlight default snoozePriority5 ctermfg=237 ctermbg=237 guifg=#3a3a3a guibg=#3a3a3a
highlight default link snoozeDoneText Comment
highlight default link snoozeDay Title
highlight default snoozeToday term=bold,underline cterm=bold,underline gui=bold,underline

let b:current_syntax = 'snooze'
