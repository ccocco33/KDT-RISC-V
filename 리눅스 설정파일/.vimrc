" ==========================================
"  서버(MobaXterm 접속) 공통 기본값
" ==========================================
" 서버 locale 이 UTF-8 이 아니어도 한글 주석·자동완성 패턴이 깨지지 않게
set encoding=utf-8
scriptencoding utf-8
set fileencodings=ucs-bom,utf-8,cp949,euc-kr,latin1
" ~/.vimrc 가 있으면 vim 기본 설정(defaults.vim)을 안 읽음 → 꼭 필요한 것만 직접 켬
set nocompatible
set backspace=indent,eol,start   " Backspace 로 줄 앞·들여쓰기·이전 입력도 지움
set ttimeout ttimeoutlen=50      " Esc 반응 빠르게 (MobaXterm 에서 Esc 후 멈칫하는 것 방지)
set ruler showcmd laststatus=2

set number        " 줄 번호
set tabstop=4     " 탭 크기 4칸
set shiftwidth=4  " 자동 들여쓰기 4칸
set autoindent    " 윗줄 들여쓰기 유지

" .v 파일은 항상 Verilog로 인식 (안 그러면 새 파일/짧은 파일을 V 언어로 오인식)
let g:filetype_v = 'verilog'

" ==========================================
"  테마
" ==========================================
syntax on        " 문법 색상 (Verilog 키워드에 색이 들어감)
set background=dark
set hlsearch incsearch     " 검색어 전부 색칠 + 입력 중 미리 색칠 (색칠 지우기 :noh)
" 트루컬러 사용 (MobaXterm 도 지원). 색이 이상하게 나오면 이 줄 앞에 " 를 붙여 끄기
if has('termguicolors') | set termguicolors | endif
set t_ut=
" vim 8.2 등 구버전은 TERM 이 xterm* 일 때만 트루컬러 코드를 채움 → tmux(tmux-256color)에선 비어서 색이 다 사라짐
if empty(&t_8f)
    let &t_8f = "\<Esc>[38;2;%lu;%lu;%lum"
    let &t_8b = "\<Esc>[48;2;%lu;%lu;%lum"
endif
" 테마 : 터미널·vim·tmux 색을 theme 명령으로 한 번에 바꿈 (~/.theme/theme.py)
" 실제 colorscheme 설정은 자동 생성 파일 ~/.vim/theme.vim 에 있음
" 줄번호 색: 어떤 테마든 colorscheme 적용 뒤에 다시 칠함 (연보라 #a6acdf, 커서 줄 번호만 주황 #fab387)
" 줄 전체가 아니라 커서 줄 번호만 강조 (cursorlineopt 가 없는 구버전 vim 이면 생략)
if exists('+cursorlineopt') | set cursorline cursorlineopt=number | endif
augroup linenr_color
    autocmd!
    autocmd ColorScheme * highlight LineNr       guifg=#a6acdf ctermfg=146 guibg=NONE ctermbg=NONE
                      \ | highlight CursorLineNr guifg=#fab387 ctermfg=216 guibg=NONE ctermbg=NONE gui=bold cterm=bold
augroup END
" 커서 위치 색칠 : 커서가 있는 글자를 초록 바탕으로 (MobaXterm 에서 터미널 커서가 잘 안 보여서)
"  vim 이 직접 칠하므로 터미널 종류와 상관없이 보임. 색 바꾸기 → 아래 MyCursor 의 guibg / ctermbg
"  입력 모드에서 줄 끝·빈 줄(칠할 글자가 없는 자리)이면 커서 칸에 초록 빈칸을 띄움 (popup)
"    popup 이 없는 구버전 vim 이면 대신 바로 앞 글자(방금 친 글자)를 칠함
let s:cur_popup = 0
function! s:CursorPopupClose() abort
    if s:cur_popup | call popup_close(s:cur_popup) | let s:cur_popup = 0 | endif
endfunction
function! s:CursorMark() abort
    if get(w:, 'cur_mark', 0) | silent! call matchdelete(w:cur_mark) | let w:cur_mark = 0 | endif
    call s:CursorPopupClose()
    let l:col = col('.')
    if mode() =~# '^[iR]' && l:col > strlen(getline('.'))
        if has('popupwin')
            let s:cur_popup = popup_create(' ', {'line': 'cursor', 'col': 'cursor',
                \ 'highlight': 'MyCursor', 'zindex': 200})
            return
        endif
        if l:col == 1 | return | endif
        let l:col -= 1
    endif
    let w:cur_mark = matchadd('MyCursor', '\%' . line('.') . 'l\%' . l:col . 'c.', 100)
endfunction
function! s:CursorUnmark() abort
    if get(w:, 'cur_mark', 0) | silent! call matchdelete(w:cur_mark) | endif
    let w:cur_mark = 0
    call s:CursorPopupClose()
endfunction
augroup cursor_mark
    autocmd!
    autocmd CursorMoved,CursorMovedI,BufWinEnter,WinEnter * call s:CursorMark()
    " 입력 모드 들어갈 때·나올 때 커서가 안 움직여도 다시 칠함 (한 박자 뒤 : 모드가 바뀐 다음)
    autocmd InsertEnter,InsertLeave * call timer_start(0, {-> s:CursorMark()})
    " 자동완성 목록이 떠 있는 동안은 CursorMovedI 가 안 와서 → 글자 칠 때(TextChangedP)도 다시 칠함
    if exists('##TextChangedP')
        autocmd TextChangedP * call s:CursorMark()
    endif
    autocmd WinLeave * call s:CursorUnmark()   " 다른 창으로 가면 이전 창 표시는 지움
    autocmd ColorScheme * highlight MyCursor guifg=#1e1e2e guibg=#a6e3a1 ctermfg=234 ctermbg=150 gui=bold cterm=bold
augroup END
highlight MyCursor guifg=#1e1e2e guibg=#a6e3a1 ctermfg=234 ctermbg=150 gui=bold cterm=bold
" Explore(netrw) 일반 파일 색: 기본은 Normal(흰색)이라 청록 #94e2d5 로 칠함 (폴더는 Directory 색 그대로)
augroup netrw_color
    autocmd!
    autocmd ColorScheme * highlight netrwPlain guifg=#94e2d5 ctermfg=116 guibg=NONE ctermbg=NONE
augroup END
" 배경색: 어떤 테마든 #45475a (Catppuccin surface1) 로 덮어씀
" EndOfBuffer(~)·Visual 선택색이 원래 #45475a 라 안 보이게 되므로 한 단계 밝은 #585b70 으로
" 배경이 밝아져 글자가 흐려 보이므로 모든 글자색(guifg)을 색조는 그대로, 밝기·채도만 올림
"   밝기 L += (1-L)*0.5 , 채도 S += (1-S)*0.7  (숫자 키우면 더 진해짐)
function! s:Brighten(hex) abort
    let [r, g, b] = map([1, 3, 5], {_, i -> str2nr(a:hex[i : i+1], 16) / 255.0})
    let mx = max([r, g, b]) | let mn = min([r, g, b])
    let l = (mx + mn) / 2 | let d = mx - mn
    let [h, s] = [0.0, 0.0]
    if d > 0
        let s = l > 0.5 ? d / (2 - mx - mn) : d / (mx + mn)
        let h = mx == r ? (g - b) / d + (g < b ? 6 : 0) : mx == g ? (b - r) / d + 2 : (r - g) / d + 4
        let h = h / 6
    endif
    let l += (1 - l) * 0.5 | let s += (1 - s) * 0.7
    let q = l < 0.5 ? l * (1 + s) : l + s - l * s | let p = 2 * l - q
    let out = []
    for t in [h + 1.0/3, h, h - 1.0/3]
        let t = t < 0 ? t + 1 : t > 1 ? t - 1 : t
        let c = t < 1.0/6 ? p + (q - p) * 6 * t : t < 0.5 ? q : t < 2.0/3 ? p + (q - p) * (2.0/3 - t) * 6 : p
        call add(out, float2nr(round(c * 255)))
    endfor
    return printf('#%02x%02x%02x', out[0], out[1], out[2])
endfunction
function! s:BrightenAll() abort
endfunction
augroup my_bg
    autocmd!
    autocmd ColorScheme * call s:BrightenAll()
                      \ | highlight Normal      guibg=#45475a
                      \ | highlight EndOfBuffer guifg=#585b70 guibg=#45475a
                      \ | highlight Visual      guibg=#585b70
                      \ | highlight Search      guifg=#1e1e2e guibg=#f9e2af
                      \ | highlight CurSearch   guifg=#1e1e2e guibg=#fab387
                      \ | highlight IncSearch   guifg=#1e1e2e guibg=#fab387 gui=NONE
augroup END
" 검색 색 : 배경(#45475a)과 테마 기본 Search(#3e5767)가 거의 같아 안 보여서 위에서 노랑/주황으로 다시 칠함
if filereadable(expand('~/.vim/theme.vim'))
    source ~/.vim/theme.vim
else
    " 서버에 gruvbox 가 없으면 vim 기본 테마 desert 로
    try
        colorscheme gruvbox
    catch
        colorscheme desert
    endtry
endif

" ==========================================
"  기타 편의 기능
" ==========================================
call mkdir(expand('~/.vim/swap'), 'p')   " swap 폴더 없으면 생성 (새 서버에 복사했을 때 대비)
set directory=~/.vim/swap// " swap 파일(.swp)을 작업 폴더 대신 ~/.vim/swap 에 저장

" ==========================================
"  vim 창끼리 yy / p 공유 (다른 vim에서 복사한 것도 붙여넣기)
" ==========================================
" 이 vim은 -clipboard 라 vim마다 레지스터가 따로임 → 공용 파일을 클립보드로 사용
" (clipboard_provider 기능: yank/delete 는 파일에 저장, p 는 파일에서 읽음)
if has('clipboard_provider')
    let s:clipfile = expand('~/.vim/.clipboard')
    function! s:ClipCopy(reg, type, lines)
        call writefile([a:type] + a:lines, s:clipfile)
    endfunction
    function! s:ClipPaste(reg)
        if !filereadable(s:clipfile)
            return ['', []]
        endif
        let l:data = readfile(s:clipfile)
        return [get(l:data, 0, ''), l:data[1:]]
    endfunction
    let v:clipproviders['shared'] = {
        \ 'copy':  {'+': function('s:ClipCopy'),  '*': function('s:ClipCopy')},
        \ 'paste': {'+': function('s:ClipPaste'), '*': function('s:ClipPaste')}
        \ }
    set clipmethod^=shared
    set clipboard=unnamedplus
endif

" ==========================================
"  새 .v / .sv 파일 기본 틀 (timescale + module 파일이름(); endmodule)
" ==========================================
function! s:VerilogTemplate()
    let l:name = expand('<afile>:t:r')
    call setline(1, ['`timescale 1ns / 1ps', '', '', 'module ' . l:name . '(', '', '', ');', '', '', 'endmodule'])
    call cursor(5, 1)   " 포트 목록 안에서 시작
endfunction
augroup verilog_template
    autocmd!
    autocmd BufNewFile *.v,*.sv call s:VerilogTemplate()
augroup END

" ==========================================
"  Verilog 편집 보조: 자동완성 목록 + 문법 오류 표시
" ==========================================
" 2글자 이상 입력하면 아래에 후보 목록 표시 (파일 안 단어 + Verilog 키워드 사전)
"  이미 완성된 단어(파일 다른 곳이나 사전에 그대로 있는 단어)를 친 상태면 목록 안 띄움
set completeopt=menuone,noinsert,noselect
function! s:VerilogAutoComplete()
    let l:word = matchstr(getline('.')[: col('.') - 2], '\k\+$')
    " 점이 들어간 단어 (예: option.per) — uvm.dict 의 option.xxx / type_option.xxx 용
    let l:dword = matchstr(getline('.')[: col('.') - 2], '\k\+\.\k*$')
    " Tab 으로 방금 완성한 단어면 목록 다시 띄우지 않음 (글자를 더 치거나 지우면 다시 동작)
    if exists('b:vac_done')
        if l:word ==# b:vac_done || l:dword ==# b:vac_done | return | endif
        unlet b:vac_done
    endif
    " 이미 완성된 단어면 (파일 다른 곳 / verilog.dict / uvm.dict 에 그대로 있음) 목록 안 띄움
    if s:VacIsWord(!empty(l:dword) && !empty(s:UvmMatch(l:dword)) ? l:dword : l:word) | return | endif
    " option. 처럼 점 단어가 uvm.dict 에 있으면 → UvmComplete (설명 같이 표시)
    if !pumvisible() && !empty(l:dword) && !empty(s:UvmMatch(l:dword))
        call feedkeys("\<C-x>\<C-u>", 'n')
        return
    endif
    if !pumvisible() && strchars(l:word) >= 2
        " uvm.dict 에 후보가 있으면 (uvm_xxx, set_type_override, create …) → UvmComplete (일반 단어 + 설명 붙은 UVM 단어), 아니면 일반 단어 완성
        if !empty(s:UvmMatch(l:word))
            call feedkeys("\<C-x>\<C-u>", 'n')
        else
            call feedkeys("\<C-n>", 'n')
        endif
    endif
endfunction
" 목록에서 단어를 골라 완성했을 때 그 단어를 기억
function! s:VerilogAccepted()
    if !empty(v:completed_item)
        let b:vac_done = v:completed_item.word
    endif
endfunction
" 이미 있는 단어인지 : verilog.dict / uvm.dict 단어, 또는 열린 파일들에 같은 단어가 (지금 치는 자리 말고) 또 있음
function! s:VacIsWord(word) abort
    if strchars(a:word) < 2 | return 0 | endif
    if !exists('s:vac_dict')
        let s:vac_dict = {}
        let l:f = expand('~/.vim/dict/verilog.dict')
        for l:line in filereadable(l:f) ? readfile(l:f) : []
            for l:w in split(l:line, '\k\@!.') | let s:vac_dict[l:w] = 1 | endfor
        endfor
        call s:UvmMatch('_')      " uvm.dict 읽어 두기
        for l:it in s:uvm_words | let s:vac_dict[l:it.word] = 1 | endfor
    endif
    if has_key(s:vac_dict, a:word) | return 1 | endif
    if a:word =~# '\.' | return 0 | endif
    let l:pat = '\C\V\<' . escape(a:word, '\') . '\>'
    " 지금 치고 있는 단어도 1개로 세므로 2개 이상이어야 다른 곳에 있는 것
    if get(searchcount({'pattern': l:pat, 'maxcount': 2, 'timeout': 30}), 'total', 0) >= 2 | return 1 | endif
    if exists('*matchbufline')
        for l:b in getbufinfo({'buflisted': 1, 'bufloaded': 1})
            if l:b.bufnr != bufnr('%') && !empty(matchbufline(l:b.bufnr, l:pat, 1, '$')) | return 1 | endif
        endfor
    endif
    return 0
endfunction
" 단어를 다 쳐서 더 길게 이어지는 후보가 없으면 목록 닫기 (예: module 까지 치면 닫힘)
"  이미 완성된 단어면 더 긴 후보가 있어도 닫음 (예: end → endmodule 목록 안 뜸, endm 까지 치면 다시 뜸)
function! s:VerilogCloseDone()
    if !pumvisible() | return | endif
    let l:word = matchstr(getline('.')[: col('.') - 2], '\k\+$')
    let l:dword = matchstr(getline('.')[: col('.') - 2], '\k\+\.\k*$')
    let l:mode = complete_info(['mode']).mode
    " 치다 보니 완성된 단어가 됐으면 목록 닫기 (더 치면 다시 뜸)
    if s:VacIsWord(!empty(l:dword) && !empty(s:UvmMatch(l:dword)) ? l:dword : l:word)
        call feedkeys("\<C-e>", 'n')
        return
    endif
    " 점 단어 (option.xxx) : 일반 목록이 떠 있으면 UvmComplete 목록으로 바꾸고, UvmComplete 목록이면 점 단어 기준으로 비교
    if !empty(l:dword) && !empty(s:UvmMatch(l:dword))
        if l:mode !=# 'function'
            call feedkeys("\<C-e>\<C-x>\<C-u>", 'n')
            return
        endif
        let l:word = l:dword
    endif
    if empty(l:word) | return | endif
    " uv 에서 먼저 뜬 일반 단어 목록(파일 단어 + verilog.dict)이 계속 남아 uvm.dict 가 안 뜨던 문제
    "  → uvm.dict 후보가 생기면 (uvm, set_ty …) 그 목록을 닫고 UvmComplete 목록(설명 포함)으로 바꿈
    if l:mode !=# 'function' && !empty(s:UvmMatch(l:word))
        call feedkeys("\<C-e>\<C-x>\<C-u>", 'n')
        return
    endif
    for l:it in get(complete_info(['items']), 'items', [])
        if l:it.word !=# l:word && stridx(l:it.word, l:word) == 0 | return | endif
    endfor
    call feedkeys("\<C-e>", 'n')
endfunction
" UVM 단어 : ~/.vim/dict/uvm.dict (단어<Tab>설명) 를 읽어 목록 옆에 설명 표시
"  completefunc 로 연결 → 11단계 자동 목록이 uvm.dict 에 후보가 있는 단어에서 Ctrl-x Ctrl-u 로 이 함수를 부름
"  uvm 으로 시작하지 않는 단어 (set_type_override, create …) 는 일반 단어(열린 파일 + verilog.dict)를 앞에, UVM 단어를 뒤에 같이 보여줌
"  (uvm.dict 를 고치면 다음 vim 실행부터 반영)
function! UvmComplete(findstart, base) abort
    if a:findstart
        " 점 단어 (option.per) 가 uvm.dict 에 있으면 그 단어 시작부터 바꿈
        let l:before = getline('.')[: col('.') - 2]
        let l:dstart = match(l:before, '\k\+\.\k*$')
        if l:dstart >= 0 && !empty(s:UvmMatch(l:before[l:dstart :]))
            return l:dstart
        endif
        return match(l:before, '\k*$')
    endif
    let l:uvm = s:UvmMatch(a:base)
    if empty(a:base) || a:base =~? '^uvm' || a:base =~# '\.' | return l:uvm | endif
    " 일반 단어 : 열린 파일들의 단어 + verilog.dict (uvm.dict 에 있는 단어는 설명 붙은 쪽만 남김)
    let l:seen = {}
    for l:it in l:uvm | let l:seen[l:it.word] = 1 | endfor
    let l:seen[a:base] = 1
    let l:words = []
    let l:lines = getline(1, '$')
    for l:b in getbufinfo({'buflisted': 1, 'bufloaded': 1})
        if l:b.bufnr != bufnr('%') | call extend(l:lines, getbufline(l:b.bufnr, 1, '$')) | endif
    endfor
    if !exists('s:vlog_words')
        let s:vlog_words = filereadable(expand('~/.vim/dict/verilog.dict')) ? readfile(expand('~/.vim/dict/verilog.dict')) : []
    endif
    for l:line in l:lines + s:vlog_words
        for l:w in split(l:line, '\k\@!.')
            if !has_key(l:seen, l:w) && stridx(l:w, a:base) == 0
                let l:seen[l:w] = 1
                call add(l:words, {'word': l:w})
            endif
        endfor
    endfor
    return l:words + l:uvm
endfunction
" uvm.dict 에서 base 로 시작하는 단어 (자동 목록을 UvmComplete 로 띄울지 판단할 때도 씀)
function! s:UvmMatch(base) abort
    if !exists('s:uvm_words')
        let s:uvm_words = []
        let l:uf = expand('~/.vim/dict/uvm.dict')
        " uvm.dict 가 없으면 UVM 후보 없이 동작 (없을 때 글자마다 E484 오류 나던 것 방지)
        for l:line in filereadable(l:uf) ? readfile(l:uf) : []
            if l:line =~# '^#' || l:line !~# '\t' | continue | endif
            let [l:w, l:d] = split(l:line, '\t', 1)[0:1]
            call add(s:uvm_words, {'word': l:w, 'menu': l:d})
        endfor
    endif
    if empty(a:base) | return [] | endif
    return filter(copy(s:uvm_words), 'stridx(v:val.word, a:base) == 0')
endfunction
" 자동 목록은 vim 8.1.1418 이상에서만 (complete_info / searchcount / win_execute 필요)
" 그보다 오래된 vim 이면 아래 else 쪽 : 자동으로 뜨지는 않고, 단어 치다가 Tab → 자동완성
if has('patch-8.1.1418')
augroup verilog_edit
    autocmd!
    autocmd FileType verilog,systemverilog setlocal dictionary=~/.vim/dict/verilog.dict complete=.,w,b,k iskeyword+=$
    " UVM 단어는 dictionary(설명 못 띄움) 대신 completefunc 로 → 목록 오른쪽에 설명 표시
    autocmd FileType verilog,systemverilog setlocal completefunc=UvmComplete
    autocmd FileType verilog,systemverilog autocmd! verilog_edit TextChangedI <buffer> call s:VerilogAutoComplete()
    " 목록이 떠 있는 동안의 입력은 TextChangedP 로 들어옴
    autocmd FileType verilog,systemverilog autocmd! verilog_edit TextChangedP <buffer> call s:VerilogCloseDone()
    autocmd FileType verilog,systemverilog autocmd! verilog_edit CompleteDone <buffer> call s:VerilogAccepted()
augroup END
" ↑ / ↓ : 목록에서 단어 고르기 (vim 기본 동작)
" Tab     : 고른 단어로 완성 + 목록 닫기 (아무것도 안 골랐으면 첫 번째 후보로 완성), 목록이 없으면 원래 Tab
inoremap <expr> <Tab> pumvisible() ? (complete_info(['selected']).selected == -1 ? "\<C-n>\<C-y>" : "\<C-y>") : "\<Tab>"
else
    " 구버전 vim : 단어 뒤에서 Tab → 후보 목록 (계속 Tab 이면 다음 후보, Shift-Tab 이전), 줄 앞·공백 뒤에선 원래 Tab
    augroup verilog_edit
        autocmd!
        autocmd FileType verilog,systemverilog setlocal dictionary=~/.vim/dict/verilog.dict complete=.,w,b,k iskeyword+=$
    augroup END
    set completeopt=menuone,longest
    inoremap <expr> <Tab>   pumvisible() ? "\<C-n>" : (col('.') > 1 && getline('.')[col('.') - 2] =~ '\k') ? "\<C-n>" : "\<Tab>"
    inoremap <expr> <S-Tab> pumvisible() ? "\<C-p>" : "\<S-Tab>"
endif

" 문법 오류 표시 (ALE + Verilator): :w 저장 시 검사, 왼쪽에 >> 오류 / -- 경고 + 줄 끝에 메시지
let g:ale_linters = {'verilog': ['verilator'], 'systemverilog': ['verilator']}
let g:ale_linters_explicit = 1          " Verilog 외 다른 파일은 검사 안 함
let g:ale_sign_error = '>>'
let g:ale_sign_warning = '--'
let g:ale_echo_msg_format = '[%linter%] %severity%: %s'
" 입력 중에는 검사 안 함 → :w 저장할 때만 한 번 검사, 결과는 줄 끝에 주석처럼 표시
let g:ale_lint_on_text_changed = 'never'
let g:ale_lint_on_insert_leave = 0
let g:ale_lint_on_enter = 0
let g:ale_lint_on_filetype_changed = 0
let g:ale_lint_on_save = 1
let g:ale_virtualtext_cursor = 'all'
" --timing : #5 / @(posedge clk) / wait 같은 지연 문법을 시뮬레이터처럼 이해 (Verilator 5 는 안 주면 NEEDTIMINGOPT 오류)
let g:ale_verilog_verilator_options = '--timing'
" TB 파일(tb_*.v, sim_file/ 안)은 always #5 clk = ~clk 같은 블로킹(=) 이 정상이라 BLKSEQ 경고 끔
" + new() 인자를 멤버와 같은 이름으로 짓고 this. 로 구분하는 것도 정상이라 VARHIDDEN 경고 끔 (RTL 은 그대로 검사)
augroup ale_tb
    autocmd!
    autocmd BufRead,BufNewFile tb_*.v,tb_*.sv,*/sim_file/*.v,*/sim_file/*.sv
        \ let b:ale_verilog_verilator_options = '--timing -Wno-BLKSEQ -Wno-VARHIDDEN'
augroup END
" covergroup : verilator 가 지원하지 않아 "Unsupported: covergroup" 오류가 뜸 (-Wno 옵션으로도 못 끔)
"  → 검사할 때만 covergroup 블록과 사용처(new / sample / get_coverage)를 지운 임시 복사본으로 verilator 실행
"    (~/.local/bin/verilator-cgstrip, 원본 파일·버퍼는 그대로, covergroup 없는 파일은 verilator 그대로 실행)
augroup ale_covergroup
    autocmd!
    autocmd FileType verilog,systemverilog
        \ let b:ale_command_wrapper = expand('~/.local/bin/verilator-cgstrip') . ' %*'
augroup END
" UVM 파일 : 로컬 verilator 는 UVM 라이브러리를 몰라서 uvm_pkg / `uvm_ 매크로마다 가짜 오류가 뜸
"  → 저장 직전에 파일 안에 uvm_pkg 나 `uvm_ 가 있으면 그 버퍼만 ALE 검사 끄고 기존 표시도 지움
"    (UVM 코드를 지우면 다음 저장부터 다시 검사, UVM 문법 오류는 VCS comp.log 로 확인)
function! s:AleUvmCheck() abort
    " 서버에 ALE 플러그인이 없으면 아무것도 안 함 (없을 때 UVM 파일 저장마다 E117 오류 나던 것 방지)
    if !exists('g:loaded_ale') | return | endif
    if search('\<uvm_pkg\>\|`uvm_', 'nw')
        let b:ale_enabled = 0
        call ale#toggle#ResetBuffer(bufnr(''))
    else
        let b:ale_enabled = 1
    endif
endfunction
augroup ale_uvm
    autocmd!
    autocmd BufWritePre *.v,*.sv,*.svh call s:AleUvmCheck()
augroup END

" ==========================================
"  명령줄 Tab : :s / :g 패턴, / ? 검색 안에서 파일 속 단어로 자동완성
" ==========================================
" 예) :%s/w<Tab> → w_sum, <Tab> → w_cout ... (계속 누르면 다음 후보, 한 바퀴 돌면 원래 글자)
" 그 밖의 명령줄(:e 파일 등)은 원래 Tab 자동완성 그대로
set wildcharm=<C-z>
function! s:CmdTab()
    let l:type = getcmdtype()
    let l:before = getcmdline()[: getcmdpos() - 2]
    let l:in_pat = l:type =~# '[/?]' ||
        \ (l:type ==# ':' && l:before =~# '\v^\s*[%.,$0-9'']*(s%[ubstitute]|g%[lobal]|v%[global])/[^/]*(/[^/]*)?$')
    if !l:in_pat
        return "\<C-z>"
    endif
    let l:word = matchstr(l:before, '\k*$')
    " 방금 Tab 으로 넣은 단어 뒤라면 다음 후보로 교체
    if exists('s:ct') && l:word ==# s:ct.list[s:ct.idx]
        let s:ct.idx = (s:ct.idx + 1) % len(s:ct.list)
        return repeat("\<BS>", strchars(l:word)) . s:ct.list[s:ct.idx]
    endif
    if empty(l:word) | return '' | endif
    let l:words = split(join(getline(1, '$'), ' '), '\k\@!.')
    let l:cands = uniq(sort(filter(l:words, 'v:val =~# "^" . l:word && v:val !=# l:word')))
    if empty(l:cands) | return '' | endif
    let s:ct = {'list': [l:word] + l:cands, 'idx': 1}
    return repeat("\<BS>", strchars(l:word)) . s:ct.list[1]
endfunction
cnoremap <expr> <Tab> <SID>CmdTab()

" ==========================================
"  :Md : 편집 중인 md 를 브라우저에서 실시간 미리보기 (VS Code 처럼)
" ==========================================
" 입력할 때마다 버퍼 내용을 ~/.mdview/live/ 에 쓰면 mdview.py 서버가 브라우저로 바로 보냄 (:w 안 해도 됨)
" 브라우저는 vim 커서 위치를 따라 스크롤. :MdStop 또는 버퍼/vim 을 닫으면 서버 종료
function! s:MdPush(force)
    if empty(get(b:, 'mdlive', {})) | return | endif
    if a:force || b:mdlive.tick != b:changedtick
        call writefile(getline(1, '$'), b:mdlive.file)
        let b:mdlive.tick = b:changedtick
    endif
    let l:line = line('.') - 1
    if a:force || l:line != b:mdlive.line
        call writefile([l:line], b:mdlive.file . '.pos')
        let b:mdlive.line = l:line
    endif
endfunction
function! s:MdUrl(d, ch, msg)
    let a:d.url = a:msg
    echo 'Md: ' . a:msg . ' (브라우저에서 열림, 끄기 :MdStop)'
endfunction
function! s:MdStop(buf)
    let l:d = getbufvar(a:buf, 'mdlive', {})
    if empty(l:d) | return | endif
    call job_stop(l:d.job)
    call delete(l:d.file) | call delete(l:d.file . '.pos')
    call setbufvar(a:buf, 'mdlive', {})
    execute 'autocmd! mdlive * <buffer=' . a:buf . '>'
endfunction
function! s:MdStart()
    if !empty(get(b:, 'mdlive', {})) && job_status(b:mdlive.job) ==# 'run'
        echo 'Md: 이미 실행 중 ' . b:mdlive.url | return
    endif
    call mkdir(expand('~/.mdview/live'), 'p')
    let b:mdlive = {'file': expand('~/.mdview/live/') . getpid() . '_' . bufnr() . '.md', 'tick': -1, 'line': -1, 'url': ''}
    call s:MdPush(1)
    let b:mdlive.job = job_start(['python3', expand('~/.mdview/mdview.py'), 'serve',
        \ b:mdlive.file, expand('%:p:h'), expand('%:t')],
        \ {'out_cb': function('s:MdUrl', [b:mdlive]), 'err_io': 'null'})
    augroup mdlive
        autocmd! * <buffer>
        autocmd TextChanged,TextChangedI,CursorMoved,CursorMovedI <buffer> call s:MdPush(0)
        autocmd BufUnload <buffer> call s:MdStop(str2nr(expand('<abuf>')))
    augroup END
endfunction
command! Md call s:MdStart()
command! MdStop call s:MdStop(bufnr())
" 소문자 :md / :mdstop 도 동작 → 아래 s:CmdLower() 가 Enter 때 :Md / :MdStop 으로 바꿔줌
" (vim 사용자 명령은 대문자로 시작해야 하고, <CR> 매핑이 abbreviation 을 막아서 여기서 처리)

" ==========================================
"  대문자 명령 → 소문자 명령 (:W :WQ :Q! :X :SET NU ...)
" ==========================================
" Caps Lock 이 켜진 채로 : 명령을 쳐도 소문자 명령처럼 실행 (E492 방지)
"  - 명령 이름만 소문자로 바꿈 (:%S/CLEAR/STOP/ 처럼 뒤의 인자 대소문자는 그대로)
"  - :set 계열은 옵션 이름도 소문자로 (:SET NU → :set nu)
"  - :Md 처럼 실제로 있는 대문자 사용자 명령은 그대로
"  - normal 모드 키(J, K, A, O ...)는 건드리지 않음
function! s:CmdLower()
    if getcmdtype() !=# ':' | return | endif
    let l:m = matchlist(getcmdline(), '^\([[:space:]:]*[0-9.,$%;''<>+-]*\)\(\a\+\)\(.*\)$')
    if empty(l:m) | return | endif
    " :md / :mdstop (대소문자 무관, 인자 없을 때) → :Md / :MdStop
    let l:alias = {'md': 'Md', 'mdstop': 'MdStop'}
    if has_key(l:alias, tolower(l:m[2])) && l:m[3] =~# '^[[:space:]]*$'
        call setcmdline(l:m[1] . l:alias[tolower(l:m[2])]) | return
    endif
    " glow 는 대소문자로 구분 (테마 인자도 그대로 넘김)
    "   :Glow          → 그대로 (분할 없는 보기 전용 뷰어)
    "   :glow / :GLOW  → :GlowLive (오른쪽 분할 + 편집하면서 실시간 미리보기)
    if tolower(l:m[2]) ==# 'glow' && l:m[2] !=# 'Glow'
        call setcmdline(l:m[1] . 'GlowLive' . l:m[3]) | return
    endif
    if l:m[2] !~# '\u' | return | endif
    let l:name = tolower(l:m[2])
    " 대문자 이름이 정확히 있는 명령(2)이면 그대로, 소문자 이름이 명령이 아니면 그대로
    if exists(':' . l:m[2]) == 2 || !exists(':' . l:name) | return | endif
    let l:rest = l:m[3]
    if l:name =~# '^\(se\|set\|setl\|setlocal\|setg\|setglobal\)$'
        let l:rest = tolower(l:rest)
    endif
    call setcmdline(l:m[1] . l:name . l:rest)
endfunction
" setcmdline() 이 있는 vim 9.0.1453 이상에서만 (구버전에서 켜면 : 명령 Enter 가 망가짐)
if exists('*setcmdline')
    cnoremap <CR> <Cmd>call <SID>CmdLower()<CR><CR>
endif

" ==========================================
"  Caps Lock 대비: U P W Y → u p w y (normal / visual / operator-pending)
" ==========================================
" 대문자 U(줄 undo), P(앞에 붙여넣기), W(WORD 이동), Y(줄 복사)는 소문자 동작으로 덮어씀
" (diW → diw 처럼 텍스트 오브젝트도 소문자로 동작)
for s:k in ['u', 'p', 'w', 'y']
    execute 'nnoremap ' . toupper(s:k) . ' ' . s:k
    execute 'xnoremap ' . toupper(s:k) . ' ' . s:k
    execute 'onoremap ' . toupper(s:k) . ' ' . s:k
endfor
unlet s:k

" ==========================================
"  md 파일을 vim 안에서 보기 좋게 (플러그인 없이 vim 내장 markdown 문법 사용)
" ==========================================
" ```verilog 같은 코드 블록 안도 해당 언어 색으로 칠함
let g:markdown_fenced_languages = ['verilog', 'systemverilog', 'python', 'bash=sh', 'sh', 'c', 'cpp', 'tcl', 'vim']
" conceallevel=2 : **굵게** `코드` [링크](url) 의 기호를 숨김 (커서가 있는 줄은 원래대로 보임)
" wrap + linebreak : 긴 문장을 단어 단위로 줄바꿈, breakindent : 목록 들여쓰기 유지
augroup md_view
    autocmd!
    autocmd FileType markdown setlocal conceallevel=2 concealcursor= wrap linebreak breakindent
augroup END
" 제목 단계별 색 (catppuccin 팔레트) + 굵게/기울임/코드/표 색 : 어떤 테마든 colorscheme 뒤에 다시 칠함
function! s:MdColors()
    highlight markdownH1 guifg=#f38ba8 gui=bold ctermfg=211 cterm=bold
    highlight markdownH2 guifg=#fab387 gui=bold ctermfg=216 cterm=bold
    highlight markdownH3 guifg=#f9e2af gui=bold ctermfg=223 cterm=bold
    highlight markdownH4 guifg=#a6e3a1 gui=bold ctermfg=150 cterm=bold
    highlight markdownH5 guifg=#89b4fa gui=bold ctermfg=111 cterm=bold
    highlight markdownH6 guifg=#cba6f7 gui=bold ctermfg=183 cterm=bold
    highlight markdownHeadingDelimiter guifg=#6c7086 ctermfg=242
    highlight markdownBold       guifg=#f5c2e7 gui=bold ctermfg=218 cterm=bold
    highlight markdownItalic     guifg=#94e2d5 gui=italic ctermfg=116 cterm=italic
    highlight markdownCode       guifg=#f5e0dc guibg=#313244 ctermfg=224 ctermbg=236
    highlight markdownCodeBlock  guifg=#a6e3a1 ctermfg=150
    highlight markdownListMarker guifg=#fab387 gui=bold ctermfg=216 cterm=bold
    highlight markdownOrderedListMarker guifg=#fab387 gui=bold ctermfg=216 cterm=bold
    highlight markdownBlockquote guifg=#7f849c gui=italic ctermfg=103 cterm=italic
    highlight markdownLinkText   guifg=#89b4fa gui=underline ctermfg=111 cterm=underline
    highlight markdownRule       guifg=#6c7086 ctermfg=242
    highlight mdTablePipe        guifg=#6c7086 ctermfg=242
    highlight mdTableSep         guifg=#6c7086 ctermfg=242
    highlight mdTableHead        guifg=#89dceb gui=bold ctermfg=117 cterm=bold
endfunction
augroup md_colors
    autocmd!
    autocmd ColorScheme * call s:MdColors()
augroup END
call s:MdColors()

" ==========================================
"  Verilog / SV 색 : 역할별로 다른 색 → module / class / task 경계가 잘 보이게
" ==========================================
" 그룹 정의는 ~/.vim/after/syntax/verilog.vim (catppuccin mocha 팔레트)
function! s:VlogColors()
    highlight vlogBlock     guifg=#f38ba8 gui=bold ctermfg=211 cterm=bold
    highlight vlogMethod    guifg=#89b4fa gui=bold ctermfg=111 cterm=bold
    highlight vlogProc      guifg=#fab387 gui=bold ctermfg=216 cterm=bold
    highlight vlogType      guifg=#f9e2af ctermfg=223
    highlight vlogDir       guifg=#94e2d5 ctermfg=116
    highlight vlogSeparator guifg=#b4befe gui=bold ctermfg=147 cterm=bold
    highlight vlogClassName guifg=#a6e3a1 gui=bold ctermfg=150 cterm=bold
endfunction
" class / interface / module 이름 : 파일 안의 class X, interface X, module X 를 찾아서 초록으로 + mailbox, semaphore
" 예) transaction tr;  virtual adder_interface vif;  mailbox #(transaction) mbox;  reg_a U_REG(...);
" 열 때 + 저장할 때 + 입력 모드 나갈 때 다시 찾음 (다른 파일에 정의된 class 는 못 찾음)
function! s:VlogClassNames()
    if &filetype !~# '^\(verilog\|systemverilog\)$' | return | endif
    silent! syntax clear vlogClassName
    let l:names = ['mailbox', 'semaphore']
    for l:line in getline(1, '$')
        let l:m = matchlist(l:line, '^\s*\%(virtual\s\+\)\?\%(class\|interface\|module\)\s\+\(\h\w*\)')
        if !empty(l:m) | call add(l:names, l:m[1]) | endif
    endfor
    execute 'syntax keyword vlogClassName ' . join(uniq(sort(l:names)))
endfunction
augroup vlog_classnames
    autocmd!
    autocmd Syntax verilog,systemverilog call s:VlogClassNames()
    autocmd BufWritePost,InsertLeave * call s:VlogClassNames()
augroup END
augroup vlog_colors
    autocmd!
    autocmd ColorScheme * call s:VlogColors()
augroup END
call s:VlogColors()

" ==========================================
"  .log 파일 : 검색한 단어가 들어간 줄 전체를 색칠  (/DRIVER → DRIVER 있는 줄만 배경색)
" ==========================================
" 검색어 자체는 기존 Search(노랑) 그대로, 줄 나머지는 LogSearchLine 배경
" :noh 하면 줄 색도 같이 사라짐, 다른 단어로 검색(/ ? * # n N)하면 그 단어 기준으로 바뀜
function! s:LogLineHl() abort
    let l:pat = (expand('%:e') ==? 'log' && v:hlsearch && @/ !=# '') ? @/ : ''
    if get(w:, 'loghl_pat', '') ==# l:pat | return | endif
    if get(w:, 'loghl_id', 0) | silent! call matchdelete(w:loghl_id) | endif
    let w:loghl_id  = 0
    let w:loghl_pat = l:pat
    if l:pat !=# ''
        " \m : 검색어에 \v 등이 있어도 바깥 괄호가 깨지지 않게 magic 으로 되돌림
        " 우선순위 -1 : 검색어(hlsearch) 색이 줄 색 위에 보이도록
        let w:loghl_id = matchadd('LogSearchLine', '\m^.*\%(' . l:pat . '\m\).*$', -1)
    endif
endfunction
function! s:LogColors()
    highlight LogSearchLine guibg=#2f5d6b ctermbg=24
endfunction
augroup log_search_line
    autocmd!
    " / ? 검색은 명령줄을 나간 직후에 @/ 가 바뀌므로 timer 로 한 박자 뒤에 처리
    if exists('##CmdlineLeave')
        autocmd CmdlineLeave /,\?,: call timer_start(0, {-> s:LogLineHl()})
    endif
    autocmd CursorMoved,BufWinEnter,WinEnter * call s:LogLineHl()
    autocmd ColorScheme * call s:LogColors()
augroup END
call s:LogColors()

" ==========================================
"  :glow (= :GlowLive) : 편집 중인 md 를 오른쪽 창에 실시간 렌더링 (터미널용 md 뷰어 glow)
"  :Glow               : 분할 없이 지금 창 전체에 렌더링해서 보기만 (아래쪽 s:GlowView)
" ==========================================
" 입력을 멈추면 다시 렌더링 → 저장 안 한 내용도 보임 (insert 모드 중엔 1초 멈췄을 때 / Esc 누르면 바로)
" (렌더링 한 번에 vim 이 잠깐 멈추므로, 타이핑 중 짧게 쉴 때마다 렌더링하면 렉처럼 느껴짐 → insert 중엔 간격을 늘림)
" VS Code 처럼 미리보기가 편집 커서를 따라 스크롤 (커서 줄이 미리보기에서도 같은 높이에 오고 밑줄 표시)
" 미리보기만 따로 보고 싶으면 Ctrl-w l 로 넘어가서 j/k·Ctrl-d/u (또는 마우스 휠), Ctrl-w h 로 편집 창 복귀
" 끄기: :glow 한 번 더, 또는 미리보기 창에서 q. 편집 창을 닫으면 같이 꺼짐
" (glow -t 도 파일 변경을 감지하지만 다시 읽을 때마다 맨 위로 돌아가서, 렌더링 결과를 vim 이 직접 띄움)
" 색 테마: 기본 vim, :glow <이름> / :Glow <이름> 으로 바꾸기 (Tab 자동완성, 둘이 공유, vim 켜져 있는 동안 유지)
"   vim        = 지금 vim 화면 색 그대로 (제목 H1~H6·굵게·기울임·코드·인용·링크 색 + SV 코드 블록 색)
"                렌더링할 때마다 vim 의 highlight 를 읽어서 glow 테마(json)를 새로 만듦 → vim 테마를 바꾸면 따라 바뀜
"   catppuccin = catppuccin mocha 고정 색 (~/.config/glow/catppuccin.json)
let s:glow_styles = {'vim': '', 'catppuccin': expand('~/.config/glow/catppuccin.json'),
    \ 'dracula': 'dracula', 'tokyo-night': 'tokyo-night', 'pink': 'pink', 'dark': 'dark', 'light': 'light'}
let g:glow_style = get(g:, 'glow_style', 'vim')
let s:glow_vim_json = tempname() . '-glow-vim.json'
" vim highlight 그룹의 실제 색 (#rrggbb). 없으면 기본값
function! s:GlowHl(group, attr, default)
    let l:c = synIDattr(synIDtrans(hlID(a:group)), a:attr . '#')
    return l:c =~# '^#\x\{6}$' ? l:c : a:default
endfunction
" 지금 vim 색으로 glow 테마 json 만들기
function! s:GlowVimStyle()
    let l:fg  = s:GlowHl('Normal', 'fg', '#cdd6f4')
    let l:dim = s:GlowHl('markdownRule', 'fg', '#6c7086')
    let l:st = {
        \ 'document':    {'block_prefix': "\n", 'block_suffix': "\n", 'color': l:fg, 'margin': 2},
        \ 'paragraph': {}, 'text': {}, 'list': {'level_indent': 2},
        \ 'heading':     {'block_suffix': "\n", 'bold': v:true},
        \ 'block_quote': {'indent': 1, 'indent_token': '▎ ', 'italic': v:true,
        \                 'color': s:GlowHl('markdownBlockquote', 'fg', l:dim)},
        \ 'strong':      {'bold': v:true, 'color': s:GlowHl('markdownBold', 'fg', l:fg)},
        \ 'emph':        {'italic': v:true, 'color': s:GlowHl('markdownItalic', 'fg', l:fg)},
        \ 'strikethrough': {'crossed_out': v:true, 'color': l:dim},
        \ 'hr':          {'color': l:dim, 'format': "\n────────────────────────────────────────\n"},
        \ 'item':        {'block_prefix': '• '},
        \ 'enumeration': {'block_prefix': '. ', 'color': s:GlowHl('markdownListMarker', 'fg', l:fg)},
        \ 'task':        {'ticked': '[✓] ', 'unticked': '[ ] '},
        \ 'link':        {'color': s:GlowHl('markdownLinkText', 'fg', l:fg), 'underline': v:true},
        \ 'link_text':   {'color': s:GlowHl('markdownLinkText', 'fg', l:fg), 'bold': v:true},
        \ 'image':       {'color': s:GlowHl('markdownLinkText', 'fg', l:fg), 'underline': v:true},
        \ 'image_text':  {'color': l:dim, 'format': 'Image: {{.text}} →'},
        \ 'code':        {'prefix': ' ', 'suffix': ' ', 'color': s:GlowHl('markdownCode', 'fg', l:fg),
        \                 'background_color': s:GlowHl('markdownCode', 'bg', '#313244')},
        \ 'table':       {'color': l:fg},
        \ 'definition_list': {}, 'definition_term': {}, 'definition_description': {'block_prefix': "\n🠶 "},
        \ 'html_block': {}, 'html_span': {}}
    " 제목: vim 처럼 # 개수 + 단계별 색
    for l:i in range(1, 6)
        let l:st['h' . l:i] = {'prefix': repeat('#', l:i) . ' ', 'bold': v:true,
            \ 'color': s:GlowHl('markdownH' . l:i, 'fg', l:fg)}
    endfor
    " ``` 코드 블록: vim 의 SV 역할별 색에 최대한 맞춤 (glow 는 키워드를 역할별로 못 나눠서 대표 색만)
    let l:C = {g -> {'color': s:GlowHl(g, 'fg', l:fg)}}
    let l:st.code_block = {'color': l:fg, 'margin': 2, 'chroma': {
        \ 'text': {'color': l:fg}, 'name': {'color': l:fg}, 'punctuation': {'color': l:fg},
        \ 'operator': l:C('Operator'),
        \ 'comment': l:C('Comment'), 'comment_preproc': l:C('PreProc'),
        \ 'keyword': l:C('vlogBlock'), 'keyword_reserved': l:C('vlogBlock'),
        \ 'keyword_namespace': l:C('vlogBlock'), 'keyword_type': l:C('vlogType'),
        \ 'name_function': l:C('vlogMethod'), 'name_class': l:C('vlogClassName'),
        \ 'name_builtin': l:C('Special'), 'name_constant': l:C('Constant'),
        \ 'literal_number': l:C('Number'), 'literal_string': l:C('String'),
        \ 'literal_string_escape': l:C('Special')}}
    call writefile([json_encode(l:st)], s:glow_vim_json)
    return s:glow_vim_json
endfunction
" glow -s 에 넘길 값 (vim 이면 그때그때 json 생성)
function! s:GlowStyleArg()
    return g:glow_style ==# 'vim' ? s:GlowVimStyle() : s:glow_styles[g:glow_style]
endfunction
" 켜져 있을 때: src 편집 버퍼, win 미리보기 창, tmp 렌더링용 임시 파일, top 미리보기 스크롤 위치
" 줄 끝의 (색 코드 + 빈칸) 반복을 지우는 sed 식
let s:glow_trim = 's/((\x1b\[[0-9;]*m)* (\x1b\[0?m)?)+$//'
let s:glow = {}
function! s:GlowComplete(lead, line, pos)
    return filter(sort(keys(s:glow_styles)), 'v:val =~# "^" . a:lead')
endfunction
function! s:Glow(...)
    if a:0 && !empty(a:1)
        if !has_key(s:glow_styles, a:1)
            echo 'Glow: 없는 테마 ' . a:1 . ' (' . join(sort(keys(s:glow_styles)), ', ') . ')' | return
        endif
        let g:glow_style = a:1
        " 이미 켜져 있으면 테마만 바꿔서 다시 렌더링
        if !empty(s:glow) | call s:GlowRender() | return | endif
    elseif !empty(s:glow)
        call s:GlowStop() | return
    endif
    if !executable('glow')
        echo 'Glow: glow 가 없음 (~/.local/bin/glow)' | return
    endif
    let l:src = bufnr()
    let l:cur = win_getid()
    botright vnew
    setlocal bufhidden=wipe buftype=nofile noswapfile nonumber norelativenumber signcolumn=no
    let s:glow = {'src': l:src, 'win': win_getid(), 'tmp': tempname() . '.md', 'timer': -1,
        \ 'job': v:null, 'n': 0, 'top': -1, 'ratio': line('.', l:cur) * 1.0 / line('$', l:cur)}
    call win_gotoid(l:cur)
    augroup glow_live
        autocmd!
        execute 'autocmd TextChanged,TextChangedI,InsertLeave,BufWritePost <buffer=' . l:src . '> call s:GlowSchedule()'
        execute 'autocmd QuitPre <buffer=' . l:src . '> call s:GlowQuitPre()'
        execute 'autocmd BufWinLeave,BufUnload <buffer=' . l:src . '> call timer_start(0, {-> s:GlowCheck()})'
        autocmd WinClosed * call timer_start(0, {-> s:GlowCheck()})
        autocmd VimResized * call s:GlowSchedule()
        execute 'autocmd CursorMoved,CursorMovedI <buffer=' . l:src . '> call s:GlowSync()'
        autocmd WinScrolled * call s:GlowSync()
    augroup END
    call s:GlowRender()
endfunction
" 입력이 멈추고 0.4초 뒤에 렌더링 (글자 칠 때마다 렌더링하지 않도록)
function! s:GlowSchedule()
    if empty(s:glow) | return | endif
    call timer_stop(s:glow.timer)
    let s:glow.timer = timer_start(mode() =~# '^[iR]' ? 1000 : 300, {-> s:GlowRender()})
endfunction
" 버퍼 내용 → 임시 파일 → 화면 밖(hidden) 터미널에서 glow 실행. 끝나면 s:GlowShow 가 미리보기 창에 띄움
function! s:GlowRender()
    if empty(s:glow) | return | endif
    if win_id2win(s:glow.win) == 0 || !bufloaded(s:glow.src)
        call s:GlowStop() | return
    endif
    " 이전 렌더링이 아직 도는 중이면 조금 뒤에 다시
    if s:glow.job isnot v:null && job_status(s:glow.job) ==# 'run'
        call s:GlowSchedule() | return
    endif
    call writefile(getbufline(s:glow.src, 1, '$'), s:glow.tmp)
    if s:glow.n > 0
        let s:glow.top = getwininfo(s:glow.win)[0].topline
    endif
    let s:glow.n += 1
    let l:w = winwidth(s:glow.win)
    " glow 는 줄 끝 빈칸까지 한 칸씩 색 코드를 붙여 출력함 (class.md 기준 3.8MB) → vim 이 처리하느라 멈칫함
    "   sed 로 줄 끝 빈칸+색 코드만 지움 (0.7MB, 보이는 글자는 같음). 파이프라도 색이 나오게 CLICOLOR_FORCE
    let l:buf = term_start(['sh', '-c', 'glow -s "$1" -w "$2" "$3" | sed -E "$4"', 'sh',
        \  s:GlowStyleArg(), string(l:w - 2), s:glow.tmp, s:glow_trim],
        \ {'hidden': 1, 'norestore': 1, 'term_name': 'Glow#' . s:glow.n,
        \  'env': {'CLICOLOR_FORCE': '1', 'COLORTERM': 'truecolor'},
        \  'term_cols': l:w, 'term_rows': max([winheight(s:glow.win), 5]),
        \  'exit_cb': {j, st -> timer_start(30, {-> s:GlowShow()})}})
    let s:glow.pending = l:buf
    let s:glow.job = term_getjob(l:buf)
endfunction
function! s:GlowShow()
    if empty(s:glow) || !bufexists(get(s:glow, 'pending', -1)) | return | endif
    let l:buf = remove(s:glow, 'pending')
    if win_id2win(s:glow.win) == 0 | call s:GlowStop() | return | endif
    let l:n = getbufinfo(l:buf)[0].linecount
    " 처음엔 편집 커서 위치 비율로, 그다음부터는 보던 위치 그대로
    let l:top = s:glow.top > 0 ? s:glow.top : float2nr(s:glow.ratio * l:n) - 3
    let l:top = min([max([l:top, 1]), l:n])
    call setbufvar(l:buf, '&bufhidden', 'wipe')
    call win_execute(s:glow.win, ['noautocmd buffer ' . l:buf,
        \ 'setlocal nonumber norelativenumber signcolumn=no cursorline',
        \ 'let &l:statusline = " Glow 미리보기 · ' . g:glow_style . '  (q 닫기)"',
        \ 'nnoremap <buffer><silent><nowait> q <Cmd>call ' . expand('<SID>') . 'GlowStop()<CR>',
        \ 'call winrestview({"lnum": ' . l:top . ', "topline": ' . l:top . '})'])
    let s:glow.map = s:GlowBuildMap(l:buf)
    " 편집 창에 있으면 커서 위치로 맞춤 (미리보기 창에 가 있으면 보던 위치 그대로)
    if bufnr() == s:glow.src | call s:GlowSync() | endif
endfunction
" 비교용 정규화: 공백, md 기호(# * ` | > - :), glow 가 그리는 표 선·글머리표·인용 막대를 지움
" (원본·렌더링 양쪽에 똑같이 적용 → "| **a** | b |" 와 "a │ b" 가 같은 글자로 비교됨)
function! s:GlowKey(s)
    " \u2500-\u259f = 표 선(─│┼ …)·막대(▌▎ …) 전부 (vim 테마의 인용문 막대 ▎ 도 여기 포함)
    return substitute(a:s, '[[:space:]#*`|>•:\u2500-\u259f-]', '', 'g')
endfunction
" 여러 줄을 한 번에 정규화 (줄마다 함수를 부르면 수천 줄에서 느려서 → 합쳐서 substitute 한 번)
function! s:GlowKeys(lines)
    return split(substitute(join(a:lines, "\n"), '[ \t\r#*`|>•:\u2500-\u259f-]', '', 'g'), "\n", 1)
endfunction
" 기준점 표: 원본의 글자 있는 줄 ↔ 렌더링 결과에서 그 줄이 시작하는 줄
"   원본 줄 앞 8글자로 렌더링 결과를 위에서부터 순서대로 찾음 (직전 기준점 뒤 60줄 안에서만)
"   못 찾는 줄(``` 줄, 문단 중간에 이어 붙는 줄, 표 구분선 등)은 건너뜀
" 렌더링 줄 찾기 : 앞 2글자 색인(idx)에서 후보만 확인 → 전체를 처음부터 훑지 않아서 빠름
"   pos : 글자별로 어디까지 봤는지 (j 는 계속 커지기만 하므로 이미 지난 후보는 다시 안 봄)
"   수천 줄을 도는 계산이라 vim9 컴파일 함수(def)로 작성 → 일반 function 보다 훨씬 빠름 (주석은 # )
" vim9 def 는 vim 9.0 이상에서만. 구버전이면 아래 else 의 빈 함수 (미리보기 스크롤 맞춤만 빠짐)
if v:version >= 900
def s:GlowFind(prev: list<string>, idx: dict<list<number>>, pos: dict<number>, key: string, j: number, lim: number): number
    var h = strcharpart(key, 0, 2)
    var c: list<number> = has_key(idx, h) ? idx[h] : []
    var p: number = get(pos, h, 0)
    while p < len(c) && c[p] < j
        p += 1
    endwhile
    pos[h] = p
    while p < len(c) && c[p] < j + lim
        if stridx(prev[c[p]], key) == 0
            return c[p]
        endif
        p += 1
    endwhile
    return -1
enddef
def s:GlowBuildMap(pbuf: number): list<list<number>>
    var src: list<string> = s:GlowKeys(getbufline(s:glow.src, 1, '$'))
    var prev: list<string> = s:GlowKeys(getbufline(pbuf, 1, '$'))
    var idx: dict<list<number>> = {}
    for n in range(len(prev))
        var h = strcharpart(prev[n], 0, 2)
        if !has_key(idx, h)
            idx[h] = []
        endif
        add(idx[h], n)
    endfor
    var result: list<list<number>> = []
    var pos: dict<number> = {}
    var j = 0
    for i in range(len(src))
        var key = strcharpart(src[i], 0, 8)
        if strchars(key) < 2
            continue
        endif
        var k = s:GlowFind(prev, idx, pos, key, j, 60)
        # 60줄 안에서 못 찾으면: 앞 12글자로 400줄까지 더 찾아서 다시 맞춤
        #   (긴 인용문·표처럼 짝이 안 맞는 구간이 길어도 그 아래가 통째로 멈추지 않게)
        if k < 0 && strchars(key) >= 6
            k = s:GlowFind(prev, idx, copy(pos), strcharpart(src[i], 0, 12), j, 400)
        endif
        if k >= 0
            add(result, [i + 1, k + 1])
            j = k + 1
        endif
    endfor
    return result
enddef
else
function! s:GlowBuildMap(pbuf)
    return []
endfunction
endif
" 편집 커서 줄(또는 바로 위의 기준점 줄)을 미리보기에서 찾아
" 편집 창 화면과 같은 높이(같은 화면 줄)에 오게 스크롤 + 그 줄을 cursorline 으로 표시
function! s:GlowSync()
    if empty(s:glow) || bufnr() != s:glow.src || win_id2win(s:glow.win) == 0 | return | endif
    if bufname(winbufnr(s:glow.win)) !~# '^Glow#' | return | endif
    let l:map = get(s:glow, 'map', [])
    let l:cur = line('.')
    " 커서 줄 이하에서 가장 가까운 기준점 (이진 탐색)
    let [l:lo, l:hi, l:a] = [0, len(l:map) - 1, -1]
    while l:lo <= l:hi
        let l:mid = (l:lo + l:hi) / 2
        if l:map[l:mid][0] <= l:cur
            let [l:a, l:lo] = [l:mid, l:mid + 1]
        else
            let l:hi = l:mid - 1
        endif
    endwhile
    let [l:s, l:p] = l:a < 0 ? [1, 1] : l:map[l:a]
    " 기준점 줄이 편집 창의 몇 번째 화면 줄에 있는지 (화면 밖이면 커서 기준으로 계산)
    let l:sp = screenpos(win_getid(), l:s, 1)
    let l:row = l:sp.row > 0 ? l:sp.row - win_screenpos(0)[0] + 1 : winline() - (l:cur - l:s)
    let l:row = max([l:row, 1])
    let l:top = min([max([l:p - l:row + 1, 1]), line('$', s:glow.win)])
    call win_execute(s:glow.win, 'call winrestview({"lnum": ' . l:p . ', "topline": ' . l:top . '})')
endfunction
" 편집 창을 :q 할 때 미리보기만 남지 않도록 먼저 닫음
function! s:GlowQuitPre()
    if !empty(s:glow) && len(win_findbuf(s:glow.src)) <= 1 | call s:GlowStop() | endif
endfunction
" 미리보기 창이 닫혔거나 편집 버퍼가 화면에서 사라지면 끄기
function! s:GlowCheck()
    if empty(s:glow) | return | endif
    if win_id2win(s:glow.win) == 0 || !bufloaded(s:glow.src) || empty(win_findbuf(s:glow.src))
        call s:GlowStop()
    endif
endfunction
function! s:GlowStop()
    if empty(s:glow) | return | endif
    let l:g = s:glow
    let s:glow = {}
    call timer_stop(l:g.timer)
    augroup glow_live
        autocmd!
    augroup END
    call delete(l:g.tmp)
    " 렌더링 중이던(아직 창에 안 띄운) 터미널 버퍼 정리
    if bufexists(get(l:g, 'pending', -1))
        execute 'silent! bwipeout!' l:g.pending
    endif
    if win_id2win(l:g.win) > 0 && winnr('$') > 1
        execute win_id2win(l:g.win) . 'close'
    endif
endfunction
command! -nargs=? -complete=customlist,s:GlowComplete GlowLive call s:Glow(<q-args>)

" ---------- :Glow : 보기 전용 뷰어 (창 분할 없음) ----------
" 지금 창에서 md 버퍼를 렌더링 결과로 바꿔서 보여줌 (저장 안 한 내용도 보임, 편집 커서 위치 근처부터)
" j/k·Ctrl-d/u·gg/G·/검색 으로 읽기, q 또는 :Glow 한 번 더 → 원래 편집 버퍼로 돌아감
let s:gv = {}
function! s:GlowView(...)
    " 이미 뷰어 화면이면 닫기 (토글)
    if bufname() =~# '^GlowView#' | call s:GlowViewClose() | return | endif
    if a:0 && !empty(a:1)
        if !has_key(s:glow_styles, a:1)
            echo 'Glow: 없는 테마 ' . a:1 . ' (' . join(sort(keys(s:glow_styles)), ', ') . ')' | return
        endif
        let g:glow_style = a:1
    endif
    if !executable('glow')
        echo 'Glow: glow 가 없음 (~/.local/bin/glow)' | return
    endif
    if !empty(s:gv) && s:gv.job isnot v:null && job_status(s:gv.job) ==# 'run' | return | endif
    let l:n = get(s:gv, 'n', 0) + 1
    let s:gv = {'src': bufnr(), 'win': win_getid(), 'tmp': tempname() . '.md', 'n': l:n,
        \ 'ratio': line('.') * 1.0 / line('$'), 'job': v:null}
    call writefile(getline(1, '$'), s:gv.tmp)
    let l:w = winwidth(0)
    let l:buf = term_start(['sh', '-c', 'glow -s "$1" -w "$2" "$3" | sed -E "$4"', 'sh',
        \  s:GlowStyleArg(), string(l:w - 2), s:gv.tmp, s:glow_trim],
        \ {'hidden': 1, 'norestore': 1, 'term_name': 'GlowView#' . l:n,
        \  'env': {'CLICOLOR_FORCE': '1', 'COLORTERM': 'truecolor'},
        \  'term_cols': l:w, 'term_rows': max([winheight(0), 5]),
        \  'exit_cb': {j, st -> timer_start(30, {-> s:GlowViewShow()})}})
    let s:gv.buf = l:buf
    let s:gv.job = term_getjob(l:buf)
endfunction
function! s:GlowViewShow()
    if empty(s:gv) || !bufexists(get(s:gv, 'buf', -1)) | return | endif
    call delete(s:gv.tmp)
    if win_id2win(s:gv.win) == 0
        execute 'silent! bwipeout!' s:gv.buf | let s:gv = {} | return
    endif
    let l:n = getbufinfo(s:gv.buf)[0].linecount
    let l:top = min([max([float2nr(s:gv.ratio * l:n) - 3, 1]), l:n])
    " 저장 안 한 편집 버퍼도 창에서 내려갈 수 있게 (hidden 옵션 없이) → 돌아올 때 원래 값으로
    let s:gv.bh = getbufvar(s:gv.src, '&bufhidden')
    call setbufvar(s:gv.src, '&bufhidden', 'hide')
    call setbufvar(s:gv.buf, '&bufhidden', 'wipe')
    call win_execute(s:gv.win, ['noautocmd buffer ' . s:gv.buf,
        \ 'setlocal nonumber norelativenumber signcolumn=no cursorline',
        \ 'let &l:statusline = " Glow 보기 · ' . g:glow_style . '  (q 닫기 · :glow 분할 편집)"',
        \ 'nnoremap <buffer><silent><nowait> q <Cmd>call ' . expand('<SID>') . 'GlowViewClose()<CR>',
        \ 'call winrestview({"lnum": ' . l:top . ', "topline": ' . l:top . '})'])
    call win_gotoid(s:gv.win)
endfunction
function! s:GlowViewClose()
    if empty(s:gv) | return | endif
    let l:v = s:gv
    let s:gv = {}
    if bufexists(l:v.src)
        if bufname() =~# '^GlowView#' | execute 'noautocmd buffer' l:v.src | endif
        call setbufvar(l:v.src, '&bufhidden', get(l:v, 'bh', ''))
    endif
    if bufexists(get(l:v, 'buf', -1)) | execute 'silent! bwipeout!' l:v.buf | endif
endfunction
command! -nargs=? -complete=customlist,s:GlowComplete Glow call s:GlowView(<q-args>)

" ==========================================
"  Caps Lock / 한글 표시 : 켜져 있으면 vim 오른쪽 위에 CAPS / 한 띄움
" ==========================================
" 터미널 vim 은 키 상태를 알 수 없어서 Windows powershell(~/.vim/keystate.ps1)이 0.2초마다 확인 → 바뀔 때만 숫자 출력
" (1: Caps Lock, 2: 한글, 3: 둘 다). 한/영은 앞 창이 터미널일 때만 갱신. vim 이 켜질 때 시작, vim 을 닫으면 같이 꺼짐
let s:key_popups = []
let s:key_state = 0
function! s:KeyShow()
    call map(s:key_popups, 'popup_close(v:val)')
    let s:key_popups = []
    let l:col = &columns
    " 오른쪽 끝부터: CAPS, 그 왼쪽에 한
    for [l:bit, l:text, l:hl] in [[1, ' CAPS ', 'CapsLockInd'], [2, ' 한 ', 'HangulInd']]
        if and(s:key_state, l:bit)
            call add(s:key_popups, popup_create(l:text, {'line': 1, 'col': l:col, 'pos': 'topright',
                \ 'highlight': l:hl, 'zindex': 300}))
            let l:col -= strdisplaywidth(l:text) + 1
        endif
    endfor
endfunction
function! s:KeyState(msg)
    let s:key_state = str2nr(trim(a:msg))
    call s:KeyShow()
endfunction
function! s:KeyOff()
    if exists('s:key_job') && job_status(s:key_job) ==# 'run'
        call ch_sendraw(s:key_job, "off\n")
    endif
endfunction
function! s:KeyEscMap()
    nnoremap <silent> <Esc> <Cmd>call <SID>KeyOff()<CR><Esc>
    xnoremap <silent> <Esc> <Cmd>call <SID>KeyOff()<CR><Esc>
endfunction
function! s:KeyStart()
    let l:ps1 = '\\wsl.localhost\' . $WSL_DISTRO_NAME . substitute(expand('~/.vim/keystate.ps1'), '/', '\\', 'g')
    let s:key_job = job_start(['powershell.exe', '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', l:ps1],
        \ {'cwd': '/mnt/c', 'out_cb': {ch, msg -> s:KeyState(msg)}, 'err_io': 'null'})
endfunction
if has('popupwin') && executable('powershell.exe') && !empty($WSL_DISTRO_NAME) && filereadable(expand('~/.vim/keystate.ps1'))
    " Esc 뒤에 오는 키를 기다리는 시간 (방향키 같은 터미널 코드 구분용). 기본값은 1초라 Esc 매핑이 굼떠짐
    set ttimeout ttimeoutlen=50
    augroup key_ind
        autocmd!
        " 색: 어떤 테마든 CAPS 는 주황 바탕(#fab387, 커서 줄 번호와 같음), 한 은 파랑 바탕(#89b4fa)
        autocmd ColorScheme * highlight CapsLockInd guifg=#1e1e2e guibg=#fab387 ctermfg=234 ctermbg=216 gui=bold cterm=bold
                          \ | highlight HangulInd   guifg=#1e1e2e guibg=#89b4fa ctermfg=234 ctermbg=111 gui=bold cterm=bold
        autocmd VimEnter * call s:KeyStart()
        autocmd VimResized * if s:key_state | call s:KeyShow() | endif
        " Esc 를 누르면 (Insert / Normal / Visual 상관없이) powershell 에 off 보냄 → 한글이면 영어로 + Caps Lock 끔
        "  - Insert 는 InsertLeave 로, Normal / Visual 은 <Esc> 매핑으로
        "  - <Esc> 매핑은 vim 시작 0.5초 뒤에 검 (시작할 때 터미널이 보내는 응답 코드가 매핑에 먹히지 않게)
        autocmd InsertLeave * call s:KeyOff()
        autocmd VimEnter * call timer_start(500, {-> s:KeyEscMap()})
        autocmd VimLeavePre * if exists('s:key_job') | call job_stop(s:key_job, 'kill') | endif
    augroup END
    highlight CapsLockInd guifg=#1e1e2e guibg=#fab387 ctermfg=234 ctermbg=216 gui=bold cterm=bold
    highlight HangulInd   guifg=#1e1e2e guibg=#89b4fa ctermfg=234 ctermbg=111 gui=bold cterm=bold
endif

" ==========================================
"  ga : 현재 문단(빈 줄 사이)의 = / <= 위치를 세로로 맞춤 (플러그인 없이)
"  ==, !=, >= 는 무시, // 주석 줄은 건너뜀, u 한 번으로 되돌리기
"  (vim 기본 ga = 커서 글자 코드 보기 → :ascii 로 사용)
" ==========================================
function! s:AlignEq() abort
    if getline('.') =~ '^\s*$' | return | endif
    let l:first = search('^\s*$', 'bnW') + 1
    let l:last  = search('^\s*$', 'nW')
    let l:last  = l:last ? l:last - 1 : line('$')
    let l:rows  = []
    let l:width = 0
    for l:n in range(l:first, l:last)
        let l:line = getline(l:n)
        let l:m = matchlist(l:line, '^\(.\{-}\)\s*\(<=\|[=!<>]\@<!==\@!\)\s*\(.*\)$')
        if l:line =~ '^\s*//' || empty(l:m) | continue | endif
        call add(l:rows, [l:n, l:m[1], l:m[2], l:m[3]])
        let l:width = max([l:width, strdisplaywidth(l:m[1]) + len(l:m[2])])
    endfor
    for [l:n, l:left, l:op, l:right] in l:rows
        call setline(l:n, l:left . repeat(' ', l:width - strdisplaywidth(l:left) - len(l:op) + 1) . l:op . ' ' . l:right)
    endfor
endfunction
nnoremap <silent> ga :call <SID>AlignEq()<CR>

" ==========================================
"  gs : 현재 문단(빈 줄 사이) 자동 정렬 (Visual 모드면 선택한 줄만)
"   1) 선언     input/output/inout/parameter/localparam + logic/wire/reg/bit/int... + [폭] + 이름 → 열 맞춤
"   2) 포트연결 .name (sig) / name();  → ( 위치
"   3) case     IDLE : / 3'd0 :   → : 위치  ([7:0], ?:, ::, begin : 이름 은 제외)
"   4) 대입     = / <=            → ga 와 같음 (if/for/while 줄 제외)
"   5) 주석     코드 뒤 // 주석   → // 위치
"   0) 들여쓰기 begin/end · fork/join · case · { } 구조대로 문장 첫 줄만 (문단 첫 줄 기준, verilog/systemverilog 만)
"  붙어 있는(+들여쓰기 같은) 줄끼리만 맞춤, 문자열 "..." · /* */ 안은 건드리지 않음
"  해당하는 줄만 바뀌고 // 로 시작하는 줄은 건너뜀, u 한 번으로 되돌리기
"  (vim 기본 gs = sleep → 덮어씀)
" ==========================================
function! s:AlignPad(str, width) abort
    return a:str . repeat(' ', a:width - strdisplaywidth(a:str))
endfunction

" 정렬 대상이 아닌 줄 표시: /* */ 블록 주석 안 = 'block', // 로 시작 = 'line'
function! s:AlignMarkSkip(first, last) abort
    let s:askip = {}
    let l:in = 0
    for l:n in range(1, a:last)
        let l:line = substitute(getline(l:n), '//.*', '', '')
        let l:was  = l:in
        let l:s = l:line
        while 1
            if l:in
                let l:i = stridx(l:s, '*/') | if l:i < 0 | break | endif
                let l:in = 0 | let l:s = l:s[l:i + 2 :]
            else
                let l:i = stridx(l:s, '/*') | if l:i < 0 | break | endif
                let l:in = 1 | let l:s = l:s[l:i + 2 :]
            endif
        endwhile
        if l:was || l:in || l:line =~ '/\*'
            let s:askip[l:n] = 'block'
        elseif getline(l:n) =~ '^\s*//'
            let s:askip[l:n] = 'line'
        endif
    endfor
endfunction

" 붙어 있는 줄끼리만 묶음 (byindent 면 들여쓰기도 같아야 함)
"  - // 주석 줄은 건너뛰고 묶음 유지, 그 외 맞지 않는 줄이 나오면 묶음 끊김
function! s:AlignGroups(first, last, Parse, byindent) abort
    let l:groups = []
    let l:cur    = []
    let l:ind    = -1
    for l:n in range(a:first, a:last)
        if get(s:askip, l:n, '') ==# 'line' | continue | endif
        let l:r = get(s:askip, l:n, '') ==# 'block' ? [] : a:Parse(l:n)
        let l:i = a:byindent ? strdisplaywidth(matchstr(getline(l:n), '^\s*')) : 0
        if empty(l:r) || l:i != l:ind
            if len(l:cur) >= 2 | call add(l:groups, l:cur) | endif
            let l:cur = []
            let l:ind = empty(l:r) ? -1 : l:i
        endif
        if !empty(l:r) | call add(l:cur, l:r) | endif
    endfor
    if len(l:cur) >= 2 | call add(l:groups, l:cur) | endif
    return l:groups
endfunction

" 한 패스: pat 에 맞는 줄을 [왼쪽, 구분자, 오른쪽] 으로 나눠 구분자 위치를 맞춤
" a:1 (선택) : 구분자 없이 이름만 있는 줄 패턴 → 묶음을 끊지 않고 폭 계산에만 넣음 (줄은 안 바꿈)
function! s:AlignPass(first, last, pat, skip, fmt, byindent, ...) abort
    let l:soft  = a:0 ? a:1 : ''
    let l:Parse = {n -> s:AlignSplit(n, a:pat, a:skip, l:soft)}
    for l:rows in s:AlignGroups(a:first, a:last, l:Parse, a:byindent)
        let l:width = 0
        for [l:n, l:left, l:op, l:right] in l:rows
            let l:width = max([l:width, strdisplaywidth(l:left) + (a:fmt ==# 'right' ? len(l:op) : 0)])
        endfor
        for [l:n, l:left, l:op, l:right] in l:rows
            if l:op == '' | continue | endif   " 이름만 있는 줄은 그대로
            if a:fmt ==# 'right'      " = / <= : 연산자 오른쪽 끝을 맞춤
                let l:new = l:left . repeat(' ', l:width - strdisplaywidth(l:left) - len(l:op) + 1) . l:op . ' ' . l:right
            elseif a:fmt ==# 'tight'  " ( : 이름 바로 뒤에 공백 패딩
                let l:new = s:AlignPad(l:left, l:width) . ' ' . l:op . l:right
            else                      " 'spaced' : 앞뒤 공백 한 칸
                let l:new = s:AlignPad(l:left, l:width) . ' ' . l:op . (l:right == '' ? '' : ' ' . l:right)
            endif
            if l:new !=# getline(l:n) | call setline(l:n, l:new) | endif
        endfor
    endfor
endfunction

function! s:AlignSplit(n, pat, skip, soft) abort
    let l:line = getline(a:n)
    if a:skip != '' && l:line =~ a:skip | return [] | endif
    let l:m = matchlist(l:line, a:pat)
    if empty(l:m)
        let l:s = a:soft == '' ? [] : matchlist(l:line, a:soft)
        return empty(l:s) ? [] : [a:n, l:s[1], '', '']
    endif
    return [a:n, substitute(l:m[1], '\s\+$', '', ''), l:m[2], substitute(l:m[3], '\s\+$', '', '')]
endfunction

" 사용자 자료형 (kind_e / transaction / pkg::state_t / mailbox #(transaction) / virtual uart_if)
let s:decl_ctype = '\%(virtual\s\+\%(interface\s\+\)\=\)\=\h\w*\%(::\h\w*\)*\%(\s*#\s*([^()]*)\)\='
" 변수 이름 (a / mem [0:3] / a, b)
let s:decl_names = '\h\w*\%(\s*\[[^\]]*\]\)*\%(\s*,\s*\h\w*\%(\s*\[[^\]]*\]\)*\)*'
" 사용자 자료형 자리에 오면 선언이 아닌 단어 (return x; / disable fork; / class foo; ...)
let s:decl_notype = '^\%(return\|disable\|wait\|class\|module\|interface\|package\|program\|import\|export'
    \ . '\|extends\|begin\|end\w*\|fork\|join\w*\|else\|case[xz]\=\|default\|typedef\|assign\|force\|release'
    \ . '\|deassign\|function\|task\|bind\|if\|for\|foreach\|while\|repeat\|forever\|break\|continue\)$'

" 선언 줄 하나를 [줄, 들여쓰기, [방향, 자료형, 폭], 나머지] 로 나눔
"  방향 열 : input / output / inout / parameter / localparam + rand / randc / const / static / local / protected
"  자료형  : logic / bit / int ... 또는 사용자 자료형 (이름 + ; 로 끝나는 단순 선언일 때만)
function! s:AlignDeclSplit(n) abort
    let l:dir  = '\%(\%(input\|output\|inout\|parameter\|localparam\|randc\=\|const\|static\|local\|protected\)\>\s*\)*'
    let l:type = '\%(\%(var\s\+\)\=\%(logic\|wire\|reg\|bit\|byte\|shortint\|int\|longint\|integer\|time\|real\|string\|tri\|event\|genvar\)\>\%(\s\+\%(signed\|unsigned\)\>\)\=\)'
    let l:pat  = '^\(\s*\)\(' . l:dir . '\)\(' . l:type . '\)\=\s*\(\%(\[[^\]]*\]\s*\)*\)\(\h.*\)$'
    let l:m = matchlist(getline(a:n), l:pat)
    if empty(l:m) | return [] | endif
    let [l:dir, l:typ, l:wid, l:rest] = [trim(substitute(l:m[2], '\s\+', ' ', 'g')), l:m[3], l:m[4], l:m[5]]
    " 기본 자료형이 없으면 사용자 자료형인지 확인 (rand kind_e kind; / transaction tr; / input state_t st,)
    if l:typ == '' && l:wid == ''
        let l:c = matchlist(l:rest, '^\(' . s:decl_ctype . '\)\%(\s*\(\%(\[[^\]]*\]\s*\)\+\)\|\s\+\)\('
            \ . s:decl_names . '\s*\([;,]\)\=\s*\%(//.*\)\=\)$')
        " ; / , 로 안 끝나면 마지막 포트(방향 있음)만 인정
        if !empty(l:c) && matchstr(l:c[1], '^\h\w*') !~# s:decl_notype && (l:c[4] != '' || l:dir != '')
            let [l:typ, l:wid, l:rest] = [l:c[1], l:c[2], l:c[3]]
        elseif l:dir == '' || matchstr(l:rest, '^\h\w*') =~# s:decl_notype || l:rest =~# '^\%(virtual\|automatic\|extern\|pure\)\>'
            " 자료형 없이 방향만 있는 포트(input a,)는 선언, static function ... 같은 머리줄은 아님
            return []
        endif
    endif
    " 이름 뒤 ; , 앞 공백 지움 (o_tx    ; → o_tx;), 문자열이 있는 줄은 그대로
    if l:rest !~ '"'
        let l:ci   = match(l:rest, '//')
        let l:code = l:ci < 0 ? l:rest : l:rest[: l:ci - 1]
        let l:cmt  = l:ci < 0 ? '' : l:rest[l:ci :]
        let l:code = substitute(substitute(l:code, '\s\+\([;,]\)', '\1', 'g'), '\s\+$', '', '')
        let l:rest = l:code . (l:cmt == '' ? '' : ' ' . l:cmt)
    endif
    let l:cols = [l:dir, substitute(l:typ, '\s\+', ' ', 'g'), substitute(l:wid, '\s\+', '', 'g')]
    return [a:n, l:m[1], l:cols, substitute(l:rest, '\s\+$', '', '')]
endfunction

" 선언 줄: 방향 / 자료형 / 폭 / 나머지 4열로 맞춤
"  붙어 있는 선언 줄은 들여쓰기가 달라도 한 묶음 → 들여쓰기를 묶음 첫 줄에 맞춤
function! s:AlignDecl(first, last) abort
    " ); 처럼 괄호가 닫히는 줄(포트 목록 끝) 다음에서 묶음을 끊음 → 함수 몸통 선언과 섞이지 않게
    let l:all = []
    for l:grp in s:AlignGroups(a:first, a:last, function('s:AlignDeclSplit'), 0)
        call add(l:all, [])
        for l:r in l:grp
            call add(l:all[-1], l:r)
            let l:c = substitute(l:r[3], '"[^"]*"\|//.*', '', 'g')
            if s:AlignCount(l:c, ')') > s:AlignCount(l:c, '(') | call add(l:all, []) | endif
        endfor
    endfor
    for l:rows in filter(l:all, 'len(v:val) >= 2')
        let l:ind0 = l:rows[0][1]
        let l:w = [0, 0, 0]
        for l:r in l:rows
            for l:i in range(3)
                let l:w[l:i] = max([l:w[l:i], strdisplaywidth(l:r[2][l:i])])
            endfor
        endfor
        " 방향(input 등)이 없는 줄이 섞이면 방향+자료형을 한 열로 합침 (logic 줄이 밀리지 않게)
        if len(filter(copy(l:rows), 'v:val[2][0] == ""')) && len(filter(copy(l:rows), 'v:val[2][0] != ""'))
            let l:w = [0, 0, l:w[2]]
            for l:r in l:rows
                let l:r[2] = ['', join(filter(l:r[2][0:1], 'v:val != ""'), ' '), l:r[2][2]]
                let l:w[1] = max([l:w[1], strdisplaywidth(l:r[2][1])])
            endfor
        endif
        for [l:n, l:indent, l:cols, l:rest] in l:rows
            let l:new = l:ind0
            for l:i in range(3)
                if l:w[l:i] | let l:new .= s:AlignPad(l:cols[l:i], l:w[l:i]) . ' ' | endif
            endfor
            let l:new .= l:rest
            if l:new !=# getline(l:n) | call setline(l:n, l:new) | endif
        endfor
    endfor
endfunction

" 들여쓰기 칸 수(cols)로 줄 앞 공백을 다시 만듦 (원래 탭으로 시작한 줄은 탭, 공백이면 공백)
function! s:AlignSetIndent(n, cols) abort
    let l:line = getline(a:n)
    let l:tabs = l:line =~ '^\t' ? 1 : l:line =~ '^ ' ? 0 : !&expandtab
    let l:ws = l:tabs ? repeat("\t", a:cols / &tabstop) . repeat(' ', a:cols % &tabstop) : repeat(' ', a:cols)
    call setline(a:n, l:ws . substitute(l:line, '^\s*', '', ''))
endfunction

let s:ind_end   = '\%(end\|endcase\|endfunction\|endtask\|endclass\|endmodule\|endinterface\|endpackage\|endprogram'
    \ . '\|endgroup\|endproperty\|endsequence\|endclocking\|endgenerate\|endspecify\|endchecker\|join\|join_any\|join_none\)\>'
" 한 줄에서 차례로 읽는 토큰: begin / fork / end... / join... / `xxx_begin / `xxx_end / '{ { } ( ) [ ]
let s:ind_tok   = '\<begin\>\|\%(\%(disable\|wait\)\s\+\)\@<!\<fork\>\|\<' . s:ind_end
    \ . '\|`\w\+_begin\>\|`\w\+_end\>\|''\={\|}\|[()[\]]'
" 줄 첫머리로 블록을 여는 것 (extern / pure / import 는 몸통이 없으니 제외)
let s:ind_head  = '^\%(\%(\%(virtual\|static\|protected\|local\|automatic\)\s\+\)*\%(function\|task\)\>'
    \ . '\|\%(unique0\=\s\+\|priority\s\+\)\=\%(case[xz]\=\|randcase\|randsequence\)\>'
    \ . '\|\%(default\s\+\)\=clocking\>\|covergroup\>\|property\>\|sequence\>\|generate\>\|specify\>\|checker\>\)'
" class / module 같은 바깥 틀: 몸통 들여쓰기는 파일 스타일 그대로 (class 안을 탭 2개로 쓰는 경우 등)
let s:ind_box   = '^\%(\%(virtual\s\+\)\=class\|interface\s\+class\|module\|macromodule\|interface\|package\|program\)\>'

function! s:AlignCount(str, pat) abort
    return len(split(substitute(a:str, a:pat, "\x01", 'g'), "\x01", 1)) - 1
endfunction

let s:ind_ctl   = '^\%(\%(end\|}\)\s*\%(:\s*\h\w*\s*\)\=\)\=\%(else\>\|\%(if\|for\|foreach\|while\|repeat\|always\w*\|initial\|final\|forever\)\>\)'

function! s:AlignIsCloser(tok) abort
    return a:tok =~# '^\%(' . s:ind_end . '\|`\w\+_end\|}\)$'
endfunction

" 들여쓰기: begin/end · fork/join · case · function/task · { } 구조대로
"  - 파일 처음부터 구조를 읽고, 범위 안의 줄만 고침
"  - 문장 첫 줄 : 블록 안이면 (여는 줄 + shiftwidth), end / } / join 은 여는 줄과 같은 칸
"  - begin 없는 if(..) / else / IDLE: 다음 한 줄 문장 : 한 칸 더 (따로 쓴 begin 은 if 와 같은 칸)
"  - 이어지는 줄 (여러 줄 인자 등) : 문장 첫 줄이 움직인 만큼 같이 옮김
"  - 기준 칸 : 범위 바로 앞의 같은 블록 문장 줄 (class 몸통을 탭 2개로 쓰는 등 기존 스타일 유지)
"    class / module 몸통 첫 줄은 그대로 두고 그 칸을 몸통 기준으로 씀
"  - // 주석 줄은 바로 아래 코드 줄과 같은 칸이었으면 같이 옮김
"  - /* */ 안, `define `ifdef 같은 전처리 줄은 건드리지 않음
function! s:AlignIndent(first, last) abort
    if &filetype !~# '^\(verilog\|systemverilog\)$' | return | endif
    let l:sw    = shiftwidth()
    let l:stack = []      " [몸통 칸(-1 = 아직 모름), 닫는 줄 칸]
    let l:brace = []      " { 종류 : 'b' 블록 / 'e' 값 ('{..}, {a,b})
    let l:paren = 0       " 안 닫힌 ( [ '{ 개수
    let l:done  = 1       " 앞 문장이 끝났는지
    let l:stmt  = 0       " 지금 문장 첫 줄의 (고친 뒤) 칸
    let l:delta = 0       " 지금 문장 첫 줄이 움직인 칸 수
    let l:mac   = 0       " 지금 문장이 `매크로(...) 호출인지
    let l:cont  = 0       " `define 이 \ 로 이어지는 중
    let l:todo  = []
    let l:cmts  = []
    let l:ctl   = 0       " 앞 줄이 begin 없는 if(..) / else / for(..) / IDLE: 머리줄
    let l:scode = ''      " 지금 문장 첫 줄 코드      " 아직 칸을 정하지 못한 // 주석 줄 (아래 코드 줄을 따라감)
    for l:n in range(1, a:last)
        let l:raw = getline(l:n)
        if l:cont | let l:cont = l:raw =~ '\\\s*$' | continue | endif
        if l:raw =~ '^\s*$' || has_key(s:askip, l:n)
            if get(s:askip, l:n, '') ==# 'line' && l:n >= a:first | call add(l:cmts, l:n) | endif
            continue
        endif
        if l:raw =~ '^\s*`\%(define\|undef\|ifn\=def\|elsif\|else\|endif\|include\|timescale\|default_nettype\|resetall\|celldefine\|endcelldefine\|pragma\|line\)\>'
            let l:cont = l:raw =~ '\\\s*$'
            continue
        endif
        let l:code = substitute(l:raw, '"\%(\\.\|[^"\\]\)*"', '""', 'g')
        let l:code = trim(substitute(substitute(l:code, '/\*.\{-}\*/', ' ', 'g'), '//.*', '', ''))
        let l:cur  = indent(l:n)
        let l:box  = l:code =~ s:ind_box
        if l:box && l:cur == 0             " 맨 앞 칸 class / module → 구조 새로 시작
            let [l:stack, l:brace, l:paren, l:done] = [[], [], 0, 1]
        endif
        " 토큰 목록
        let l:toks = []
        let l:pos  = 0
        while 1
            let [l:t, l:s, l:e] = matchstrpos(l:code, s:ind_tok, l:pos)
            if l:s < 0 | break | endif
            call add(l:toks, [l:t, l:s, l:e])
            let l:pos = l:e
        endwhile
        " 줄 맨 앞의 end / } / join → 여는 줄과 같은 칸
        let l:i     = 0
        let l:close = -1
        let l:prev  = 0
        while l:i < len(l:toks) && s:AlignIsCloser(l:toks[l:i][0])
            \ && strpart(l:code, l:prev, l:toks[l:i][1] - l:prev) =~ '^\s*\%(:\s*\h\w*\s*\)\=$'
            if l:toks[l:i][0] ==# '}'
                if empty(l:brace) || l:brace[-1] ==# 'e' | break | endif
                call remove(l:brace, -1)
            endif
            if !empty(l:stack) | let l:close = remove(l:stack, -1)[1] | endif
            let l:prev = l:toks[l:i][2]
            let l:i += 1
        endwhile
        let l:inrange = l:n >= a:first
        let l:start   = l:paren == 0 && l:done
        if l:start                         " 문장 첫 줄
            let l:want = l:cur
            if !l:inrange
                " 범위 앞 줄은 그대로 두고, 같은 블록 안 마지막 문장 줄의 칸을 기준으로 기억
                if l:i == 0 && !empty(l:stack) | let l:stack[-1][0] = l:cur | endif
            elseif l:i > 0 && l:close >= 0
                let l:want = l:close
            elseif l:i == 0 && !empty(l:stack)
                if l:stack[-1][0] < 0 | let l:stack[-1][0] = l:cur | endif
                let l:want = l:stack[-1][0]
            endif
            let [l:stmt, l:delta, l:mac, l:scode] = [l:want, l:want - l:cur, l:code =~ '^`', l:code]
        elseif l:paren == 0 && l:ctl       " if(..) / else / IDLE: 다음 한 줄 문장 → 한 칸 더 (따로 쓴 begin 은 같은 칸)
            let l:want = !l:inrange ? l:cur : l:code =~ '^\%(begin\|fork\)\>' ? l:stmt : l:stmt + l:sw
            if l:code !~ '^\%(begin\|fork\)\>' | let l:stmt = l:want | endif
            let [l:delta, l:mac, l:scode] = [l:want - l:cur, l:code =~ '^`', l:code]
        endif
        if l:inrange
            let l:want = l:cur + l:delta
            if l:want < 0 | return | endif
            if l:want != l:cur | call add(l:todo, [l:n, l:want]) | endif
            for l:c in l:cmts
                if indent(l:c) == l:cur && l:want != l:cur | call add(l:todo, [l:c, l:want]) | endif
            endfor
        endif
        let l:cmts = []
        " 나머지 토큰으로 블록 열고 닫기
        if l:box
            call add(l:stack, [-1, l:stmt])
        elseif l:code =~ s:ind_head && l:code !~ '\<\%(extern\|pure\|import\|export\)\>'
            call add(l:stack, [l:stmt + l:sw, l:stmt])
        endif
        for [l:t, l:s, l:e] in l:toks[l:i :]
            if l:t =~ '^[([]$'
                let l:paren += 1
            elseif l:t =~ '^[)\]]$'
                let l:paren -= 1
            elseif l:t =~ '{$'
                let l:before = matchstr(strpart(l:code, 0, l:s), '\S\ze\s*$')
                if l:t ==# "'{" || l:paren > 0 || l:before =~ '[=,({?:|&+\-*]'
                    call add(l:brace, 'e') | let l:paren += 1
                else
                    call add(l:brace, 'b') | call add(l:stack, [l:stmt + l:sw, l:stmt])
                endif
            elseif l:t ==# '}' && !empty(l:brace) && l:brace[-1] ==# 'e'
                call remove(l:brace, -1) | let l:paren -= 1
            elseif s:AlignIsCloser(l:t)
                if l:t ==# '}' && !empty(l:brace) | call remove(l:brace, -1) | endif
                if !empty(l:stack) | call remove(l:stack, -1) | endif
            else
                call add(l:stack, [l:stmt + l:sw, l:stmt])
            endif
        endfor
        if l:paren < 0 | let l:paren = 0 | endif
        let l:ctl = 0
        let l:done = l:paren == 0 && (l:mac || l:code =~ '[;{}]$' || l:code =~ s:ind_head
            \ || l:code =~ '\%(\<begin\|\<fork\|\<' . s:ind_end . '\|`\w\+_end\)\%(\s*:\s*\h\w*\)\=$'
            \ || l:code =~ '`\w\+_begin\>\%(\s*(.*)\)\=$')
        let l:ctl  = !l:done && l:paren == 0 && (l:scode =~ s:ind_ctl || l:code =~ '[^:]:$')
    endfor
    for [l:n, l:want] in l:todo
        call s:AlignSetIndent(l:n, l:want)
    endfor
endfunction

function! s:AlignAll(first, last) abort
    let l:first = a:first
    let l:last  = a:last
    if l:first == 0                       " Normal 모드: 커서 문단
        if getline('.') =~ '^\s*$' | return | endif
        let l:first = search('^\s*$', 'bnW') + 1
        let l:last  = search('^\s*$', 'nW')
        let l:last  = l:last ? l:last - 1 : line('$')
    endif
    call s:AlignMarkSkip(l:first, l:last)
    call s:AlignIndent(l:first, l:last)
    call s:AlignDecl(l:first, l:last)
    " .name ( 뿐 아니라 점 없는 name(); 도 ( 위치 맞춤 (if/for/while 같은 제어문은 제외)
    " () 없이 이름만 있는 줄(o_tx)은 묶음을 끊지 않고, 이름 길이만 폭 계산에 넣음
    call s:AlignPass(l:first, l:last, '^\(\s*\.\=\h\w*\)\s*\((\)\(.*\)$',
                \ '^\s*\%(if\|for\|foreach\|while\|repeat\|forever\|case[xz]\=\|wait\|assert\|return\|begin\|end\w*\|else\|default\|fork\|join\w*\)\>',
                \ 'tight', 1, '^\(\s*\.\=\h\w*\)\s*,\=\s*$')
    call s:AlignPass(l:first, l:last, '^\(\s*[^ \t\[\]?:/"(][^\[\]?:/"(]\{-}\)\s*\(:\)\%(:\)\@!\s*\(.*\)$',
                \ '^\s*\%(end\|begin\|fork\|join\)\|\<\%(begin\|end\)\s*:', 'spaced', 1)
    call s:AlignPass(l:first, l:last, '^\(\%(\%(//\|"\)\@!.\)\{-}\)\s*\(<=\|[=!<>]\@<!==\@!\)\s*\(.*\)$',
                \ '^\s*\%(\.\|\%(else\s\+\)\=if\>\|for\>\|while\>\|end\>\)', 'right', 1)
    call s:AlignPass(l:first, l:last, '^\(\s*[^ \t/][^"]\{-}\)\s*\(//\)\(.*\)$', '"', 'tight', 0)
endfunction
nnoremap <silent> gs :call <SID>AlignAll(0, 0)<CR>
xnoremap <silent> gs :<C-u>call <SID>AlignAll(line("'<"), line("'>"))<CR>
