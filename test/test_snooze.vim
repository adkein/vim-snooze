scriptencoding utf-8
" Today is fixed at 2026-12-19, a Saturday (see runner.vim).

function! s:buffer(lines) abort
  enew!
  call setline(1, a:lines)
  " An undo break, so tests can undo just the action under test
  let &undolevels = &undolevels
  set filetype=snooze
endfunction

" Names the buffer first, as real files are: BufWritePre doesn't reach a nameless buffer written with :write {file}
function! s:save() abort
  execute 'silent file ' . fnameescape(tempname() . '.md')
  silent write
endfunction

function! s:lines() abort
  return getline(1, '$')
endfunction

" Dates

function! Test_dates() abort
  call assert_equal(0, snooze#days(1970, 1, 1))
  call assert_equal('Thu', snooze#weekday(0))
  call assert_equal('Sat', snooze#weekday(snooze#days(2026, 12, 19)))
  call assert_equal(2, snooze#days(2000, 3, 1) - snooze#days(2000, 2, 28))
  call assert_equal(1, snooze#days(1900, 3, 1) - snooze#days(1900, 2, 28))
  call assert_equal('2024-02-29', snooze#date_string(snooze#days(2024, 2, 28) + 1))
  call assert_equal('2027-01-01', snooze#date_string(snooze#days(2026, 12, 31) + 1))
  call assert_equal('1969-12-31', snooze#date_string(-1))
  call assert_equal('## 2026-12-19 Sat', snooze#heading(snooze#today()))
  for days in [-100000, -1, 0, 59, 60, 10956, 20806, 50000]
    call assert_equal(days, call('snooze#days', snooze#civil(days)))
  endfor
endfunction

" Snoozing

function! Test_snooze_into_existing_day_sorts_it() abort
  call s:buffer(['## 2026-12-20 Sun', '', '* v later', '', '## 2026-12-19 Sat', '', '* ^ urgent', '* ~ medium', ''])
  8Snooze
  call assert_equal(['## 2026-12-20 Sun', '', '* ~ medium', '* v later', '', '## 2026-12-19 Sat', '', '* ^ urgent', ''], s:lines())
  call assert_equal(3, line('.'))
endfunction

function! Test_snooze_creates_the_next_day() abort
  call s:buffer(['## 2026-12-19 Sat', '', '* ^ a', '* v b', ''])
  4Snooze
  call assert_equal(['## 2026-12-20 Sun', '', '* v b', '', '## 2026-12-19 Sat', '', '* ^ a', ''], s:lines())
endfunction

function! Test_snooze_by_several_days_inserts_in_date_order() abort
  call s:buffer(['## 2026-12-25 Fri', '', '* v xmas', '', '## 2026-12-19 Sat', '', '* ^ a', ''])
  7Snooze 3
  call assert_equal(['## 2026-12-25 Fri', '', '* v xmas', '', '## 2026-12-22 Tue', '', '* ^ a', '', '## 2026-12-19 Sat', ''], s:lines())
endfunction

function! Test_unsnooze_creates_an_earlier_day_at_the_bottom() abort
  call s:buffer(['## 2026-12-19 Sat', '', '* ^ a', '* v b', ''])
  4Unsnooze
  call assert_equal(['## 2026-12-19 Sat', '', '* ^ a', '', '## 2026-12-18 Fri', '', '* v b', ''], s:lines())
endfunction

function! Test_moving_away_drops_blank_future_days_at_the_top() abort
  call s:buffer(['## 2026-12-21 Mon', '', '* v x', '', '## 2026-12-19 Sat', '', '* ^ a', ''])
  3Unsnooze 2
  call assert_equal(['## 2026-12-19 Sat', '', '* ^ a', '* v x', ''], s:lines())
endfunction

function! Test_snooze_outside_a_day_changes_nothing() abort
  call s:buffer(['* v a', '', '## 2026-12-19 Sat', ''])
  silent! 1Snooze
  call assert_equal(['* v a', '', '## 2026-12-19 Sat', ''], s:lines())
endfunction

function! Test_snooze_across_days_changes_nothing() abort
  call s:buffer(['## 2026-12-20 Sun', '', '* v a', '', '## 2026-12-19 Sat', '', '* v b', ''])
  silent! 3,7Snooze
  call assert_equal(['## 2026-12-20 Sun', '', '* v a', '', '## 2026-12-19 Sat', '', '* v b', ''], s:lines())
endfunction

" Mappings, counts, dot-repeat and undo

function! Test_mapping_snoozes_and_dot_repeats() abort
  call s:buffer(['## 2026-12-19 Sat', '', '* v a', ''])
  call cursor(3, 1)
  execute "normal \\s"
  call assert_equal(['## 2026-12-20 Sun', '', '* v a', '', '## 2026-12-19 Sat', ''], s:lines())
  normal .
  call assert_equal('* v a', getline('.'))
  call assert_equal('## 2026-12-21 Mon', getline(1))
endfunction

function! Test_mapping_count_is_days() abort
  call s:buffer(['## 2026-12-19 Sat', '', '* v a', ''])
  call cursor(3, 1)
  execute "normal 3\\s"
  call assert_equal('## 2026-12-22 Tue', getline(1))
endfunction

function! Test_visual_mapping_moves_the_selection() abort
  call s:buffer(['## 2026-12-19 Sat', '', '* ^ a', '* v b', '* v c', ''])
  call cursor(4, 1)
  execute "normal Vj\\s"
  call assert_equal(['## 2026-12-20 Sun', '', '* v b', '* v c', '', '## 2026-12-19 Sat', '', '* ^ a', ''], s:lines())
endfunction

function! Test_one_undo_reverts_a_snooze() abort
  let original = ['## 2026-12-21 Mon', '', '* v x', '', '## 2026-12-19 Sat', '', '* ^ a', '']
  call s:buffer(original)
  call cursor(3, 1)
  execute "normal \\u"
  call assert_notequal(original, s:lines())
  normal u
  call assert_equal(original, s:lines())
endfunction

" Priorities

function! Test_priority_mapping_sorts_and_dot_repeats() abort
  call s:buffer(['## 2026-12-19 Sat', '', '* ^ c', '* v a', '* v b', ''])
  call cursor(5, 1)
  execute "normal \\1"
  call assert_equal(['* ^ c', '* ^ b', '* v a'], getline(3, 5))
  call assert_equal(4, line('.'))
  call cursor(5, 1)
  normal .
  call assert_equal(['* ^ c', '* ^ b', '* ^ a'], getline(3, 5))
endfunction

function! Test_priority_on_plain_items_and_done() abort
  call s:buffer(['## 2026-12-19 Sat', '', '* plain', '* ^ a', ''])
  3SnoozePriority 2
  call assert_equal(['* ^ a', '* ~ plain'], getline(3, 4))
  4SnoozePriority 4
  call assert_equal(['* ^ a', '* . plain'], getline(3, 4))
endfunction

function! Test_saving_gives_plain_items_the_default_priority() abort
  call s:buffer(['## 2026-12-20 Sun', '', '* v later', '* typed on the phone', '', '## 2026-12-19 Sat', '', '* ~ b', '* also new', '* . done', ''])
  call s:save()
  call assert_equal(['## 2026-12-20 Sun', '', '* ^ typed on the phone', '* v later', '',
        \ '## 2026-12-19 Sat', '', '* ^ also new', '* ~ b', '* . done', ''], s:lines())
endfunction

function! Test_default_priority_option() abort
  let g:snooze_default_priority = 3
  call s:buffer(['## 2026-12-19 Sat', '', '* new', '* ^ a', ''])
  call s:save()
  call assert_equal(['* ^ a', '* v new'], getline(3, 4))
  let g:snooze_default_priority = 0
  call s:buffer(['## 2026-12-19 Sat', '', '* new', ''])
  call s:save()
  call assert_equal('* new', getline(3))
  unlet g:snooze_default_priority
endfunction

function! Test_snoozing_a_plain_item_gives_it_the_default_priority() abort
  call s:buffer(['## 2026-12-19 Sat', '', '* v stays', '* plain', ''])
  4Snooze
  call assert_equal(['## 2026-12-20 Sun', '', '* ^ plain', '', '## 2026-12-19 Sat', '', '* v stays', ''], s:lines())
endfunction

function! Test_sort_keeps_notes_and_runs_apart() abort
  call s:buffer(['## 2026-12-19 Sat', '', '* x gone', '* ^ top', '', 'a note', '', '* . done', '* plain', '* ~ mid', ''])
  call cursor(3, 1)
  SnoozeSort
  call assert_equal(['* ^ top', '* x gone', '', 'a note', '', '* ~ mid', '* plain', '* . done'], getline(3, 10))
endfunction

" Days

function! Test_today_adds_its_heading_in_date_order() abort
  call s:buffer(['## 2026-12-21 Mon', '', '* v x', '', '## 2026-12-18 Fri', '', '* v y', ''])
  SnoozeToday
  call assert_equal(['## 2026-12-21 Mon', '', '* v x', '', '## 2026-12-19 Sat', '', '## 2026-12-18 Fri', '', '* v y', ''], s:lines())
  call assert_equal(5, line('.'))
endfunction

function! Test_today_jumps_when_its_heading_exists() abort
  let lines = ['## 2026-12-21 Mon', '', '## 2026-12-19 Sat', '', '* v a', '', '## 2026-12-18 Fri', '']
  call s:buffer(lines)
  SnoozeToday
  call assert_equal([3, lines], [line('.'), s:lines()])
endfunction

function! Test_today_after_notes_with_no_days() abort
  call s:buffer(['a note'])
  SnoozeToday
  call assert_equal(['a note', '', '## 2026-12-19 Sat', ''], s:lines())
  call assert_equal(3, line('.'))
endfunction

function! Test_opening_jumps_to_the_nearest_day_without_editing() abort
  let lines = ['## 2026-12-21 Mon', '', '* v x', '', '## 2026-12-18 Fri', '', '* v y', '']
  call s:buffer(lines)
  let tick = b:changedtick
  call snooze#goto_today()
  call assert_equal([5, lines, tick], [line('.'), s:lines(), b:changedtick])
endfunction

function! Test_commands_can_be_chained_with_a_bar() abort
  call s:buffer(['## 2026-12-21 Mon', '', '## 2026-12-19 Sat', ''])
  let g:chained = 0
  SnoozeToday | let g:chained = 1
  call assert_equal([3, 1], [line('.'), g:chained])
  unlet g:chained
endfunction

function! Test_add_days_above_the_newest_day() abort
  call s:buffer(['## 2026-12-19 Sat', '', '* v a', ''])
  SnoozeAddDays 2
  call assert_equal(['## 2026-12-21 Mon', '', '## 2026-12-20 Sun', '', '## 2026-12-19 Sat', '', '* v a', ''], s:lines())
endfunction

function! Test_add_days_to_an_empty_file_starts_today() abort
  call s:buffer([''])
  SnoozeAddDays
  call assert_equal(['## 2026-12-19 Sat', ''], s:lines())
endfunction

function! Test_clean_removes_blank_days_but_today() abort
  call s:buffer(['## 2026-12-22 Tue', '', '## 2026-12-20 Sun', '', '* v a', '', '## 2026-12-19 Sat', '',
        \ '## 2026-12-18 Fri', '', 'a note', '', '## 2026-12-17 Thu', ''])
  SnoozeClean
  call assert_equal(['## 2026-12-20 Sun', '', '* v a', '', '## 2026-12-19 Sat', '', '## 2026-12-18 Fri', '', 'a note', ''], s:lines())
endfunction

" Folding

function! s:fold_fixture() abort
  call s:buffer([
        \ '## 2026-12-22 Tue', '',
        \ '## 2026-12-21 Mon', '', '* x dropped', '',
        \ '## 2026-12-20 Sun', '', '* ^ open', '',
        \ '## 2026-12-19 Sat', '',
        \ '## 2026-12-18 Fri', '', '* v old open', '',
        \ '## 2026-12-17 Thu', '', '* . done', '',
        \ '## 2026-12-16 Wed', '', '* . done too', ''])
endfunction

function! Test_fold_levels() abort
  call s:fold_fixture()
  let levels = map(range(1, line('$')), 'snooze#fold_level(v:val)')
  call assert_equal(['>1', '1', '1', '1', '1', '0', '0', '0', '0', '0', '0', '0', '0', '0', '0', '0',
        \ '>1', '1', '1', '1', '1', '1', '1', '1'], levels)
endfunction

function! Test_edits_next_to_closed_folds_leave_them_whole() abort
  call s:fold_fixture()
  normal! zX
  call assert_equal(1, foldclosed(3))
  9Snooze
  " 12-22 goes too: a blank future day at the top
  call assert_equal(['## 2026-12-21 Mon', '', '* ^ open', '* x dropped', '', '## 2026-12-20 Sun', '', '## 2026-12-19 Sat', '',
        \ '## 2026-12-18 Fri', '', '* v old open', '', '## 2026-12-17 Thu', '', '* . done', '',
        \ '## 2026-12-16 Wed', '', '* . done too', ''], getline(1, '$'))
endfunction

function! Test_fold_text() abort
  call s:fold_fixture()
  normal! zX
  call assert_equal([1, 5], [foldclosed(1), foldclosedend(1)])
  call assert_equal(-1, foldclosed(6))
  call assert_equal('2026-12-21 to 2026-12-22  ||  (2 days, 1 done)', foldtextresult(1))
  call assert_equal(-1, foldclosed(11))
  call assert_equal('the distant past  2026-12-16 to 2026-12-17  (2 days, 2 done)', foldtextresult(17))
endfunction

" Filetype and syntax

function! Test_filetype_detection() abort
  let dir = tempname()
  call mkdir(dir)
  execute 'edit ' . fnameescape(dir . '/todo.md')
  call assert_equal('snooze', &filetype)
  execute 'edit ' . fnameescape(dir . '/work.todo.md')
  call assert_equal('snooze', &filetype)
  execute 'edit ' . fnameescape(dir . '/notes.md')
  call assert_equal('markdown', &filetype)
endfunction

function! Test_syntax() abort
  call s:buffer(['## 2026-12-20 Sun', '', '* ^ a', '* . done', '', '## 2026-12-19 Sat', ''])
  let Name = {lnum, col -> synIDattr(synID(lnum, col, 1), 'name')}
  call assert_equal('snoozeDay', Name(1, 1))
  call assert_equal(['snoozePriority1', 'snoozePriority1', 'snoozePriority1'], [Name(3, 1), Name(3, 2), Name(3, 3)])
  call assert_equal('snoozePriority4', Name(4, 3))
  call assert_equal('snoozeDoneText', Name(4, 5))
  call assert_equal('snoozeToday', Name(6, 1))
endfunction
