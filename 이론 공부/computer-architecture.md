## memory and addresses
- memory: 번호가 매겨진 저장 셀의 긴 행, 각 셀은 1byte(=8bit) 저장
  - ✏️ 셀의 "번호"가 주소, 셀 "안의 값"은 데이터
  - ✏️ 주소 32bit → 2^32개 = 4GB, 범위 0x0000_0000 ~ 0xFFFF_FFFF (16진수 8자리)
- cpu 입장에서 메모리 = 한 줄짜리 byte 배열 (mem[주소])
- 32bit 값(word)은 칸 4개 차지, risc-v는 little-endian (낮은 byte가 작은 주소에)
- 모든 주소가 실제 메모리는 아님. 일부는 uart, gpio 같은 장치 (memory map)

## register vs memory
- register : cpu 안, 작고(32개) 빠름, 번호(x0~x31)로 지정, alu가 직접 사용
- memory : cpu 밖, 크고 느림, 주소로 지정
- risc-v는 load/store 구조 → 메모리 값은 lw로 레지스터에 가져와서 계산하고 sw로 다시 저장
- x0은 항상 0

## compiler
- c 같은 언어를 cpu가 실행할 수 있는 기계어로 번역하는 프로그램
- c → (컴파일러) 어셈블리 → (어셈블러) 기계어 → (링커) 실행파일 → (로더) 메모리에 올려 실행

## 폰 노이만 구조
- 명령어와 데이터를 하나의 메모리에 같이 저장 (stored-program)
- 버스 1개 → fetch와 load/store를 동시에 못함 (폰 노이만 병목)
- risc-v ISA는 메모리를 하나로 봄

## 하버드 구조
- 명령어 메모리와 데이터 메모리를 따로, 버스도 따로
- fetch와 데이터 접근을 같은 사이클에 할 수 있어서 빠름
- 순수 하버드 : 아두이노 같은 mcu (명령어는 flash, 데이터는 sram)
- modified 하버드 : 요즘 cpu. L1만 I-cache / D-cache로 나누고 아래는 하나의 메모리
- 내가 만드는 코어 (instruction memory + data memory 분리) = 하버드 구조

## instruction memory vs data memory
- instruction mem : PC가 주소, 읽기만, 항상 32bit 단위
- data mem : alu 결과(rs1+imm)가 주소, 읽기+쓰기, byte/half/word 단위 (byte enable 필요)
- instr_rom[addr[31:2]] : 명령어는 4byte 정렬이라 아래 2bit 버리면 나누기 4

## cache
- 자주 쓰는 데이터의 복사본을 cpu 가까이 두는 작고 빠른 메모리 (책상 위 책)
- 있으면 hit(빠름), 없으면 miss(메모리까지 감)
- 프로그램은 쓰던 걸 또 쓰고 근처를 쓰는 경향 (지역성) → hit율 90% 이상
- 레지스터 → L1 → L2 → L3 → DRAM 순으로 크고 느려짐
- 캐시는 명령어에 안 보임, 하드웨어가 알아서 관리 (레지스터는 명령어가 직접 지정)

## 저장 소자
- flip-flop : 클럭 엣지에서 D를 잡아서 다음 엣지까지 Q로 유지
  - 매번 새 값 넣으면 지연, 안 넣으면 저장 (we + mux로 자기 값 되먹임)
  - 안쪽은 인버터 2개가 서로 물린 피드백 루프 (latch)
- register file : 32bit x 32개 = ff 1024개
  - rs1, rs2로 읽기 (mux, 클럭 없이 바로), rd로 쓰기 (클럭 엣지에서 하나만)
- SRAM : 셀 = 트랜지스터 6개 (인버터 2개 + 스위치 2개), refresh 필요 없음, 캐시에 사용
  - 디코더(주소 해석) → 셀(작은 셀이 긴 bitline을 움직임) → sense amp(작은 차이 증폭)
  - ff보다 느린 이유 : 큰 배열에서 찾아가야 하고, 작은 셀이 무거운 선을 움직여야 해서
- DRAM : 셀 = 트랜지스터 1개 + 커패시터 1개, 작고 쌈, 메인 메모리에 사용
  - 전하 있으면 1, 없으면 0, 전하가 새서 refresh 필요, 읽으면 지워져서 다시 써야 함
- flash : 전원 꺼져도 유지 (비휘발성), 쓰기 느리고 블록 단위로 지워야 함

## 트랜지스터
- 트랜지스터 = 전압으로 켜고 끄는 스위치 (gate, source, drain)
- nmos : gate=1이면 on, 0을 잘 전달 (아래쪽, gnd에 연결)
- pmos : gate=0이면 on, 1을 잘 전달 (위쪽, vdd에 연결)
- cmos 인버터 : 위에 pmos(vdd), 아래 nmos(gnd), 게이트는 입력에 같이, 두 drain이 만나는 곳이 출력
  - 입력 0 → pmos on → 출력 1 / 입력 1 → nmos on → 출력 0
  - 중간 전압에서 둘 다 반쯤 켜지면서 출력이 확 뒤집힘
  - 항상 하나만 켜져 있어서 전력을 거의 안 씀

## apb bus
- 학습용으로는 단순해서 좋음, 하지만 전송마다 최소 2사이클
- ram은 자주 쓰니까 실제로는 cpu에 직접 붙이고, 느린 주변장치(gpio, uart, fnd)만 apb에 둠
- byte 단위 쓰기는 apb4의 PSTRB 사용