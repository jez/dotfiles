"
" File:       .vimrc
" Author:     Jake Zimmerman <jake@zimmerman.io>
" Modified:   2015 Feb 10
"
" Adapted from Bram Moolenaar's example vimrc.
"
" This vimrc heavily favors Solarized colors. If you don't have your terminal
" configured to use these colors, you should head over to
"
"     http://ethanschoonover.com/solarized
"
" and grab a color theme for your terminal (like iTerm2 or Terminal.app). If
" your terminal doesn't support theming, you'll want to manually change the
" appropriate colors.
"
" INSTALLATION INSTRUCTIONS
"
" Presumably, you've gotten your hands on this file because you forked my
" dotfiles repository. I keep all my Vim plugins as submodules, so after you
" clone you'll have to run
"
"     $ git submodule init
"     $ git submodule update
"
" to grab the required dependencies. Once you've done this, you can either
" manually move the `vimrc` file to `~/.vimrc` and the `vim/` folder to
" `~/.vim`, or you can be a little smarter and use a tool like rcm
" (https://github.com/thoughtbot/rcm) to manage this process.
"
" ISSUES
"
" If you encounter an issue while using this vimrc, please leave a *detailed*
" description of the issue and what'd you expect to happen in the issue
" tracker:
"
"     https://github.com/jez/dotfiles/issues
"
" CONTRIBUTING
"
" These are my personal configuration files, so I might be a little hesitant
" to accept pull requests. If you've fixed a bug though, go ahead and I'll
" take a look at it.

scriptencoding utf-8

let s:script_dir = fnamemodify(resolve(expand('<sfile>:p')), ':h')

" ----- Pathogen and Plugin Settings ----------------------------------------

" Pathogen is in a non-standard location: modify the rtp to reflect that
set runtimepath+=~/.vim/bundle/pathogen

" Let Pathogen take over the runtimepath to make plugins in ~/.vim/bundle work
execute pathogen#infect()

" Generate all helptags on startup
Helptags

" ----- bling/vim-airline settings ----- {{{
" Fancy arrow symbols, requires a patched font
let g:airline_powerline_fonts = 1
" Show PASTE if in paste mode
let g:airline_detect_paste=1
" Don't take up extra space with +/-/~ of 0
let g:airline#extensions#hunks#non_zero_only = 1
" Limit wordcount to where it makes sense
let g:airline#extensions#wordcount#filetypes = '\vhelp|markdown|pandoc|rst|org'
" Always show statusbar
set laststatus=2
" Slightly modify the theme colors
let g:airline_solarized_normal_green = 1
" Fancy stuff in tabline as well
let g:airline#extensions#tabline#enabled = 1
" Don't try to re-init tmuxline every time (I've made special modifications)
let g:airline#extensions#tmuxline#enabled = 0
" Don't use tagbar
let g:airline#extensions#tagbar#enabled = 0
" Don't show line percentage
let g:airline_section_z = airline#section#create(['linenr', 'maxlinenr', ' %3v'])
" Don't use bold anywhere (mode, tab/buffer titles, line number). The terminal
" draws bold as a heavier font, and I only want that for text that's bold.
let g:airline_theme_patch_func = 'AirlineThemePatchNoBold'
function! AirlineThemePatchNoBold(palette) abort
  for l:mode in values(a:palette)
    if type(l:mode) != v:t_dict | continue | endif
    for l:colors in values(l:mode)
      if type(l:colors) == v:t_list && len(l:colors) >= 5
        let l:colors[4] = join(filter(split(l:colors[4], ','), 'v:val !=# "bold"'), ',')
      endif
    endfor
  endfor
endfunction

" }}}
" ----- Raimondi/delimitMate settings ----- {{{
" Define expand return manually, so it plays nice with vim-eunuch
" (can't be a buffer mapping, and easier if it's an <expr> mapping)
" let g:delimitMate_expand_cr = 1
imap <silent><expr> <CR> delimitMate#ExpandReturn()
let g:delimitMate_excluded_regions = ''
augroup mydelimitMate
  au!
  au FileType markdown let b:delimitMate_nesting_quotes = ["`"]
  au FileType pandoc let b:delimitMate_nesting_quotes = ["`"]
  au FileType gitcommit let b:delimitMate_nesting_quotes = ["`"]
  au FileType tex let b:delimitMate_matchpairs = "(:),[:],{:},`:'"
  au FileType html let b:delimitMate_matchpairs = "(:),[:],{:}"
  au FileType pandoc let b:delimitMate_matchpairs = "(:),[:],{:}"
  au FileType eruby let b:delimitMate_matchpairs = "(:),[:],{:}"
  au FileType python let b:delimitMate_nesting_quotes = ['"', "'"]
  au FileType coffee let b:delimitMate_nesting_quotes = ['"', "'"]

  " You have to pick one or the other: get expand space for Ruby code blocks
  " in Markdown files, or no expand space for markdown to-do lists. In to-do
  " list files, you might want to run:
  "
  "     let b:delimitMate_expand_space = 0
  "
  " to turn this behavior off.
  au FileType ruby,pandoc let b:delimitMate_expand_space = 1
augroup END

" }}}
" ----- alvan/vim-closetag ----- {{{
let g:closetag_filenames = '*.html,*.jsx,*.md,*.markdown,*.erb'
let g:closetag_close_shortcut = ''

"  }}}
" ----- neomake/neomake ----- {{{
let g:neomake_error_sign = {
    \ 'text': '✘',
    \ 'texthl': 'Error',
    \ }
let g:neomake_warning_sign = {
    \ 'text': '▲',
    \ 'texthl': 'Todo',
    \ }

let g:neomake_open_list = 0

" Use neomake only as a dependency for other plugins. Otherwise, prefer ALE.
let g:ale_emit_conflict_warnings = 0

" }}}
" ----- w0rp/ale ----- {{{
let g:ale_sign_error = '✘'
let g:ale_sign_warning = '▲'

let g:airline#extensions#ale#enabled = 1

" Open the loclist if there were errors
let g:ale_open_list = 1

" Only lint on save
let g:ale_lint_on_save = 1
let g:ale_lint_on_text_changed = 0
let g:ale_lint_on_enter = 0

nnoremap <leader>et :ALEToggle<CR>
nnoremap <leader>ef :ALEFix<CR>

let g:ale_linters = {}
let g:ale_linters.tex = []
" We're using intero-neovim + Neomake for Haskell errors
let g:ale_linters.haskell = ['hlint']
" For stripe: use 'erubis' instead of 'erubylint'
let g:ale_linters.eruby = ['erubis']
" Use language server for Flow to try things out
let g:ale_linters.javascript = ['eslint', 'flow-language-server']
" CSS warnings were mostly chunderous
let g:ale_linters.css = []
" Using LanguageClient-neovim for Rust
let g:ale_linters.rust = []

let g:ale_linters.ruby = ['ruby']
if fnamemodify(getcwd(), ':p') =~# $HOME.'/stripe/pay-server'
  " Only use rubocop in pay-server (many rules don't make sense elsewhere)
  let g:ale_linters.ruby += ['rubocop']
  let g:ale_ruby_rubocop_executable = 'scripts/bin/rubocop-daemon/rubocop'
endif

" Be sure to never install 'prettier' globally, or you will be running
" prettier on all JavaScript files everywhere.
let g:ale_fixers = {}
let g:ale_fixers.javascript = ['prettier', 'eslint']
let g:ale_fixers.typescript = ['prettier', 'eslint']
let g:ale_fixers.css = ['prettier']
let g:ale_fixers.pandoc = ['prettier']
let g:ale_fixers.markdown = ['prettier']
let g:ale_fixers.reason = ['refmt']
let g:ale_fixers.scala = ['scalafmt']
let g:ale_fixers.rust = ['rustfmt']
let g:ale_fixers.haskell = ['brittany', 'stylish-haskell']
let g:ale_fixers.go = ['gofmt']
let g:ale_fixers.bzl = ['buildifier']
let g:ale_fixers.lua = ['stylua']
let g:ale_javascript_prettier_use_local_config = 1
let g:ale_rust_cargo_check_all_targets = 0

" Don't cd into folder first for shellcheck
let g:ale_sh_shellcheck_cd_buffer = 0

augroup aleMaps
  au FileType javascript let g:ale_fix_on_save = 1
  au FileType css let g:ale_fix_on_save = 1
  au FileType pandoc let g:ale_fix_on_save = 1
  au FileType markdown let g:ale_fix_on_save = 1
  au FileType reason let g:ale_fix_on_save = 1
  au FileType scala let g:ale_fix_on_save = 1
  au FileType rust let g:ale_fix_on_save = 1
  au FileType haskell let g:ale_fix_on_save = 1
  au FileType go let g:ale_fix_on_save = 1
  au FileType bzl let g:ale_fix_on_save = 1
  au FileType lua if filereadable(".stylua.toml") | let g:ale_fix_on_save = 1 | endif

  au FileType javascript nnoremap <silent> <buffer> <leader>t :ALEHover<CR>
augroup END

" ----- Folder-specific settings -----
if filereadable("./.clang-format")
  let g:ale_linters.c = []
  let g:ale_linters.cpp = []

  " Sorbet wants clang-format to put the #include for a *.h file with the same
  " name as the current *.cpp / *.cc file at the top of the #include list
  let g:ale_c_clangformat_options = '-style=file'
  let g:ale_fixers.c = ['clang-format']
  let g:ale_fixers.cpp = ['clang-format']

  augroup aleSorbetMaps
    au FileType c let g:ale_fix_on_save = 1
    au FileType cpp let g:ale_fix_on_save = 1
  augroup END
endif

if filereadable("./compile_commands.json")
  let g:ale_linters.c = []
  let g:ale_linters.cpp = []
endif

if filereadable("build/compile_commands.json")
  let g:ale_linters.c = []
  let g:ale_linters.cpp = []
endif

" }}}
" ----- altercation/vim-colors-solarized settings ----- {{{
if $SOLARIZED ==? 'dark'
  set background=dark
elseif $SOLARIZED ==? 'light'
  set background=light
else
  set background=dark
endif

" Set the colorscheme
colorscheme solarized

" Make splits look more like tmux, with thin chars
" (Has to be after solarized to take effect)
set fillchars+=vert:│
hi VertSplit ctermbg=NONE guibg=NONE
" }}}
" ----- airblade/vim-gitgutter settings ----- {{{
" Give the sign column the line numbers' colors. gitgutter used to do this
" itself (g:gitgutter_override_sign_column_highlight, removed upstream), and
" redid it whenever the colorscheme or 'background' changed.
hi clear SignColumn
hi! link SignColumn LineNr
augroup gitgutterSignColumn
  au!
  au ColorScheme * hi! link SignColumn LineNr
augroup END

" Keep the hunk preview in a split below, and hunk jumps quiet, as before the
" update to upstream gitgutter (which defaults to a floating preview and a
" "Hunk 2 of 7" message).
let g:gitgutter_preview_win_floating = 0
let g:gitgutter_show_msg_on_hunk_jumping = 0

" Mid-rebase, diff against HEAD^ so the signs show the commit being edited.
" Only stats files (no git subprocess), to keep startup fast.
function! s:InRebase() abort
  let dir = getcwd()
  while 1
    let dotgit = dir . '/.git'
    if isdirectory(dotgit)
      let gitdir = dotgit
      break
    elseif filereadable(dotgit)
      " Worktree or submodule: `.git` is a file containing `gitdir: <path>`
      let gitdir = matchstr(get(readfile(dotgit, '', 1), 0, ''), '^gitdir: \zs.*')
      if gitdir !~# '^/'
        let gitdir = dir . '/' . gitdir
      endif
      break
    endif
    let parent = fnamemodify(dir, ':h')
    if parent ==# dir
      return 0
    endif
    let dir = parent
  endwhile
  return isdirectory(gitdir . '/rebase-merge') || isdirectory(gitdir . '/rebase-apply')
endfunction
if empty(get(g:, 'gitgutter_diff_base', '')) && s:InRebase()
  let g:gitgutter_diff_base = 'HEAD^'
endif

nnoremap <leader>ht :GitGutterLineHighlightsToggle<CR>
nnoremap <leader>hm :let g:gitgutter_diff_base = 'master'<CR>:e<CR>
nnoremap <leader>hh :let g:gitgutter_diff_base = 'HEAD^'<CR>:e<CR>
nnoremap <leader>r  :GitGutterUndoHunk<CR>
nnoremap <leader>s  :GitGutterStageHunk<CR>

" overrides these bindings from vanilla Vim
nnoremap gp :GitGutterPrevHunk<CR>
nnoremap gn :GitGutterNextHunk<CR>

" Update signs faster. Proceed at own risk (might be expensive for you).
set updatetime=500

" I have a patched Solarized plugin that sets these groups up
hi! link GitGutterAdd    gitgutterAdd
hi! link GitGutterChange gitgutterChange
hi! link GitGutterDelete gitgutterDelete
hi! link GitGutterChangeDelete gitgutterChange

let g:gitgutter_sign_added = '┃'
let g:gitgutter_sign_modified = '┃'
let g:gitgutter_sign_modified_removed = '┇'
let g:gitgutter_sign_removed = '▁'
let g:gitgutter_sign_removed_first_line = '◥'

" }}}
" ----- tpope/vim-fugitive settings ----- {{{

" These commands got deprecated (:help fugitive-deprecated), but I rely on
" them too much
command! -bang Gblame Git blame<bang>
command! -bang Gcommit Git commit<bang>
let g:fugitive_diffsplit_directional_fit = 1

augroup jez-fugitive
  au!
  " Normally `Enter` in a Gblame view is another way of writing `o`, but I
  " want `Enter` to mean `:`, like I have mapped everywhere else.
  au User FugitivePager silent! unmap <buffer> <CR>
  au User FugitiveObject silent! unmap <buffer> <CR>
  au User FugitiveStageBlob silent! unmap <buffer> <CR>
  au User FugitiveIndex silent! unmap <buffer> <CR>
augroup END

" }}}
" ----- tpope/vim-rhubarb settings ----- {{{

let g:github_enterprise_urls = ['https://git.corp.stripe.com']

" }}}
" ----- tpope/vim-eunuch settings ----- {{{

cabbrev <expr> Mover "Move ".expand("%")

" }}}
" ----- pangloss/vim-javascript ----- {{{
let g:javascript_plugin_flow = 1
" }}}
" ----- mxw/vim-jsx ----- {{{
" Syntax highlighting for JSX
let g:jsx_ext_required = 0

" }}}
" ----- flowtype/vim-flow ----- {{{
" Only use Flow for type information and jump to def
let g:flow#enable = 0
let g:flow#omnifunc = 0

augroup flowMaps
  " Flow has an extra "expand aliases" setting that's not exposed through LSP
  au FileType javascript nnoremap <silent> <buffer> <leader>T :FlowTypeExpandAliases<CR>
  " Standalone jump to def works better than the LSP one w.r.t. imports
  au FileType javascript nnoremap <silent> <buffer> gd :FlowJumpToDef<CR>
augroup END

" }}}
" ----- ntpeters/vim-better-whitespace ----- {{{
" Don't highlight whitespace in git commit messages (for diffs)...
let g:better_whitespace_filetypes_blacklist=['gitcommit', 'fzf']
" ... but strip it on save so that we're still safe
augroup vimBetterWhiteSpace
  autocmd FileType gitcommit autocmd BufWritePre <buffer> StripWhitespace
augroup END

" Use Solarized colors for highlighting
highlight Extrawhitespace ctermbg=red guibg=#dc322f

" }}}
" ----- vim-pandoc/vim-pandoc-syntax ----- {{{
" Default codeblock languages to recognize
let g:pandoc#syntax#codeblocks#embeds#langs = ['ruby', 'bash=zsh']
" Mapping to quickly load new languages
nnoremap <silent> <expr> <leader>` ':PandocHighlight '.expand('<cword>').'<CR>'
let g:pandoc#syntax#conceal#blacklist = ['image', 'atx', 'codeblock_delim', 'inlinemathdollar']

augroup pandocSettings
  au!

  " Indent and de-indent with TAB and SHIFT + TAB
  au FileType pandoc nnoremap <buffer> <TAB> >>
  au FileType pandoc nnoremap <buffer> <S-TAB> <<
  au FileType pandoc inoremap <buffer> <TAB> <C-t>
  au FileType pandoc inoremap <buffer> <S-TAB> <C-d>
augroup END

let g:pandoc#syntax#use_definition_lists = 0
" }}}
" ----- mhinz/grepper ----- {{{
let g:grepper = {}
" Only use rg for grepping
let g:grepper.tools = ['rg']
let g:grepper.tools += ['lg']
let g:grepper.lg = {
      \ 'grepprg':    'lg --no-heading --no-color',
      \ 'grepformat': '%f:%l:%m',
      \ 'escape':     '\^$.*+?()[]{}|',
      \ }
" See ~/.vim/after for more grepper settings
" Highlight search matches (like it were hlsearch)
let g:grepper.highlight = 1
" Don't use the quickfix list. In Neovim 0.4.2, this causes grepper to get
" into a weird state. Repro:
" vim -p foo bar
" :Grepper foo<CR>
" gr
" :Grepper foo<CR>
" Observe that the screen is now irrecoverably half height
" NOTE: This appears to have been fixed (probably in 0.5.0+?) but loclist is
" still preferrable.
let g:grepper.quickfix = 0
" Defalt to searching the entire repo; otherwise, search 'filecwd' (see help)
" let g:grepper.dir = 'repo,filecwd'
let g:grepper.dir = 'filecwd'

" Launch grepper with operator support.
"
" Grepper's operator searches for whatever the motion covered, even nothing.
" A stray `s` in an empty buffer once ran `rg --vimgrep -- ''`, which matches
" every line of every file under the cwd, and nvim used up all the memory
" collecting them until the laptop froze. So skip a query that's empty or only
" whitespace, and hand anything else to GrepperOperator as is (it reads the
" same '[ and '] marks).
function! s:GrepperOperatorUnlessEmpty(type) abort
  let regsave = getreg('"', 1, 1)
  let regtype = getregtype('"')
  let selsave = &selection
  let &selection = 'inclusive'
  if a:type =~? 'v'
    silent execute "normal! gvy"
  elseif a:type ==# 'line'
    silent execute "normal! '[V']y"
  else
    silent execute "normal! `[v`]y"
  endif
  let &selection = selsave
  let query = @@
  call setreg('"', regsave, regtype)

  if query =~# '^\_s*$'
    echo 'grepper: not searching for an empty query'
    return
  endif
  call GrepperOperator(a:type)
endfunction
nnoremap <silent> s :set opfunc=<SID>GrepperOperatorUnlessEmpty<CR>g@
xnoremap <silent> s :<C-u>call <SID>GrepperOperatorUnlessEmpty(visualmode())<CR>

nnoremap <leader>a :Grepper<CR>
nnoremap <leader>* :Grepper -cword -noprompt<CR>

hi link GrepperQuery Normal

" }}}
" ----- romainl/vim-qf ----- {{{
" Because grepper no longer has keybindings in the Quickfix window
let g:qf_mapping_ack_style = 1
" }}}
" ----- neovimhaskell/haskell-vim ----- {{{
let g:haskell_indent_case_alternative = 1
let g:haskell_indent_in = 0
let g:haskell_indent_let_no_in = 0
let g:haskell_indent_if = 2
let g:haskell_indent_before_where = 2
let g:haskell_classic_highlighting = 1
" }}}
" ----- sbdchd/neoformat ----- {{{
let g:neoformat_enabled_haskell = ['brittany', 'stylishhaskell']

if has('linux') && fnamemodify(getcwd(), ':p') =~# '/pay-server/'
   let g:neoformat_enabled_ruby = ['rubyfmt']
   let g:neoformat_ruby_rubyfmt = {
           \ 'exe': 'rubyfmt/bin/rubyfmt',
           \ 'stdin': 1,
           \ 'no_append': 1,
           \ }
endif
augroup neoformatMaps
  au!
  " https://github.com/sbdchd/neoformat/issues/134
  au BufWritePre *.hs       try | undojoin | Neoformat | catch /^Vim\%((\a\+)\)\=:E790/ | silent Neoformat | endtry
  " One day we will make this not do undojion, but it's too good for testing to keep off
  "au BufWritePre *.rb       try            | Neoformat | catch /^Vim\%((\a\+)\)\=:E790/ | silent Neoformat | endtry
  if exists('g:neoformat_enabled_ruby')
    au BufWritePre *.rb       if expand('%:t') !=# '__package.rb' | try | undojoin | Neoformat | catch /^Vim\%((\a\+)\)\=:E790/ | silent Neoformat | endtry | endif
  endif

  au FileType haskell let g:neoformat_run_all_formatters = 1
augroup END
" }}}
" ----- parsonsmatt/intero-neovim ----- {{{
let g:intero_start_immediately = 0
let g:intero_use_neomake = 1

augroup interoMaps
  au!

  au FileType haskell nnoremap <silent> <buffer> <leader>io :InteroOpen<CR><C-W>H
  au FileType haskell nnoremap <silent> <buffer> <leader>ih :InteroHide<CR>
  " au FileType haskell nnoremap <silent> <buffer> <leader>is :InteroStart<CR>
  au FileType haskell nnoremap <silent> <buffer> <leader>ik :InteroKill<CR>

  au FileType haskell nnoremap <silent> <buffer> <leader>ir :w \| :InteroReload<CR>
  au FileType haskell nnoremap <silent> <buffer> <leader>il :InteroLoadCurrentModule<CR>
  au FileType haskell nnoremap <silent> <buffer> <leader>if :InteroLoadCurrentFile<CR>

  au FileType haskell map <silent> <buffer> <leader>t <Plug>InteroGenericType
  au FileType haskell map <silent> <buffer> <leader>T <Plug>InteroType
  au FileType haskell nnoremap <silent> <buffer> <leader>it :InteroTypeInsert<CR>
  " like :InteroInfo, but without echo'ing the message
  au FileType haskell noremap <silent> <buffer> <leader>ii :InteroSend<SPACE>:info<SPACE><C-R><C-W><CR>
  au FileType haskell noremap <silent> <buffer> <leader>in :InteroSend<SPACE>:kind<SPACE><C-R><C-W><CR>

  au FileType haskell nnoremap <silent> <buffer> gd :InteroGoToDef<CR>
  au FileType haskell nnoremap <silent> <buffer> <leader>iu :InteroUses<CR>
  " au FileType haskell nnoremap <silent> <buffer> <leader>ist :InteroSetTargets<SPACE>

  " Yank the 'i' register so that we don't conflict with the unnamed register
  au FileType haskell noremap <silent> <buffer> <leader>is "iy:InteroSend<SPACE><C-R>i<CR>

  au FileType haskell noremap <silent> <buffer> <leader>ic :InteroSend<SPACE>:!clear<CR>
  " Turn warnings off
  au FileType haskell noremap <silent> <buffer> <leader>iw :InteroSend<SPACE>:set -w<CR>
  " Turn warnings on
  au FileType haskell noremap <silent> <buffer> <leader>iW :InteroSend<SPACE>:set -Wall<CR>

  " hoogle bindings (stack install hoogle && hoogle generate)

  " Query hoogle for what's under the cursor, and put it in the intero buffer
  au FileType haskell noremap <silent> <buffer> <leader>iq :InteroSend<SPACE>:!hoogle<SPACE><C-R><C-W><CR>
  " qUery hoogle for a User prompted string
  au FileType haskell noremap <silent> <buffer> <leader>iu :InteroSend<SPACE>:!hoogle<SPACE>
augroup END
" }}}
" ----- junegunn/goyo.vim ----- {{{
nnoremap <silent> <leader>w :Goyo<CR>
" }}}
" ----- jez/vim-better-sml ----- {{{
" Uncomment to have same-width conceal characters
"let g:sml_greek_tyvar_show_tick = 1

"let g:sml_show_all_unused_warnings = 1
"let g:sml_hide_cmlib_unused_warnings = 1
"let g:sml_jump_to_def_new_tab = 1
"let g:sml_repl_backend = 'vimux'

let g:sml_auto_create_def_use = 'always'

augroup smlMaps
  au!
  au FileType sml nnoremap <buffer> <leader>t :SMLTypeQuery<CR>
  au FileType sml nnoremap <buffer> gd :SMLJumpToDef<CR>

  au FileType sml nnoremap <silent> <buffer> <leader>is :SMLReplStart<CR>
  au FileType sml nnoremap <silent> <buffer> <leader>ik :SMLReplStop<CR>
  au FileType sml nnoremap <silent> <buffer> <leader>if :SMLReplBuild<CR>
  au FileType sml nnoremap <silent> <buffer> <leader>io :SMLReplOpen<CR>
  au FileType sml nnoremap <silent> <buffer> <leader>iu :SMLReplUse<CR>
  au FileType sml nnoremap <silent> <buffer> <leader>ic :SMLReplClear<CR>
  au FileType sml nnoremap <silent> <buffer> <leader>ip :SMLReplPrintDepth<CR>
  au FileType sml nnoremap <silent> <buffer> <leader>iz :SMLReplShell<CR>
augroup END

" Check for unused variables
"let g:syntastic_sml_checkers = ["smlnj", "unused"]
" }}}
" ----- raichoo/purescript-vim ----- {{{
let g:purescript_indent_case = 2
" }}}
" ----- FrigoEU/psc-ide-vim ----- {{{
augroup pscide
  au!
  au FileType purescript nnoremap <buffer> <leader>t :<C-U>call PSCIDEtype(PSCIDEgetKeyword(), v:true)<CR>
  au FileType purescript nnoremap <buffer> <leader>S :<C-U>call PSCIDEapplySuggestion()<CR>
  au FileType purescript nnoremap <buffer> <leader>pT :<C-U>call PSCIDEaddTypeAnnotation(matchstr(getline(line(".")), '^\s*\zs\k\+\ze'))<CR>
  au FileType purescript nnoremap <buffer> <leader>pa :<C-U>call PSCIDEaddTypeAnnotation()<CR>
  au FileType purescript nnoremap <buffer> <leader>i :<C-U>call PSCIDEimportIdentifier(PSCIDEgetKeyword())<CR>
  au FileType purescript nnoremap <buffer> <leader>pr :<C-U>call PSCIDEload(0)<CR>
  au FileType purescript nnoremap <buffer> <leader>pp :<C-U>call PSCIDEpursuit(PSCIDEgetKeyword())<CR>
  au FileType purescript nnoremap <buffer> <leader>pc :<C-U>call PSCIDEcaseSplit("!")<CR>
  au FileType purescript nnoremap <buffer> <leader>pe :<C-U>call PSCIDEaddClause("")<CR>
  au FileType purescript nnoremap <buffer> <leader>qa :<C-U>call PSCIDEaddImportQualifications()<CR>
  au FileType purescript nnoremap <buffer> gd :<C-U>call PSCIDEgoToDefinition("", PSCIDEgetKeyword())<CR>
augroup END
" }}}
" ----- benmills/vimux ----- {{{
let g:VimuxOrientation = 'h'
" This is really 'width' because of the above setting
let g:VimuxHeight = '38'
let g:VimuxPromptString = '❯ '

" Focus the Vimux pane
nnoremap <silent> <leader>vi :VimuxInspectRunner<CR>

augroup vimuxMappings
  au!

  au FileType javascript nnoremap <silent> <buffer> <leader>if :VimuxRunCommand 'flow --color=always --message-width="$COLUMNS" \| less -F -X'<CR>
  au FileType javascript nnoremap <silent> <buffer> <leader>id :VimuxRunCommand 'yarn run flowdev'<CR>
  au FileType javascript nnoremap <silent> <buffer> <leader>ij :VimuxRunCommand 'yarn test '.@%<CR>
  au FileType javascript nnoremap <silent> <buffer> <leader>ik :VimuxRunCommand 'yarn run test-browser-tests-only'<CR>
  au FileType javascript nnoremap <silent> <buffer> <leader>ibk :VimuxRunCommand 'yarn run test-browser'<CR>

  au FileType haskell nnoremap <silent> <buffer> <leader>ib :VimuxRunCommand 'stack build'<CR>

  au FileType purescript nnoremap <silent> <buffer> <leader>ib :VimuxRunCommand 'pulp build'<CR>

  au FileType rust nnoremap <silent> <buffer> <leader>if :VimuxRunCommand 'cargo check \| less -F -X'<CR>
  au FileType rust nnoremap <silent> <buffer> <leader>ib :VimuxRunCommand 'cargo build \| less -F -X'<CR>
  au FileType rust nnoremap <silent> <buffer> <leader>id :VimuxRunCommand 'cargo doc --open'<CR>
  au FileType rust nnoremap <silent> <buffer> <leader>ir :VimuxRunCommand 'cargo run'<CR>

  au FileType cpp let g:VimuxResetSequence = 'qa C-u'
  " I have some shell aliases set up for building Sorbet
  au FileType cpp nnoremap <silent> <buffer> <leader>if :VimuxRunCommand 'sbg'<CR>
  au FileType cpp nnoremap <silent> <buffer> <leader>it :VimuxRunCommand 'stg'<CR>

  au FileType scala nnoremap <silent> <buffer> <leader>if :VimuxRunCommand 'scalac "'.bufname("%").'"'<CR>

  au FileType ruby nnoremap <silent> <buffer> <leader>if :VimuxRunCommand 'sorbet "'.bufname("%").'"'<CR>
  au FileType ruby nnoremap <silent> <buffer> <leader>ir :VimuxRunCommand 'ruby "'.bufname("%").'"'<CR>

  au FileType pandoc nnoremap <silent> <buffer> <leader>ip :VimuxRunCommand '_bin/publish "'.bufname("%").'"'<CR>
augroup END
" }}}
" ----- christoomey/vim-tmux-navigator ----- {{{
" The plugin only knows about tmux. When running inside herdr or a herdr-core
" (hc) terminal instead, move between Vim splits, and at the edge ask the
" program around Vim to move to its next pane.
"
" herdr's ctrl+h/j/k/l bindings forward the key to Vim when it's in the
" foreground (see ~/.config/herdr/tmux-compat.sh), mirroring is_vim in
" ~/.config/tmux/new-navigator.conf.
"
" multimux shows hc terminals in tmux panes, but Vim in one can't reach that
" tmux: $TMUX is unset, and tmux may be on another machine. tmux forwards the
" keys when multimux reports Vim in the foreground (is_vim in
" ~/.config/tmux/new-navigator.conf), and Vim asks multimux to move by
" setting the multimux.select-pane label on its own terminal (see
" ~/.local/bin/multimux).
if $TMUX ==# '' && ($HERDR_ENV ==# '1' || ($HC_TERMINAL_ID !=# '' && executable('hc')))
  " The plugin loads after this file, so stop it from clobbering these maps.
  let g:tmux_navigator_no_mappings = 1

  if $HERDR_ENV ==# '1'
    let s:herdr_directions = {'h': 'left', 'j': 'down', 'k': 'up', 'l': 'right'}

    function! s:NavigateOut(direction) abort
      call system('herdr pane focus --pane ' . shellescape($HERDR_PANE_ID)
            \ . ' --direction ' . s:herdr_directions[a:direction])
    endfunction
  else
    let s:hc_moves = 0

    function! s:NavigateOut(direction) abort
      " A new value every time, since multimux acts on each value once.
      let s:hc_moves += 1
      let move = printf('multimux.select-pane=%s.%d.%d',
            \ tr(a:direction, 'hjkl', 'LDUR'), getpid(), s:hc_moves)
      call system('hc label ' . shellescape($HC_TERMINAL_ID) . ' '
            \ . shellescape(move) . ' > /dev/null 2>&1')
    endfunction
  endif

  function! s:Navigate(direction) abort
    let nr = winnr()
    try
      execute 'wincmd ' . a:direction
    catch
      echohl ErrorMsg | echo 'E11: Invalid in command-line window; <CR> executes, CTRL-C quits: wincmd ' . a:direction | echohl None
    endtry
    if nr == winnr()
      call s:NavigateOut(a:direction)
    endif
  endfunction

  nnoremap <silent> <c-h> :call <SID>Navigate('h')<cr>
  nnoremap <silent> <c-j> :call <SID>Navigate('j')<cr>
  nnoremap <silent> <c-k> :call <SID>Navigate('k')<cr>
  nnoremap <silent> <c-l> :call <SID>Navigate('l')<cr>
endif
" }}}
" ----- fzf ----- {{{
nnoremap <C-P> :FZF<CR>

" <CR> to open in new tab, <C-E> for current buffer
let g:fzf_action = {
      \ 'ctrl-m': 'tabedit',
      \ 'ctrl-e': 'edit',
      \ 'ctrl-v': 'vsplit',
      \ 'ctrl-s': 'split',
      \ 'ctrl-r': 'read',
      \ }

let g:fzf_layout = {
      \ 'down': '40%'
      \ }

" }}}
" ----- merlin ----- {{{

" 40ms
" let g:opamconfigvarshare = system('opam config var share 2> /dev/null')
" if !v:shell_error
"   let g:opamshare = substitute(g:opamconfigvarshare,'\n$','','''')
"   execute "set rtp+=" . g:opamshare . "/merlin/vim"
" endif

" nnoremap <leader>x :MerlinClearEnclosing<CR>

" }}}
" ----- godlygeek/Tabularize ----- {{{
nnoremap <leader>\| vip:Tabularize /\|<CR><C-o>
" }}}
" ----- jez/vim-sorbet ----- {{{
if fnamemodify(getcwd(), ':p') !~# $HOME.'/stripe/pay-server'
  let g:sorbet_lsp_extra_args = ['--debug-log-file=/tmp/sorbet-nvim.log']
endif
" }}}
" ----- Shougo/deoplete.nvim ----- {{{
" augroup jezDeoplete
"   au!
"   au FileType ruby nnoremap <silent> <buffer> <leader>ic :call deoplete#enable()<CR>
" augroup END

" call deoplete#custom#option('sources', {
" \ '_': [],
" \ 'ruby': ['LanguageClient'],
" \})
" }}}
" ----- neoclide/coc.nvim ----- {{{
" augroup jezCocVim
"   au!
"   au FileType ruby nnoremap <silent> <buffer> <leader>t :call CocAction('doHover')<CR>
"   au FileType ruby nnoremap <silent> <buffer> gd <Plug>(coc-definition)
"   au FileType ruby nnoremap <silent> <buffer> gy <Plug>(coc-type-definition)
"   au FileType ruby nnoremap <silent> <buffer> ge <Plug>(coc-diagnostic-info)
" augroup END
" inoremap <silent> <expr> <c-space> coc#refresh()
" }}}
" ----- AnsiEsc.vim ----- {{{
let g:no_cecutil_maps = 1
" }}}
" ----- Builtin Vim plugins ----- {{{
" matchit.vim plugin ships with Vim, % jumps between ruby keywords etc.
runtime macros/matchit.vim

" When viewing directories, show nested tree mode
let g:netrw_liststyle=3
" Don't create .netrwhist files
let g:netrw_dirhistmax = 0
let g:yacc_uses_cpp = 1

" }}}

function! SorbetShowSymbolCallback(response) abort
  echom json_encode(a:response)
  if !has_key(a:response, 'result')
    echohl WarningMsg | echo json_encode(a:response) | echohl None
    return
  endif

  call setreg('"', a:response.result.name)

  echo a:response.result.name
endfunction

function! SorbetShowSymbol() abort
  let l:Callback = function('SorbetShowSymbolCallback')
  let l:textDocumentIdentifier = {
        \ 'uri': 'file://'.LSP#filename(),
        \ }
  let l:position = {
        \ 'line': LSP#line(),
        \ 'character': LSP#character(),
        \ }
  let l:textDocumentPositionParams = {
        \ 'textDocument': l:textDocumentIdentifier,
        \ 'position': l:position,
        \ }

  return LanguageClient#Call('sorbet/showSymbol', l:textDocumentPositionParams, l:Callback)
endfunction

au FileType ruby nnoremap <silent> <buffer> <leader>iy :call SorbetShowSymbol()<CR>

" -----------------------------------------------------------------------------
" vim:ft=vim fdm=marker
