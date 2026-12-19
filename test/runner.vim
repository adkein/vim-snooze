" Sources test/test_*.vim, runs every Test_* function in a fresh buffer, and writes the results.
" -u NONE skips plugin/ files
runtime plugin/snooze.vim
filetype plugin on
syntax on
let g:snooze_today = '2026-12-19'
let g:snooze_open_at_today = 0

let s:dir = expand('<sfile>:p:h')
for s:file in glob(s:dir . '/test_*.vim', 0, 1)
  execute 'source' fnameescape(s:file)
endfor

let s:output = []
let s:failures = 0
let s:tests = map(filter(split(execute('function /^Test_'), "\n"), 'v:val =~# "^function Test_"'),
      \ 'matchstr(v:val, "^function \\zsTest_\\w\\+")')
for s:test in sort(s:tests)
  silent! %bwipeout!
  let v:errors = []
  try
    execute 'call ' . s:test . '()'
  catch
    call add(v:errors, v:exception . ' at ' . v:throwpoint)
  endtry
  if empty(v:errors)
    call add(s:output, 'ok   ' . s:test)
  else
    let s:failures += 1
    call add(s:output, 'FAIL ' . s:test)
    call extend(s:output, map(copy(v:errors), '"     " . v:val'))
  endif
endfor
call add(s:output, '')
call add(s:output, s:failures ? s:failures . ' failed.' : 'All ' . len(s:tests) . ' tests passed.')
call writefile(s:output, g:snooze_test_results)

if s:failures
  cquit
endif
qall!
