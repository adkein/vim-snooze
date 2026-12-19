" vim-snooze: a markdown todo list of day blocks, newest day at the top.
" https://github.com/adkein/vim-snooze

let s:header_pattern = '^##\s\+\(\d\{4}\)-\(\d\d\)-\(\d\d\)\>'
let s:item_pattern = '^\* '
let s:open_item_pattern = '^\* [\^~v] '
let s:done_item_pattern = '^\* [.x] '
let s:glyphs = ['^', '~', 'v', '.', 'x']
let s:weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
let s:no_date = -1000000000

" Dates {{{1

" Days since 1970-01-01 (Howard Hinnant's days_from_civil), so no external `date` is needed
function! snooze#days(y, m, d) abort
  let y = a:m <= 2 ? a:y - 1 : a:y
  let era = (y >= 0 ? y : y - 399) / 400
  let yoe = y - era * 400
  let doy = (153 * (a:m > 2 ? a:m - 3 : a:m + 9) + 2) / 5 + a:d - 1
  let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy
  return era * 146097 + doe - 719468
endfunction

function! snooze#civil(days) abort
  let z = a:days + 719468
  let era = (z >= 0 ? z : z - 146096) / 146097
  let doe = z - era * 146097
  let yoe = (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365
  let doy = doe - (365 * yoe + yoe / 4 - yoe / 100)
  let mp = (5 * doy + 2) / 153
  let d = doy - (153 * mp + 2) / 5 + 1
  let m = mp < 10 ? mp + 3 : mp - 9
  return [yoe + era * 400 + (m <= 2 ? 1 : 0), m, d]
endfunction

function! snooze#weekday(days) abort
  return s:weekdays[((a:days + 3) % 7 + 7) % 7]
endfunction

function! snooze#date_string(days) abort
  let [y, m, d] = snooze#civil(a:days)
  return printf('%04d-%02d-%02d', y, m, d)
endfunction

function! snooze#heading(days) abort
  return '## ' . snooze#date_string(a:days) . ' ' . snooze#weekday(a:days)
endfunction

" g:snooze_today ('YYYY-MM-DD') overrides the clock, for tests.
" Fold expressions call this for every line, and strftime() is slow, so it reads the clock once a second.
function! snooze#today() abort
  if exists('g:snooze_today')
    return s:line_days('## ' . g:snooze_today)
  endif
  let now = localtime()
  if now != get(s:, 'today_checked_at', -1)
    let s:today_checked_at = now
    let s:today = s:line_days('## ' . strftime('%Y-%m-%d', now))
  endif
  return s:today
endfunction

function! s:line_days(line) abort
  let m = matchlist(a:line, s:header_pattern)
  return empty(m) ? s:no_date : snooze#days(str2nr(m[1]), str2nr(m[2], 10), str2nr(m[3], 10))
endfunction

" Buffer structure {{{1

function! s:is_heading(lnum) abort
  return getline(a:lnum) =~# s:header_pattern
endfunction

function! s:heading_above(lnum) abort
  let lnum = a:lnum
  while lnum >= 1 && !s:is_heading(lnum)
    let lnum -= 1
  endwhile
  return lnum
endfunction

function! s:day_end(heading) abort
  let lnum = a:heading + 1
  while lnum <= line('$') && !s:is_heading(lnum)
    let lnum += 1
  endwhile
  return lnum - 1
endfunction

" [{'lnum': heading line, 'days': date}] for every day, top to bottom
function! s:days_in_buffer() abort
  let result = []
  let lnum = 1
  for line in getline(1, '$')
    if line =~# s:header_pattern
      call add(result, {'lnum': lnum, 'days': s:line_days(line)})
    endif
    let lnum += 1
  endfor
  return result
endfunction

function! s:find_day(days) abort
  for day in s:days_in_buffer()
    if day.days == a:days
      return day.lnum
    endif
  endfor
  return 0
endfunction

function! s:day_is_blank(heading) abort
  return empty(filter(getline(a:heading + 1, s:day_end(a:heading)), 'v:val !~# "^\\s*$"'))
endfunction

function! s:find_line_in_day(heading, text) abort
  for lnum in range(a:heading + 1, s:day_end(a:heading))
    if getline(lnum) ==# a:text
      return lnum
    endif
  endfor
  return a:heading
endfunction

" One blank line after the heading, none doubled, one before the next day
function! s:tidy_day(heading) abort
  let last = s:day_end(a:heading)
  let body = []
  for line in getline(a:heading + 1, last)
    if line =~# '^\s*$'
      if !empty(body) && body[-1] !=# ''
        call add(body, '')
      endif
    else
      call add(body, line)
    endif
  endfor
  if !empty(body) && body[-1] ==# ''
    call remove(body, -1)
  endif
  let tidy = empty(body) ? [''] : [''] + body + ['']
  if getline(a:heading + 1, last) !=# tidy
    if last > a:heading
      silent execute 'keepjumps ' . (a:heading + 1) . ',' . last . 'delete _'
    endif
    call append(a:heading, tidy)
  endif
endfunction

function! s:delete_day(heading) abort
  silent execute 'keepjumps ' . a:heading . ',' . s:day_end(a:heading) . 'delete _'
endfunction

" Returns the heading line of the day, creating it in date order (newest first) if it's missing
function! s:ensure_day(days) abort
  let heading = s:find_day(a:days)
  if heading
    return heading
  endif
  let new_day = [snooze#heading(a:days), '']
  for day in s:days_in_buffer()
    if day.days < a:days
      call append(day.lnum - 1, new_day)
      return day.lnum
    endif
  endfor
  if line('$') == 1 && getline(1) ==# ''
    call setline(1, new_day[0])
    call append(1, '')
    return 1
  endif
  if getline('$') !~# '^\s*$'
    call append('$', '')
  endif
  call append('$', new_day)
  return line('$') - 1
endfunction

function! s:rank(line) abort
  let glyph = matchstr(a:line, '^\* \zs[\^~v.x]\ze ')
  " Plain `* item` lines sort after the open priorities and before done ones
  return glyph ==# '' ? 5 : index(s:glyphs, glyph) * 2
endfunction

function! s:by_rank(a, b) abort
  return s:rank(a:a) - s:rank(a:b)
endfunction

" Sorts each run of items in the day by priority; sort() is stable, so equal items keep their order
function! s:sort_day(heading) abort
  let lnum = a:heading + 1
  let last = s:day_end(a:heading)
  while lnum <= last
    if getline(lnum) !~# s:item_pattern
      let lnum += 1
      continue
    endif
    let run_end = lnum
    while run_end + 1 <= last && getline(run_end + 1) =~# s:item_pattern
      let run_end += 1
    endwhile
    let run = getline(lnum, run_end)
    let sorted = sort(copy(run), 's:by_rank')
    if sorted !=# run
      call setline(lnum, sorted)
    endif
    let lnum = run_end + 1
  endwhile
endfunction

" Removes blank days at the top of the file that are later than today
function! s:trim_blank_future() abort
  let today = snooze#today()
  while 1
    let days = s:days_in_buffer()
    if empty(days) || days[0].days <= today || !s:day_is_blank(days[0].lnum)
      return
    endif
    call s:delete_day(days[0].lnum)
  endwhile
endfunction

" Runs an edit with folding off, because a range touching a closed fold covers the whole fold.
" Manual folds meanwhile, so the fold expression isn't recomputed after every line changed;
" switching back to expr recomputes every fold once, which expr folds wouldn't do on their own.
function! s:edit(name, ...) abort
  let [foldenable, foldmethod] = [&l:foldenable, &l:foldmethod]
  setlocal nofoldenable foldmethod=manual
  try
    call call(function('s:' . a:name), a:000)
  finally
    let [&l:foldenable, &l:foldmethod] = [foldenable, foldmethod]
  endtry
  normal! zv
endfunction

" Gives plain `* item` lines the default priority, so items typed where `^ ~ v` are awkward
" (a phone) need only the bullet. Returns the headings of the days it changed.
function! s:fill_priorities() abort
  let n = get(g:, 'snooze_default_priority', 1)
  if n < 1 || n > len(s:glyphs)
    return []
  endif
  let changed = {}
  let lnum = 1
  for line in getline(1, '$')
    if line =~# '^\* \S' && line !~# '^\* [\^~v.x] '
      call setline(lnum, '* ' . s:glyphs[n - 1] . ' ' . line[2:])
      let changed[s:heading_above(lnum)] = 1
    endif
    let lnum += 1
  endfor
  return map(keys(changed), 'str2nr(v:val)')
endfunction

function! s:fill_and_sort() abort
  for heading in s:fill_priorities()
    if heading > 0
      call s:sort_day(heading)
    endif
  endfor
endfunction

" Runs before each save
function! snooze#fill_priorities() abort
  call s:edit('fill_and_sort')
endfunction

function! s:warn(message) abort
  echohl WarningMsg
  echomsg 'snooze: ' . a:message
  echohl None
endfunction

" Actions {{{1

" Moves the items on lines first..last by delta days, creating the target day if needed
function! snooze#move(first, last, delta) abort
  call s:edit('move', a:first, a:last, a:delta)
endfunction

function! s:move(first, last, delta) abort
  " Only fills: re-sorting days now could shift the lines being moved
  call s:fill_priorities()
  let heading = s:heading_above(a:first)
  if heading == 0 || heading == a:first
    return s:warn('put the cursor on an item under a day heading')
  endif
  if s:heading_above(a:last) != heading
    return s:warn('select items from a single day')
  endif
  let items = filter(getline(a:first, a:last), 'v:val !~# "^\\s*$"')
  if empty(items) || a:delta == 0
    return
  endif
  let target = s:line_days(getline(heading)) + a:delta

  silent execute 'keepjumps ' . a:first . ',' . a:last . 'delete _'
  call s:tidy_day(heading)
  let target_heading = s:ensure_day(target)
  call s:tidy_day(target_heading)
  call append(target_heading + 1, items)
  call s:tidy_day(target_heading)
  call s:sort_day(target_heading)
  call s:trim_blank_future()

  let target_heading = s:find_day(target)
  call cursor(s:find_line_in_day(target_heading, items[0]), 1)
endfunction

" Sets priority n (1-5: ^ ~ v . x) on the items on lines first..last and re-sorts their days
function! snooze#set_priority(first, last, n) abort
  call s:edit('set_priority', a:first, a:last, a:n)
endfunction

function! s:set_priority(first, last, n) abort
  if a:n < 1 || a:n > len(s:glyphs)
    return s:warn('priority must be 1 to ' . len(s:glyphs))
  endif
  let glyph = s:glyphs[a:n - 1]
  let first_item = ''
  let headings = {}
  for lnum in range(a:first, a:last)
    let line = getline(lnum)
    if line !~# s:item_pattern
      continue
    endif
    let line = line =~# '^\* [\^~v.x] ' ? substitute(line, '^\* \zs.', glyph, '') : '* ' . glyph . ' ' . line[2:]
    call setline(lnum, line)
    if first_item ==# ''
      let first_item = line
    endif
    let headings[s:heading_above(lnum)] = 1
  endfor
  if first_item ==# ''
    return s:warn('no items in range')
  endif
  let heading = s:heading_above(a:first)
  for h in keys(headings)
    if h > 0
      call s:sort_day(str2nr(h))
    endif
  endfor
  if heading > 0
    call cursor(s:find_line_in_day(heading, first_item), 1)
  endif
endfunction

function! snooze#sort(lnum) abort
  let heading = s:heading_above(a:lnum)
  if heading == 0
    return s:warn('not inside a day')
  endif
  call s:sort_day(heading)
endfunction

" Adds n days above the newest one; in a file with no days, starts with today
function! snooze#add_days(n) abort
  call s:edit('add_days', a:n)
endfunction

function! s:add_days(n) abort
  let days = s:days_in_buffer()
  let newest = empty(days) ? snooze#today() - 1 : days[0].days
  for i in range(1, a:n)
    call s:ensure_day(newest + i)
  endfor
  call cursor(s:find_day(newest + a:n), 1)
endfunction

" Deletes every day with nothing under it, except today
function! snooze#clean() abort
  call s:edit('clean')
endfunction

function! s:clean() abort
  let today = snooze#today()
  for day in reverse(s:days_in_buffer())
    if day.days != today && s:day_is_blank(day.lnum)
      call s:delete_day(day.lnum)
    endif
  endfor
endfunction

" Adds today's heading if it's missing, in date order, and jumps to it
function! snooze#today_heading() abort
  call s:edit('ensure_today')
endfunction

function! s:ensure_today() abort
  let heading = s:ensure_day(snooze#today())
  call s:tidy_day(heading)
  call cursor(heading, 1)
endfunction

" Jumps to today's heading, or the nearest earlier day if today has none. Never edits,
" so opening the file doesn't change it.
function! snooze#goto_today() abort
  let days = s:days_in_buffer()
  if empty(days)
    return s:warn('no day headings in this file')
  endif
  let today = snooze#today()
  let target = days[-1].lnum
  for day in days
    if day.days <= today
      let target = day.lnum
      break
    endif
  endfor
  call cursor(target, 1)
  normal! zvzz
endfunction

" Operator plumbing, so mappings repeat with `.` without vim-repeat {{{1

function! snooze#setup_operator(action, arg) abort
  let s:operator = {'action': a:action, 'arg': a:arg}
  set operatorfunc=snooze#operator
endfunction

function! snooze#operator(type) abort
  let first = line("'[")
  let last = line("']")
  if s:operator.action ==# 'priority'
    call snooze#set_priority(first, last, s:operator.arg)
  else
    call snooze#move(first, last, s:operator.action ==# 'snooze' ? s:operator.arg : -s:operator.arg)
  endif
endfunction

" Folding {{{1

" Folds runs of days with nothing open, and everything below the last open item that is in the past
function! s:fold_info() abort
  let today = snooze#today()
  let cache = get(b:, 'snooze_fold_cache', {})
  if get(cache, 'tick', -1) == b:changedtick && get(cache, 'today', 0) == today
    return cache
  endif

  let lines = getline(1, '$')
  let levels = repeat(['0'], len(lines))
  let last_open = 0
  for i in range(len(lines))
    if lines[i] =~# s:open_item_pattern
      let last_open = i + 1
    endif
  endfor

  let days = s:days_in_buffer()
  let distant = 0
  let in_run = 0
  for k in range(len(days))
    let first = days[k].lnum
    let last = k + 1 < len(days) ? days[k + 1].lnum - 1 : len(lines)
    if first > last_open && days[k].days < today
      let distant = first
      let levels[first - 1] = '>1'
      for i in range(first, len(lines) - 1)
        let levels[i] = '1'
      endfor
      break
    endif
    let closed = days[k].days != today && empty(filter(lines[first - 1 : last - 1], 'v:val =~# s:open_item_pattern'))
    if closed
      let levels[first - 1] = in_run ? '1' : '>1'
      for i in range(first, last - 1)
        let levels[i] = '1'
      endfor
    endif
    let in_run = closed
  endfor

  " A fold stops before its trailing blank lines, so the gap above the next day stays visible
  for i in range(len(levels) - 1)
    if levels[i] !=# '0' && levels[i + 1] !=# '1'
      let j = i
      while j > 0 && levels[j] ==# '1' && lines[j] =~# '^\s*$'
        let levels[j] = '0'
        let j -= 1
      endwhile
    endif
  endfor

  let b:snooze_fold_cache = {'tick': b:changedtick, 'today': today, 'levels': levels, 'distant': distant}
  return b:snooze_fold_cache
endfunction

function! snooze#fold_level(lnum) abort
  return get(s:fold_info().levels, a:lnum - 1, '0')
endfunction

function! snooze#fold_text() abort
  let lines = getline(v:foldstart, v:foldend)
  let dates = map(filter(copy(lines), 'v:val =~# s:header_pattern'), 's:line_days(v:val)')
  let n_done = len(filter(copy(lines), 'v:val =~# s:done_item_pattern'))
  if empty(dates)
    return foldtext()
  endif
  let n_days = len(dates)
  let summary = n_days . (n_days == 1 ? ' day' : ' days') . (n_done ? ', ' . n_done . ' done' : '')
  let span = n_days == 1 ? snooze#date_string(dates[0]) . ' ' . snooze#weekday(dates[0])
        \ : snooze#date_string(dates[-1]) . ' to ' . snooze#date_string(dates[0])
  if v:foldstart == s:fold_info().distant
    return 'the distant past  ' . span . '  (' . summary . ')'
  endif
  return span . '  ' . repeat('|', min([n_days, 40])) . '  (' . summary . ')'
endfunction

" vim: foldmethod=marker
