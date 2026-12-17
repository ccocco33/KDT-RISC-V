# =====================================================================
#  VCS / Verdi 단축 명령  (csh / tcsh 전용 · MobaXterm 으로 서버 직접 접속용)
#
#  설치 : 이 파일을 서버 홈에 ~/.cshrc 로 복사 → 재접속 또는  source ~/.cshrc
#  사용 : filelist.f 가 있는 폴더에서
#
#    mkflist          지금 폴더의 ./rtl , ./tb 로 filelist.f 자동 생성 (rtl/pkg 가 맨 위)
#    mkall            mkflist + run + sim 한 번에 (컴파일 실패하면 sim 생략)
#    run              컴파일          (vcs → simv, comp.log)
#    sim              시뮬 실행       (sim.log 저장)
#    simt <테스트>    테스트 이름 지정 후 실행 (이후 sim 도 그 테스트로 실행)
#    all              컴파일 + 시뮬 한 번에 (run 성공 시에만 sim, 실패하면 sim 생략)
#    wave [fsdb]      파형 창만 (nWave). 파일 생략 → novas.fsdb
#    verdi            Verdi 전체 (소스 + 계층 + 파형)
#    gui              simv 를 Verdi 대화형 모드로 실행 (UVM 기록 포함)
#    clean            시뮬 결과물 삭제 (filelist.f 있는 폴더에서만 동작)
#    vcskill          강제 종료 : 띄운 창(Verdi/nWave) + 진행 중인 시뮬/컴파일 목록 → y 면 모두 종료
#    vcskill -y       확인 없이 바로 모두 종료   (둘 다 내 계정 프로세스만, 파일은 안 지움)
#
#  설정 바꾸기 (현재 접속 동안 유지) :
#    set VERB = UVM_LOW       verbosity  (UVM_NONE/LOW/MEDIUM/HIGH/FULL/DEBUG)
#    set SEED = 7             랜덤 시드
#    set TC   = my_test       테스트 이름 (simt 와 같음, 비우려면 set TC = "")
#    sim +my_arg=1            sim 뒤에 쓴 것은 simv 에 그대로 넘어감
#
#  주의 : sim 출력은 자동으로 sim.log 에 저장됨. sim > a.log 처럼 리다이렉트하면
#         "Ambiguous output redirect" 에러 → 대신  sim  후  cp sim.log a.log
#
#  GUI(wave / verdi / gui) 는 MobaXterm 의 X11 서버로 창이 뜸 (X11-Forwarding 켜기)
#  vi 는 vim 으로 열림 (~/.vimrc 의 Verilog 자동완성 적용, 원래 vi 는  \vi )
# =====================================================================

# ---------------------------------------------------------------------
# 툴 환경 (VCS / Verdi PATH · 라이선스) : 서버 기본 .cshrc 에 있던 줄 — 지우지 말 것
# ---------------------------------------------------------------------
if (-f /home/env/env_tools.csh) source /home/env/env_tools.csh

# vi → vim : ~/.vimrc (자동완성 · 색 · 정렬) 은 vim 에서만 동작. vim 이 설치된 서버에서만 바꿈
#   (원래 vi 를 쓰려면  \vi )
if (-x /usr/bin/vim) then
    alias vi  /usr/bin/vim
    setenv EDITOR /usr/bin/vim
endif


# ---------------------------------------------------------------------
# 기본값
# ---------------------------------------------------------------------
set TC       = ""                   # 테스트 이름 (비어 있으면 TB 기본 테스트)
set SEED     = 1234
set VERB     = UVM_HIGH
# 시뮬이 안 끝나고 계속 도는 것 방지 (둘 다 1시간)
#   SIM_WALL : 실제 시간 제한 → 넘으면 simv 강제 종료 (0시간 무한루프, UVM 없는 TB 도 막음)
#   TIMEOUT  : UVM 시뮬레이션 시간 제한 (+UVM_TIMEOUT, 단위 ps → 1h = 3600 * 10^12 ps)
set SIM_WALL = 1h
set TIMEOUT  = 3600000000000000
# Verdi 화면 배율 (글자·파형 전체, 1 / 1.3 / 1.5 / 2 ...)
set VERDI_SCALE = 1.5

# 컴파일 옵션
set VCS_OPTS = ( -full64 -sverilog                       \
                 -ntb_opts uvm-1.2                       \
                 -timescale=1ns/1ps                      \
                 -debug_access+all -kdb -lca -l comp.log \
                 +incdir+tb                              \
                 -cm line+cond+fsm+tgl+branch+assert )

# 시뮬 coverage 옵션
set SIM_COV  = ( -cm line+cond+fsm+tgl+branch+assert -cm_dir simv.vdb -cm_name sim1 )

# verdi : 파형 파일 + signal.rc 열기
set VERDI_OPTS = ( -dbdir simv.daidir -ssf novas.fsdb -sswr signal.rc )
# gui : UVM 기록 옵션
set GUI_OPTS   = ( +UVM_VERDI_TRACE=UVM_AWARE+HIER +UVM_TR_RECORD +UVM_LOG_RECORD )


# ---------------------------------------------------------------------
# 명령
# ---------------------------------------------------------------------
# mkflist : 지금 폴더 기준으로 filelist.f 생성
#   순서 : ① ./rtl/pkg  ② ./rtl 나머지 (하위 폴더 포함)  ③ ./tb (하위 폴더 포함)   각 묶음 안은 이름순
#   대상 : .sv / .v 만  (.svh / .vh 같은 include 파일은 넣지 않음)
#   기존 filelist.f 가 있으면 filelist.f.bak 으로 백업 후 새로 만듦
#   rtl, tb 둘 다 없는 폴더에서는 아무것도 안 만듦
#   ※ csh 는 한 줄 if 뒤의 파이프(|)·리다이렉트(>>)를 조건과 상관없이 실행 → eval 로 감쌈
alias mkflist 'set _ok = 0; if (-d rtl || -d tb) set _ok = 1; if ($_ok == 0) echo "mkflist: ./rtl , ./tb 폴더가 없어서 안 만듦 (지금: $cwd)"; if ($_ok && -f filelist.f) cp -f filelist.f filelist.f.bak; if ($_ok) rm -f filelist.f; if ($_ok) touch filelist.f; if ($_ok && -d rtl/pkg) eval '\''find rtl/pkg -type f \( -name "*.sv" -o -name "*.v" \) | sort >> filelist.f'\''; if ($_ok && -d rtl) eval '\''find rtl -path rtl/pkg -prune -o -type f \( -name "*.sv" -o -name "*.v" \) -print | sort >> filelist.f'\''; if ($_ok && -d tb) eval '\''find tb -type f \( -name "*.sv" -o -name "*.v" \) | sort >> filelist.f'\''; if ($_ok) cat filelist.f; if ($_ok) eval '\''echo "mkflist: filelist.f 생성 (`wc -l < filelist.f` 개 파일)"'\'''

# run : 컴파일
alias run 'vcs $VCS_OPTS -f filelist.f -o simv \!*'

# sim : 시뮬 실행 → 화면 + sim.log
alias sim 'set _t = (); if ("$TC" != "") set _t = ( +UVM_TESTNAME=$TC ); timeout $SIM_WALL ./simv +UVM_VERBOSITY=$VERB +ntb_random_seed=$SEED +UVM_TIMEOUT=${TIMEOUT},NO $_t $SIM_COV \!* | tee sim.log'

# simt <테스트이름> : 테스트 지정 후 실행
alias simt 'set TC = \!^; sim'

# all [simv 인자] : 컴파일(run) → 성공했을 때만 시뮬(sim). 뒤에 쓴 인자는 sim 으로 넘어감
#   ※ sim 은 ; 로 이어진 여러 명령이라 'run && sim' 으로 쓰면 첫 명령만 조건에 걸리고
#     컴파일이 실패해도 예전 simv 가 그대로 실행됨 → 종료 코드를 저장한 뒤 eval 로 sim 전체를 감쌈
alias all 'run; set _rc = $status; if ($_rc != 0) echo "all: 컴파일 실패 → sim 생략 (comp.log 확인)"; if ($_rc == 0) eval sim \!*'

# mkall [simv 인자] : mkflist → run → sim 한 번에. 뒤에 쓴 인자는 sim 으로 넘어감
#   filelist.f 를 못 만들었거나 비어 있으면 run / sim 안 함. 컴파일 실패 시 sim 생략은 all 과 같음
alias mkall 'mkflist; if ($_ok && -z filelist.f) set _ok = 0; if ($_ok == 0) echo "mkall: filelist.f 가 없거나 비어 있어서 run / sim 생략"; if ($_ok) eval all \!*'

# _vunscale : Verdi 가 종료할 때 ./novas.rc 에 'ScaleFactor = 100%' 를 써 넣음
#   → 다음 실행부터 배율(VERDI_SCALE)을 덮어써서 창이 작게 뜸. 띄우기 전에 그 줄만 지움
alias _vunscale 'if (-f novas.rc) sed -i "/^ScaleFactor *=/d" novas.rc'

# wave [fsdb] : 파형 창(nWave)만. signal.rc 가 있으면 신호 목록도 자동으로 불러옴
#   파형 클릭 하이라이트 끄기 : 선택한 신호 줄 색을 파형 배경색(검정)과 같게
alias wave '_vunscale; if (-f novas.rc) sed -i "s/^High_Light = .*/High_Light = -c ID_BLACK/" novas.rc; set _f = ( \!* novas.fsdb ); set _rc = (); if (-f signal.rc) set _rc = ( -sswr signal.rc ); ( env QT_SCALE_FACTOR=$VERDI_SCALE nWave -nologo -ssf $_f[1] $_rc & )'

# verdi : Verdi 전체 (원래 verdi 를 옵션 없이 쓰려면  \verdi )
alias verdi '_vunscale; env QT_SCALE_FACTOR=$VERDI_SCALE verdi $VERDI_OPTS \!*'

# gui : simv 를 Verdi 대화형 모드로 (백그라운드, ( ... & ) 로 감싸 job 메시지 안 뜨게)
alias gui '_vunscale; ( env QT_SCALE_FACTOR=$VERDI_SCALE ./simv -gui=verdi $GUI_OPTS -l run.log & )'

# clean : 시뮬 결과물 삭제. filelist.f 가 있는 폴더(시뮬 폴더)에서만 동작 → 다른 폴더 실수 삭제 방지
alias clean 'if (! -f filelist.f) echo "clean: filelist.f 가 없는 폴더라 삭제 안 함 (지금: $cwd)"; if (-f filelist.f) set nonomatch; if (-f filelist.f) rm -rf simv* csrc *.key *.h *.log *.fsdb novas* *.conf *.LOG coverage.* vdCovLog verdiLog *.xml inter.fsdb* .inter.fsdb* .fsm.sch.verilog.xml .vcs_checkpoint_shared_memory.*; unset nonomatch'

# vcskill [-y] : 띄워 둔 창(Verdi / nWave / gui / DVE)과 진행 중인 시뮬·컴파일(simv / vcs / urg)을 한 번에 정리
#   내 계정 프로세스만 대상, 파일은 절대 안 지움
#   vcskill    → 목록 보여주고 y 입력 시 종료 (Enter / n → 취소, 목록 확인용으로도 사용)
#   vcskill -y → 확인 없이 바로 종료
#   ※ csh 는 if 한 줄의 변수를 조건과 상관없이 먼저 치환 → 입력($<)은 eval 로 감싸야 조건 참일 때만 읽음
#   순서 : CONT(Ctrl+Z 로 멈춘 것 깨우기) → TERM(정상 종료 요청) → 2초 뒤 KILL(안 죽은 것 강제)
set VCSKILL_PAT = '(^|/)(simv|vcs|vcs1|vlogan|urg|dve|vdCov)( |$)|verdi|Verdi|nWave|nSchema|Novas'
alias vcskill 'set _o = ( \!* x ); set _ans = n; if ("$_o[1]" == "-y") set _ans = y; set _p = `pgrep -u $user -f "$VCSKILL_PAT"`; if ($#_p == 0) set _ans = none; if ("$_ans" == none) echo "vcskill: 실행 중인 시뮬레이션 / 창 없음"; if ($#_p > 0) ps -o pid,etime,stat,args -p "$_p"; if ("$_ans" == n) echo -n "위 프로세스를 모두 종료할까요? [y/N] "; if ("$_ans" == n) eval '\''set _ans = "$<"'\''; if ("$_ans" =~ [yY]) /bin/kill -CONT $_p >& /dev/null; if ("$_ans" =~ [yY]) /bin/kill -TERM $_p >& /dev/null; if ("$_ans" =~ [yY]) sleep 2; if ("$_ans" =~ [yY]) /bin/kill -KILL $_p >& /dev/null; if ("$_ans" =~ [yY]) echo "vcskill: 모두 종료 ($#_p 개)"; if ("$_ans" !~ [yY] && "$_ans" != none) echo "vcskill: 취소"'
