if exists('b:did_ftplugin')
  finish
endif
runtime! ftplugin/markdown.vim ftplugin/markdown_*.vim ftplugin/markdown/*.vim
let b:did_ftplugin = 1

setlocal foldmethod=expr foldexpr=snooze#fold_level(v:lnum) foldtext=snooze#fold_text() foldlevel=0

command! -buffer -bar -range -nargs=? Snooze call snooze#move(<line1>, <line2>, <q-args> ==# '' ? 1 : str2nr(<q-args>))
command! -buffer -bar -range -nargs=? Unsnooze call snooze#move(<line1>, <line2>, -(<q-args> ==# '' ? 1 : str2nr(<q-args>)))
command! -buffer -bar -range -nargs=1 SnoozePriority call snooze#set_priority(<line1>, <line2>, str2nr(<q-args>))
command! -buffer -bar SnoozeSort call snooze#sort(line('.'))
command! -buffer -bar SnoozeToday call snooze#today_heading()
command! -buffer -bar -nargs=? SnoozeAddDays call snooze#add_days(<q-args> ==# '' ? 1 : str2nr(<q-args>))
command! -buffer -bar SnoozeClean call snooze#clean()

let s:undo = 'setlocal foldmethod< foldexpr< foldtext< foldlevel<'
      \ . ' | delcommand Snooze | delcommand Unsnooze | delcommand SnoozePriority'
      \ . ' | delcommand SnoozeSort | delcommand SnoozeToday | delcommand SnoozeAddDays | delcommand SnoozeClean'
      \ . ' | unlet! b:snooze_fold_cache'

if !get(g:, 'snooze_no_mappings', 0)
  let s:maps = [['nx', 's', '(snooze)'], ['nx', 'u', '(unsnooze)'], ['n', 't', '(snooze-today)'], ['n', 'a', '(snooze-add-day)']]
        \ + map(range(1, 5), '["nx", v:val, "(snooze-priority-" . v:val . ")"]')
  for [s:modes, s:key, s:plug] in s:maps
    for s:mode in split(s:modes, '\zs')
      execute s:mode . 'map <buffer> <LocalLeader>' . s:key . ' <Plug>' . s:plug
      let s:undo .= ' | silent! ' . s:mode . 'unmap <buffer> <LocalLeader>' . s:key
    endfor
  endfor
  unlet s:maps s:modes s:key s:plug s:mode
endif

if get(g:, 'snooze_open_at_today', 1)
  augroup snooze_open_at_today
    autocmd! * <buffer>
    " BufWinEnter runs after the jump to the last cursor position, so this one wins
    autocmd BufWinEnter <buffer> ++once call snooze#goto_today()
  augroup END
  let s:undo .= ' | silent! autocmd! snooze_open_at_today * <buffer>'
endif

augroup snooze_default_priority
  autocmd! * <buffer>
  autocmd BufWritePre <buffer> call snooze#fill_priorities()
augroup END
let s:undo .= ' | silent! autocmd! snooze_default_priority * <buffer>'

let b:undo_ftplugin = (exists('b:undo_ftplugin') && b:undo_ftplugin !=# '' ? b:undo_ftplugin . ' | ' : '') . s:undo
unlet s:undo
