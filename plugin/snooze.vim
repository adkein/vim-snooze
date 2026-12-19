" vim-snooze: a markdown todo list of day blocks, newest day at the top.
" https://github.com/adkein/vim-snooze

if exists('g:loaded_snooze')
  finish
endif
let g:loaded_snooze = 1

" Each runs as an operator on the current line or selection, so `.` repeats it
nnoremap <silent> <Plug>(snooze) :<C-u>call snooze#setup_operator('snooze', v:count1)<CR>g@l
xnoremap <silent> <Plug>(snooze) :<C-u>call snooze#setup_operator('snooze', v:count1)<CR>gvg@
nnoremap <silent> <Plug>(unsnooze) :<C-u>call snooze#setup_operator('unsnooze', v:count1)<CR>g@l
xnoremap <silent> <Plug>(unsnooze) :<C-u>call snooze#setup_operator('unsnooze', v:count1)<CR>gvg@
for s:n in range(1, 5)
  execute 'nnoremap <silent> <Plug>(snooze-priority-' . s:n . ') :<C-u>call snooze#setup_operator(''priority'', ' . s:n . ')<CR>g@l'
  execute 'xnoremap <silent> <Plug>(snooze-priority-' . s:n . ') :<C-u>call snooze#setup_operator(''priority'', ' . s:n . ')<CR>gvg@'
endfor
unlet s:n

nnoremap <silent> <Plug>(snooze-today) :<C-u>call snooze#today_heading()<CR>
nnoremap <silent> <Plug>(snooze-add-day) :<C-u>call snooze#add_days(v:count1)<CR>
