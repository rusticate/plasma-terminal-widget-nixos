" pinkish - dark pink theme with transparent background (shows the terminal through)
set background=dark

hi clear
if exists("syntax_on")
  syntax reset
endif

let g:colors_name = "pinkish"

" --- UI (backgrounds mostly none so terminal transparency shows through) ---
hi Normal        guifg=#f5dbe3 guibg=NONE ctermfg=224 ctermbg=NONE
hi NormalNC      guifg=#d8b7c3 guibg=NONE ctermfg=217 ctermbg=NONE
hi SignColumn    guifg=#c98a9c guibg=NONE ctermfg=210 ctermbg=NONE
hi FoldColumn    guifg=#8a5568 guibg=NONE ctermfg=138 ctermbg=NONE
hi LineNr        guifg=#7a4453 guibg=NONE ctermfg=95  ctermbg=NONE
hi CursorLineNr  guifg=#ff8fab guibg=NONE ctermfg=205 ctermbg=NONE gui=bold
hi CursorLine                 guibg=#2e1a22 ctermbg=235
hi CursorColumn               guibg=#2e1a22 ctermbg=235
hi ColorColumn                guibg=#331c26 ctermbg=236
hi Visual        guifg=NONE    guibg=#6e2f45 ctermbg=95
hi VisualNOS     guifg=NONE    guibg=#6e2f45 ctermbg=95
hi Search        guifg=#1a0d12 guibg=#ec5c7b ctermfg=16  ctermbg=204 gui=bold
hi IncSearch     guifg=#1a0d12 guibg=#fc91a5 ctermfg=16  ctermbg=211 gui=bold
hi CurSearch     guifg=#1a0d12 guibg=#fc91a5 ctermfg=16  ctermbg=211 gui=bold
hi Substitute    guifg=#1a0d12 guibg=#fc91a5 ctermfg=16  ctermbg=211
hi MatchParen    guifg=#1a0d12 guibg=#ec5c7b ctermfg=16  ctermbg=204 gui=bold
hi StatusLine    guifg=#201016 guibg=#ec5c7b ctermfg=235 ctermbg=204 gui=bold
hi StatusLineNC  guifg=#c98a9c guibg=#3a2230 ctermfg=210 ctermbg=238
hi TabLine       guifg=#c98a9c guibg=#2a1620 ctermfg=210 ctermbg=234
hi TabLineSel    guifg=#1a0d12 guibg=#ec5c7b ctermfg=16  ctermbg=204 gui=bold
hi TabLineFill   guifg=NONE    guibg=#2a1620 ctermbg=234
hi Pmenu         guifg=#f5dbe3 guibg=#241119 ctermfg=224 ctermbg=234
hi PmenuSel      guifg=#1a0d12 guibg=#ec5c7b ctermfg=16  ctermbg=204 gui=bold
hi PmenuSbar     guifg=NONE    guibg=#3a2230 ctermbg=238
hi PmenuThumb    guifg=NONE    guibg=#ec5c7b ctermbg=204
hi WildMenu      guifg=#1a0d12 guibg=#fc91a5 ctermfg=16  ctermbg=211 gui=bold
hi Folded        guifg=#c98a9c guibg=#2a1620 ctermfg=210 ctermbg=234
hi VertSplit     guifg=#5a3542 guibg=NONE ctermfg=95  ctermbg=NONE
hi WinSeparator  guifg=#5a3542 guibg=NONE ctermfg=95  ctermbg=NONE

" --- Syntax ---
hi Comment       guifg=#96707e ctermfg=138 ctermbg=NONE gui=italic
hi Constant      guifg=#ff8fab ctermfg=205 ctermbg=NONE
hi String        guifg=#fc91a5 ctermfg=211 ctermbg=NONE
hi Character     guifg=#fc91a5 ctermfg=211 ctermbg=NONE
hi Number        guifg=#ffb3c2 ctermfg=217 ctermbg=NONE
hi Float         guifg=#ffb3c2 ctermfg=217 ctermbg=NONE
hi Boolean       guifg=#ff8fab ctermfg=205 ctermbg=NONE
hi Identifier    guifg=#f8c8d8 ctermfg=217 ctermbg=NONE
hi Function      guifg=#ec5c7b ctermfg=204 ctermbg=NONE gui=bold
hi Statement     guifg=#ff6f91 ctermfg=203 ctermbg=NONE gui=bold
hi Keyword       guifg=#ff6f91 ctermfg=203 ctermbg=NONE gui=bold
hi Conditional   guifg=#ff6f91 ctermfg=203 ctermbg=NONE
hi Repeat        guifg=#ff6f91 ctermfg=203 ctermbg=NONE
hi Operator      guifg=#e8a2b8 ctermfg=210 ctermbg=NONE
hi PreProc       guifg=#ff8fab ctermfg=205 ctermbg=NONE
hi Include       guifg=#ff8fab ctermfg=205 ctermbg=NONE
hi Define        guifg=#ff8fab ctermfg=205 ctermbg=NONE
hi Macro         guifg=#ff8fab ctermfg=205 ctermbg=NONE
hi Type          guifg=#f2a9c0 ctermfg=210 ctermbg=NONE
hi StorageClass  guifg=#f2a9c0 ctermfg=210 ctermbg=NONE
hi Structure     guifg=#f2a9c0 ctermfg=210 ctermbg=NONE
hi Typedef       guifg=#f2a9c0 ctermfg=210 ctermbg=NONE
hi Special       guifg=#fc91a5 ctermfg=211 ctermbg=NONE
hi SpecialChar   guifg=#fc91a5 ctermfg=211 ctermbg=NONE
hi Delimiter     guifg=#d8b7c3 ctermfg=217 ctermbg=NONE
hi Debug         guifg=#ff8fab ctermfg=205 ctermbg=NONE
hi Underlined    guifg=#fc91a5 ctermfg=211 ctermbg=NONE gui=underline
hi Ignore        guifg=#5a3542 ctermfg=95  ctermbg=NONE
hi Error         guifg=#ffd6dd guibg=#7a1f33 ctermfg=224 ctermbg=125
hi ErrorMsg      guifg=#ffd6dd guibg=#7a1f33 ctermfg=224 ctermbg=125
hi WarningMsg    guifg=#ffb3c2 guibg=#4a2432 ctermfg=217 ctermbg=95
hi Todo          guifg=#1a0d12 guibg=#ec5c7b ctermfg=16  ctermbg=204 gui=bold
hi Title         guifg=#fc91a5 ctermfg=211 ctermbg=NONE gui=bold
hi Directory     guifg=#ff8fab ctermfg=205 ctermbg=NONE gui=bold
hi Question      guifg=#fc91a5 ctermfg=211 ctermbg=NONE

" --- Gutter / misc ---
hi NonText       guifg=#5a3542 ctermfg=95  ctermbg=NONE
hi SpecialKey    guifg=#5a3542 ctermfg=95  ctermbg=NONE
hi Whitespace    guifg=#5a3542 ctermfg=95  ctermbg=NONE
hi EndOfBuffer   guifg=#5a3542 ctermfg=95  ctermbg=NONE

" --- Diff ---
hi DiffAdd       guifg=NONE guibg=#24382a ctermbg=23
hi DiffChange    guifg=NONE guibg=#3a2c1e ctermbg=58
hi DiffDelete    guifg=NONE guibg=#49202c ctermbg=52
hi DiffText      guifg=#ffd6dd guibg=#6e2f45 ctermfg=224 ctermbg=95 gui=bold
