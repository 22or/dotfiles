source $VIMRUNTIME/defaults.vim



call plug#begin()
Plug 'prabirshrestha/asyncomplete.vim'
Plug 'prabirshrestha/asyncomplete-file.vim'
Plug 'prabirshrestha/asyncomplete-lsp.vim'
Plug 'prabirshrestha/vim-lsp'
Plug 'mattn/vim-lsp-settings'
Plug 'junegunn/fzf', { 'do': { -> fzf#install() } }
Plug 'junegunn/fzf.vim'
Plug 'kshenoy/vim-signature'
Plug 'Valloric/vim-operator-highlight'
Plug 'wellle/context.vim'
Plug 'liuchengxu/vista.vim'
Plug 'LunarWatcher/auto-pairs'
Plug 'obcat/vim-sclow'
call plug#end()



" LSP LOGS

" let g:lsp_log_verbose = 1
" let g:lsp_log_file = expand('~/.vim/lsp.log')



" VIM-SCLOW

hi SclowSbar ctermbg=NONE ctermfg=darkgray
let g:sclow_sbar_text = '▐'



" AUTO-PAIRS

let g:AutoPairsCompleteOnlyOnSpace = 1
let g:AutoPairsSpaceCompletionRegex = '\S'
let g:AutoPairsAutoBuildSpaceWhitelist = 0
let g:AutoPairsNextCharWhitelist = [')', ']', '}', ',', ';']
let g:AutoPairsMapBS = 1



" VISTA.VIM

let g:vista_default_executive='vim_lsp'	" use vim-lsp as the lsp
let g:vista#renderer#enable_icon=0	" disable icons
nnoremap <silent> <Leader>f :Vista finder<CR>
" Vista patched: changed zz to zt in autoload/vista/finder/fzf.vim

" GTK LOG RECENT FILE

function! IsHeadless()
    " GUI Vim running
    if has("gui_running")
        return 0
    endif

    " No graphical display (X11 / Wayland)
    if empty($DISPLAY) && empty($WAYLAND_DISPLAY)
        return 1
    endif

    " SSH sessions without forwarding
    if exists("$SSH_CONNECTION") && empty($DISPLAY)
        return 1
    endif

    return 0
endfunction

" Import things
if has('python3')
python3 << endpython
import sys
import vim

try:
	sys.path.insert(0, '/usr/lib/python3/dist-packages')
	import gi
	gi.require_version('Gtk', '3.0')
	from gi.repository import Gtk, GLib
	vim.command('let g:gtk_available = 1')
except Exception:
	vim.command('let g:gtk_available = 0')
endpython

function! GtkRecentLog(path)
python3 << endpython
import mimetypes
path = vim.eval("a:path")
uri = GLib.filename_to_uri(path)
mime = mimetypes.guess_type(path)[0] or 'application/octet-stream'
recent_mgr = Gtk.RecentManager.get_default()
try:
    recent_mgr.remove_item(uri)
except Exception:
    pass
data = Gtk.RecentData()
data.app_name = 'vim'
data.app_exec = 'vim %u'
data.mime_type = mime
data.is_private = False
recent_mgr.add_full(uri, data)
GLib.timeout_add(22, Gtk.main_quit)
Gtk.main()
endpython
endfunction


if !IsHeadless() && get(g:, 'gtk_available', 0)
	autocmd BufWritePost *  call system('touch -a ' . shellescape(expand('%:p'))) | call GtkRecentLog(expand("%:p"))
endif
endif



" ASYNCOMPLETE.VIM

inoremap <expr> <Tab>   pumvisible() ? "\<C-n>" : "\<Tab>"
inoremap <expr> <S-Tab> pumvisible() ? "\<C-p>" : "\<S-Tab>"
inoremap <expr> <cr>    pumvisible() ? asyncomplete#close_popup() : "\<cr>"
" autocmd CompleteDone * pclose	" close on done
let g:asyncomplete_auto_completeopt = 0	" prevent completeopt from being overwritten
set completeopt=menuone,noinsert,noselect
set pumheight=10	" limit number of suggestions

" register asyncomplete-file
au User asyncomplete_setup call asyncomplete#register_source(asyncomplete#sources#file#get_source_options({
    \ 'name': 'file',
    \ 'allowlist': ['*'],
    \ 'priority': 10,
    \ 'completor': function('asyncomplete#sources#file#completor')
    \ }))



" CONTEXT.VIM

let g:Context_border_indent = { -> [0, 0] }	" disable border indent
let g:context_highlight_border='LineNr'
let g:context_highlight_tag='LineNr'



" FZF.VIM

let $FZF_DEFAULT_COMMAND='fdfind --type f --hidden --follow . ../..'	" Default search dir
nnoremap <silent> <c-p> :Files<CR>
nnoremap <silent> <c-b> :Buffers<CR>



" VIM-LSP

" disable python style warnings
let g:lsp_settings = {
\   'pylsp-all': {
\     'initialization_options': {
\       'pylsp': {
\         'plugins': {
\			'pycodestyle': {'enabled': v:false}
\         }
\       }
\     }
\   }
\ }

" display hover popups on top and remove borders
augroup lsp_hover_tweaks
    autocmd!
    autocmd User lsp_float_opened if exists('*popup_setoptions') | call popup_setoptions(lsp#ui#vim#output#getpreviewwinid(), {
		\ 'zindex': 1000,
		\ 'borderchars': [' ', ' ', ' ', ' ', ' ', ' ', ' ', ' ']
	\ }) | endif
augroup END

" scroll inside hover buffer
nnoremap <buffer> <expr> <C-j> lsp#scroll(+1)
nnoremap <buffer> <expr> <C-k> lsp#scroll(-1)



" MORE BINDS

" Echoes the highlight class of the hovered text on F1
nnoremap <silent> <F1> :echo "hi<" . synIDattr(synID(line("."),col("."),1),"name")
    \ . '> trans<' . synIDattr(synID(line("."),col("."),0),"name")
    \ . "> lo<" . synIDattr(synIDtrans(synID(line("."),col("."),1)),"name")
    \ . ">"<CR>

" Opens Document Diagnostics on F3
nnoremap <silent> <F3> :LspDocumentDiagnostics<CR>
nnoremap <silent> <F2> :LspHover<Cr>

" Jump to/show definition
nnoremap <silent> gd :LspDefinition<CR>
nnoremap <silent> <F4> :LspPeekDefinition<CR>

" Explorer
nnoremap <leader>e :Explore<CR>

" Invisible insert,delete hack to allow indents on blank lines
" inoremap <CR> <CR><Space><BS>
" nnoremap o o<Space><BS>
" nnoremap O O<Space><BS>



" VIM CONFIG

" Create vim directories if they don't exist
for s:dir in ['~/.vim/undo', '~/.vim/backup', '~/.vim/swap']
    if !isdirectory(expand(s:dir))
        call mkdir(expand(s:dir), 'p')
    endif
endfor

set splitright					" split windows to the right
set splitbelow					" split windows to below
set mouse=						" disable mouse
set undofile					" enable undo history persistence
set undodir=~/.vim/undo			" where undos are stored
set backupdir=~/.vim/backup		" where backups are stored
set directory=~/.vim/swap		" where swap files are stored
set tabstop=4					" number of spaces in one tab
set shiftwidth=4				" number of spaces for one shift command (>>)
set relativenumber						" enable line numbers
set number
let g:netrw_bufsettings = 'noma nomod nu rnu nobl nowrap ro' " netrw
let g:netrw_clipboard = 0		" disable netrw slow clipboard save/restore (clipboard isn't being used anyway)
set cindent						" smarter auto indenter
filetype plugin indent on		" detects syntax rules based on filetype
set breakindent					" Indents word-wrapped lines as much as the 'parent' line
set linebreak					" don't split words when wrapping
autocmd FileType * setlocal formatoptions-=ro " disable continuing comments on o and enter
set signcolumn=yes				" make sign column always visible
autocmd Filetype * setlocal indentkeys-=:	" dont treat : as an indent key

" set window title
if executable('tmux')
	autocmd BufEnter * call system("tmux rename-window " . expand("%:t"))
	autocmd VimLeave * call system("tmux rename-window bash")
endif
autocmd BufEnter * let &titlestring = ' ' . expand("%:t")
set title



" COLORS

set background=dark					" needed for colors to work predictably
let g:lsp_diagnostics_echo_cursor=1	" echo error when cursor hovers the code
let g:lsp_semantic_enabled=1		" enable semantic highlighting
unlet! c_comment_strings			" disable highlighting constants in comments

" lsp
hi LspSemanticVariable ctermfg=none
hi LspSemanticParameter ctermfg=white
hi LspSemanticProperty ctermfg=white
hi LspSemanticClass ctermfg=green
hi LspSemanticMember ctermfg=lightyellow
hi lspReference ctermbg=none
hi LspSemanticModifier ctermfg=none

" vim
hi NonText ctermfg=darkgray
hi StorageClass ctermfg=cyan
hi Type ctermfg=green
hi Comment ctermfg=red
hi Function ctermfg=lightyellow
hi Structure ctermfg=darkblue
hi Statement ctermfg=magenta
hi Keyword ctermfg=darkblue
hi Constant ctermfg=darkmagenta
hi Identifier ctermfg=darkyellow cterm=none
hi Special ctermfg=darkyellow
hi Error ctermbg=darkred
hi MatchParen ctermbg=black ctermfg=white
hi SignColumn ctermbg=none
hi LineNr ctermfg=darkgray
hi SignatureMarkText ctermfg=gray
let g:ophigh_color=8	" operator color

" vim-lsp/asyncomplete
hi PMenu ctermbg=black ctermfg=gray
hi PMenuSel ctermbg=darkgray ctermfg=black
hi link markdownError NONE
hi markdownCode ctermfg=lightgray ctermbg=darkgray

" language-specific
hi def link javaScriptValue Constant
hi def link javaScriptBraces NONE

" vimdiff
hi DiffChange ctermbg=darkgray
hi DiffText ctermfg=black ctermbg=red
