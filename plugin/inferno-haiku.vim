" inferno-haiku.vim - Vim command definitions
" Maintainer: inferno-haiku.nvim

if exists('g:loaded_inferno_haiku')
  finish
endif
let g:loaded_inferno_haiku = 1

" InfernoHaikuコマンドを定義
command! -nargs=0 InfernoHaiku lua require('inferno-haiku').inferno_haiku()

" InfernoRestoreコマンドを定義
command! -nargs=0 InfernoRestore lua require('inferno-haiku').inferno_restore()
