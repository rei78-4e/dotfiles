" Line number colours for vim-gitgutter.
"
" gitgutter colours the number column through the signs' numhl attribute when
" g:gitgutter_highlight_linenrs is set. The groups have to be defined after the
" plugins have loaded: vim-lumen changes 'background' during startup, which
" reloads the colorscheme and clears any group set earlier in the vimrc.

function! s:SetLineNrColors() abort
  highlight GitGutterAddLineNr    ctermfg=Green  guifg=#2ea043 guibg=NONE
  highlight GitGutterChangeLineNr ctermfg=Yellow guifg=#d29922 guibg=NONE
  highlight GitGutterDeleteLineNr ctermfg=Red    guifg=#f85149 guibg=NONE
endfunction

augroup gitgutter_linenr_colors
  autocmd!
  autocmd ColorScheme * call s:SetLineNrColors()
augroup END

call s:SetLineNrColors()
