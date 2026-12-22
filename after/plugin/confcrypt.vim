" confcrypt-viewer: read-only view of files encrypted with confcrypt (https://github.com/maurice2k/confcrypt)
"
" :ConfcryptView [file]   open the decrypted content in a read-only scratch buffer (nothing is written to disk)
"
" Options:
"   g:confcrypt_executable   path to the binary (default 'confcrypt')
"   g:confcrypt_extra_args   extra args for `confcrypt decrypt`, e.g. '--age-key ~/.config/age/key.txt'
"   g:confcrypt_notify       echo a hint when an encrypted file is opened (default 1)
" Mapping (opt-in): nmap <leader>cd <Plug>(confcrypt-view)

if exists('g:loaded_confcrypt_viewer') || &compatible
  finish
endif
let g:loaded_confcrypt_viewer = 1

let s:marker = 'ENC[AES256_GCM,'

function! s:IsEncrypted() abort
  return search('\V' . s:marker, 'nw') > 0
endfunction

function! s:View(...) abort
  let l:file = fnamemodify(a:0 && a:1 !=# '' ? a:1 : expand('%'), ':p')
  if l:file ==# '' || !filereadable(l:file)
    echohl ErrorMsg | echo 'confcrypt: no readable file' | echohl None
    return
  endif
  let l:exe = get(g:, 'confcrypt_executable', 'confcrypt')
  if !executable(l:exe)
    echohl ErrorMsg | echo 'confcrypt: "' . l:exe . '" not found; set g:confcrypt_executable' | echohl None
    return
  endif

  let l:errfile = tempname()
  " cwd = file's directory so confcrypt finds .confcrypt.yml by walking up. -qqq: only prompts/errors besides output.
  " stderr goes to a temp file (not into the buffer); a TTY prompt for a key passphrase still works.
  let l:cmd = 'cd ' . shellescape(fnamemodify(l:file, ':h'))
        \ . ' && ' . shellescape(l:exe) . ' decrypt --stdout -qqq '
        \ . get(g:, 'confcrypt_extra_args', '') . ' '
        \ . shellescape(fnamemodify(l:file, ':t')) . ' 2>' . shellescape(l:errfile)
  let l:out = system(l:cmd)
  let l:status = v:shell_error
  let l:err = filereadable(l:errfile) ? join(readfile(l:errfile), "\n") : ''
  call delete(l:errfile)

  if l:status != 0
    echohl ErrorMsg | echo 'confcrypt: ' . (l:err !=# '' ? l:err : 'exit code ' . l:status) | echohl None
    return
  endif

  let l:ft = &filetype
  if l:file !=# fnamemodify(expand('%'), ':p')
    let l:ft = ''
  endif
  new
  setlocal buftype=nofile bufhidden=wipe noswapfile
  call setline(1, split(l:out, "\n", 1))
  if l:ft !=# ''
    let &l:filetype = l:ft
  else
    execute 'doautocmd filetypedetect BufRead ' . fnameescape(fnamemodify(l:file, ':t'))
  endif
  silent! file `=fnamemodify(l:file, ':t') . ' (decrypted)'`
  setlocal nomodifiable readonly nomodified
  1
endfunction

command! -nargs=? -complete=file ConfcryptView call s:View(<q-args>)
nnoremap <silent> <Plug>(confcrypt-view) :ConfcryptView<CR>

if get(g:, 'confcrypt_notify', 1)
  augroup confcrypt_viewer
    autocmd!
    autocmd BufReadPost * if &buftype ==# '' && s:IsEncrypted() | echo 'confcrypt-encrypted file: :ConfcryptView to see it decrypted' | endif
  augroup END
endif
