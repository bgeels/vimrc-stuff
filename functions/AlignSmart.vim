" ---- Smart operator alignment (per-op behavior; colon hugs key) ----
" Priority per line: '=' (not '=>' or '==') -> '=>' -> ':'
function! s:first_clean_eq(line) abort
  let i = match(a:line, '=')
  while i >= 0
    if (i + 1) < len(a:line) && index(['>', '='], a:line[i + 1]) != -1
      let i = match(a:line, '=', i + 1)
    else
      return i
    endif
  endwhile
  return -1
endfunction

function! s:first_arrow(line) abort
  return match(a:line, '=>')
endfunction

function! s:first_colon(line) abort
  return match(a:line, ':')
endfunction

function! AlignSmartRange(first, last) abort
  let posmap   = {}
  let opmap    = {}
  let max_byop = {'=': 0, '=>': 0, ':': 0}

  " First pass: pick operator per line and track widest LHS per operator
  for lnum in range(a:first, a:last)
    let line = getline(lnum)

    let pos  = s:first_clean_eq(line)
    let op   = '='
    if pos < 0
      let pos = s:first_arrow(line)
      let op  = '=>'
    endif
    if pos < 0
      let pos = s:first_colon(line)
      let op  = ':'
    endif

    if pos >= 0
      let lhs = substitute(strpart(line, 0, pos), '\s*$', '', '')
      let w   = strdisplaywidth(lhs)
      if w > max_byop[op]
        let max_byop[op] = w
      endif
      let posmap[lnum] = pos
      let opmap[lnum]  = op
    endif
  endfor

  " Second pass: rebuild with operator-specific spacing rules
  for lnum in range(a:first, a:last)
    if !has_key(posmap, lnum) | continue | endif
    let line = getline(lnum)
    let pos  = posmap[lnum]
    let op   = opmap[lnum]

    let lhs = substitute(strpart(line, 0, pos), '\s*$', '', '')
    let w   = strdisplaywidth(lhs)

    if op == '=>'
      let rhs = substitute(strpart(line, pos + 2), '^\s*', '', '')
      " spaces on both sides for '=>'
      let pad = repeat(' ', max([0, max_byop['=>'] - w]))
      call setline(lnum, lhs . pad . ' => ' . rhs)
    elseif op == '='
      let rhs = substitute(strpart(line, pos + 1), '^\s*', '', '')
      " spaces on both sides for '='
      let pad = repeat(' ', max([0, max_byop['='] - w]))
      call setline(lnum, lhs . pad . ' = ' . rhs)
    else " op == ':'
      let rhs = substitute(strpart(line, pos + 1), '^\s*', '', '')
      " colon hugs key; pad ONLY after ':' so values align.
      " target value start column = (max lhs width for ':' + 1)
      let pad_after_colon = max([0, (max_byop[':'] - w) + 1])
      call setline(lnum, lhs . ':' . repeat(' ', pad_after_colon) . rhs)
    endif
  endfor
endfunction

" Command and (optional) visual mapping:
command! -range AlignSmart <line1>,<line2>call AlignSmartRange(<line1>, <line2>)
xnoremap <silent> <leader>= :<C-U>call AlignSmartRange(getpos("'<")[1], getpos("'>")[1])<CR>
