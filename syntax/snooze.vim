if exists('b:current_syntax')
  finish
endif

runtime! syntax/markdown.vim
unlet! b:current_syntax

syntax match snoozeDay /^##\s\+\d\{4}-\d\d-\d\d\>.*$/
execute 'syntax match snoozeToday /^##\s\+' . snooze#date_string(snooze#today()) . '\>.*$/'

" Lookbehinds, because markdown's list marker already claims the `*` at the start of the line
syntax match snoozePriority1 /\%(^\* \)\@<=\^\ze /
syntax match snoozePriority2 /\%(^\* \)\@<=\~\ze /
syntax match snoozePriority3 /\%(^\* \)\@<=v\ze /
syntax match snoozePriority4 /\%(^\* \)\@<=\.\ze /
syntax match snoozePriority5 /\%(^\* \)\@<=x\ze /
syntax match snoozeDoneText /\%(^\* [.x] \)\@<=.*$/

" Priorities draw as colored squares, as fg and bg match; override these in your vimrc
highlight default snoozePriority1 ctermfg=131 ctermbg=131 guifg=#af5f5f guibg=#af5f5f
highlight default snoozePriority2 ctermfg=172 ctermbg=172 guifg=#d78700 guibg=#d78700
highlight default snoozePriority3 ctermfg=186 ctermbg=186 guifg=#d7d787 guibg=#d7d787
highlight default snoozePriority4 ctermfg=245 ctermbg=245 guifg=#8a8a8a guibg=#8a8a8a
highlight default snoozePriority5 ctermfg=237 ctermbg=237 guifg=#3a3a3a guibg=#3a3a3a
highlight default link snoozeDoneText Comment
highlight default link snoozeDay Title
highlight default snoozeToday term=bold,underline cterm=bold,underline gui=bold,underline

let b:current_syntax = 'snooze'
