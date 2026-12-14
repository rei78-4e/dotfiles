" Theme: Serendipity Morning (Vim)
" Preview & customize online: https://tintdex.afengim.com/en/schemes/serendipity-morning?format=vim

set background=light
hi clear
if exists('syntax_on')
  syntax reset
endif
let g:colors_name = 'serendipity-morning'

hi Normal guifg=#3f4363 guibg=#f6f7fb gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
hi! link NormalNC Normal
hi NormalFloat guifg=#3f4363 guibg=#ecedf3 gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
hi FloatBorder guifg=#d8dae3 guibg=#ecedf3 gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
hi FloatTitle guifg=#3f4363 guibg=#ecedf3 gui=bold ctermfg=NONE ctermbg=NONE cterm=bold
hi Cursor guifg=#3f4363 guibg=#6d7296 gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
hi! link lCursor Cursor
hi! link CursorIM Cursor
hi TermCursor guifg=#3f4363 guibg=#6d7296 gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
hi CursorLine guifg=NONE guibg=#edeef4 gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
hi CursorColumn guifg=NONE guibg=#edeef4 gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
hi ColorColumn guifg=NONE guibg=#edeef4 gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
hi CursorLineNr guifg=#3f4363 guibg=NONE gui=bold ctermfg=NONE ctermbg=NONE cterm=bold
hi LineNr guifg=#8c8fa5 guibg=NONE gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
hi SignColumn guifg=NONE guibg=#f6f7fb gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
hi FoldColumn guifg=#8c8fa5 guibg=#f6f7fb gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
hi Folded guifg=#686c87 guibg=#e9eaee gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
hi Visual guifg=NONE guibg=#5a5670 gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
hi! link VisualNOS Visual
hi Search guifg=#f6f7fb guibg=#785fd0 gui=NONE ctermfg=0 ctermbg=3 cterm=NONE
hi IncSearch guifg=#f6f7fb guibg=#629aa5 gui=NONE ctermfg=0 ctermbg=5 cterm=NONE
hi! link CurSearch IncSearch
hi Substitute guifg=#f6f7fb guibg=#c25a4d gui=NONE ctermfg=0 ctermbg=1 cterm=NONE
hi MatchParen guifg=NONE guibg=#dee0e8 gui=bold ctermfg=NONE ctermbg=NONE cterm=bold
hi Pmenu guifg=#3f4363 guibg=#ecedf3 gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
hi PmenuSel guifg=#7f83a3 guibg=#5a5670 gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
hi PmenuSbar guifg=NONE guibg=#ecedf3 gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
hi PmenuThumb guifg=NONE guibg=#d8dae3 gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
hi StatusLine guifg=#3f4363 guibg=#e9eaee gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
hi StatusLineNC guifg=#8c8fa5 guibg=#e9eaee gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
hi TabLine guifg=#8c8fa5 guibg=#e9eaee gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
hi TabLineFill guifg=NONE guibg=#e9eaee gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
hi TabLineSel guifg=#3f4363 guibg=#f6f7fb gui=bold ctermfg=NONE ctermbg=NONE cterm=bold
hi WinSeparator guifg=#d8dae3 guibg=NONE gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
hi VertSplit guifg=#d8dae3 guibg=NONE gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
hi Title guifg=#6288d8 guibg=NONE gui=bold ctermfg=4 ctermbg=NONE cterm=bold
hi Directory guifg=#6288d8 guibg=NONE gui=NONE ctermfg=4 ctermbg=NONE cterm=NONE
hi NonText guifg=#dee0e8 guibg=NONE gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
hi EndOfBuffer guifg=#dee0e8 guibg=NONE gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
hi Whitespace guifg=#dee0e8 guibg=NONE gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
hi SpecialKey guifg=#dee0e8 guibg=NONE gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
hi Conceal guifg=#8c8fa5 guibg=NONE gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
hi ErrorMsg guifg=#c25a4d guibg=NONE gui=NONE ctermfg=1 ctermbg=NONE cterm=NONE
hi WarningMsg guifg=#785fd0 guibg=NONE gui=NONE ctermfg=3 ctermbg=NONE cterm=NONE
hi ModeMsg guifg=#3f4363 guibg=NONE gui=bold ctermfg=NONE ctermbg=NONE cterm=bold
hi MoreMsg guifg=#2f7aab guibg=NONE gui=NONE ctermfg=2 ctermbg=NONE cterm=NONE
hi Question guifg=#2f7aab guibg=NONE gui=NONE ctermfg=2 ctermbg=NONE cterm=NONE
hi QuickFixLine guifg=NONE guibg=#5a5670 gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
hi WildMenu guifg=#f6f7fb guibg=#6288d8 gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
hi SpellBad guifg=NONE guibg=NONE guisp=#c25a4d gui=undercurl ctermfg=NONE ctermbg=NONE cterm=underline
hi SpellCap guifg=NONE guibg=NONE guisp=#785fd0 gui=undercurl ctermfg=NONE ctermbg=NONE cterm=underline
hi SpellRare guifg=NONE guibg=NONE guisp=#629aa5 gui=undercurl ctermfg=NONE ctermbg=NONE cterm=underline
hi SpellLocal guifg=NONE guibg=NONE guisp=#e58678 gui=undercurl ctermfg=NONE ctermbg=NONE cterm=underline
hi DiffAdd guifg=NONE guibg=#d3e0ed gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
hi DiffChange guifg=NONE guibg=#dae3f6 gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
hi DiffDelete guifg=#c25a4d guibg=#f0dbda gui=NONE ctermfg=1 ctermbg=NONE cterm=NONE
hi DiffText guifg=NONE guibg=#c0d0f1 gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
hi Comment guifg=#505575 guibg=NONE gui=italic ctermfg=8 ctermbg=NONE cterm=italic
hi Constant guifg=#629aa5 guibg=NONE gui=NONE ctermfg=13 ctermbg=NONE cterm=NONE
hi String guifg=#2f7aab guibg=NONE gui=NONE ctermfg=2 ctermbg=NONE cterm=NONE
hi Character guifg=#2f7aab guibg=NONE gui=NONE ctermfg=2 ctermbg=NONE cterm=NONE
hi Number guifg=#785fd0 guibg=NONE gui=NONE ctermfg=3 ctermbg=NONE cterm=NONE
hi Boolean guifg=#785fd0 guibg=NONE gui=NONE ctermfg=3 ctermbg=NONE cterm=NONE
hi Float guifg=#785fd0 guibg=NONE gui=NONE ctermfg=3 ctermbg=NONE cterm=NONE
hi Identifier guifg=#3f4363 guibg=NONE gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
hi Function guifg=#6288d8 guibg=NONE gui=NONE ctermfg=4 ctermbg=NONE cterm=NONE
hi Statement guifg=#629aa5 guibg=NONE gui=NONE ctermfg=5 ctermbg=NONE cterm=NONE
hi Conditional guifg=#629aa5 guibg=NONE gui=NONE ctermfg=5 ctermbg=NONE cterm=NONE
hi Repeat guifg=#629aa5 guibg=NONE gui=NONE ctermfg=5 ctermbg=NONE cterm=NONE
hi Label guifg=#629aa5 guibg=NONE gui=NONE ctermfg=5 ctermbg=NONE cterm=NONE
hi Operator guifg=#e58678 guibg=NONE gui=NONE ctermfg=6 ctermbg=NONE cterm=NONE
hi Keyword guifg=#629aa5 guibg=NONE gui=NONE ctermfg=5 ctermbg=NONE cterm=NONE
hi Exception guifg=#629aa5 guibg=NONE gui=NONE ctermfg=5 ctermbg=NONE cterm=NONE
hi PreProc guifg=#e58678 guibg=NONE gui=NONE ctermfg=6 ctermbg=NONE cterm=NONE
hi Include guifg=#629aa5 guibg=NONE gui=NONE ctermfg=5 ctermbg=NONE cterm=NONE
hi Define guifg=#629aa5 guibg=NONE gui=NONE ctermfg=5 ctermbg=NONE cterm=NONE
hi Macro guifg=#e58678 guibg=NONE gui=NONE ctermfg=6 ctermbg=NONE cterm=NONE
hi PreCondit guifg=#e58678 guibg=NONE gui=NONE ctermfg=6 ctermbg=NONE cterm=NONE
hi Type guifg=#785fd0 guibg=NONE gui=NONE ctermfg=11 ctermbg=NONE cterm=NONE
hi StorageClass guifg=#629aa5 guibg=NONE gui=NONE ctermfg=5 ctermbg=NONE cterm=NONE
hi Structure guifg=#785fd0 guibg=NONE gui=NONE ctermfg=11 ctermbg=NONE cterm=NONE
hi Typedef guifg=#785fd0 guibg=NONE gui=NONE ctermfg=11 ctermbg=NONE cterm=NONE
hi Special guifg=#e58678 guibg=NONE gui=NONE ctermfg=14 ctermbg=NONE cterm=NONE
hi SpecialChar guifg=#e58678 guibg=NONE gui=NONE ctermfg=14 ctermbg=NONE cterm=NONE
hi Tag guifg=#c25a4d guibg=NONE gui=NONE ctermfg=1 ctermbg=NONE cterm=NONE
hi Delimiter guifg=#3f4363 guibg=NONE gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
hi SpecialComment guifg=#505575 guibg=NONE gui=italic ctermfg=8 ctermbg=NONE cterm=italic
hi Debug guifg=#c25a4d guibg=NONE gui=NONE ctermfg=1 ctermbg=NONE cterm=NONE
hi Underlined guifg=#e58678 guibg=NONE gui=underline ctermfg=6 ctermbg=NONE cterm=underline
hi Ignore guifg=#8c8fa5 guibg=NONE gui=NONE ctermfg=NONE ctermbg=NONE cterm=NONE
hi Error guifg=#c25a4d guibg=NONE gui=NONE ctermfg=1 ctermbg=NONE cterm=NONE
hi Todo guifg=#785fd0 guibg=NONE gui=bold ctermfg=3 ctermbg=NONE cterm=bold
hi diffAdded guifg=#2f7aab guibg=NONE gui=NONE ctermfg=2 ctermbg=NONE cterm=NONE
hi diffRemoved guifg=#c25a4d guibg=NONE gui=NONE ctermfg=1 ctermbg=NONE cterm=NONE
hi diffChanged guifg=#785fd0 guibg=NONE gui=NONE ctermfg=3 ctermbg=NONE cterm=NONE

let g:terminal_ansi_colors = ['#ccd0dc', '#c25a4d', '#2f7aab', '#785fd0', '#6288d8', '#629aa5', '#e58678', '#3f4363', '#505575', '#c25a4d', '#2f7aab', '#785fd0', '#6288d8', '#629aa5', '#e58678', '#3f4363']
