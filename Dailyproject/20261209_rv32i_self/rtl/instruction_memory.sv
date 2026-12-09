// `timescale 1ns / 1ps

// module instruction_memory (
//     input  logic [31:0] instr_addr,
//     output logic [31:0] instr
// );

//     logic [31:0] instr_rom[0:31];  //원래는ffff_ffff까지

//     //     initial begin
//     //     instr_rom[0]  = 32'hFFF00093; // addi  x1,  x0, -1      x1  = FFFF_FFFF
//     //     instr_rom[1]  = 32'h00A28113; // addi  x2,  x5, 10      x2  = 0000_000F
//     //     instr_rom[2]  = 32'h0010A193; // slti  x3,  x1, 1       x3  = 0000_0001 (-1 < 1)
//     //     instr_rom[3]  = 32'h0010B213; // sltiu x4,  x1, 1       x4  = 0000_0000 (unsigned로는 큼)
//     //     instr_rom[4]  = 32'hFFF2C313; // xori  x6,  x5, -1      x6  = FFFF_FFFA (not 5)
//     //     instr_rom[5]  = 32'h0F02E393; // ori   x7,  x5, 0x0F0   x7  = 0000_00F5
//     //     instr_rom[6]  = 32'h0F00F413; // andi  x8,  x1, 0x0F0   x8  = 0000_00F0
//     //     instr_rom[7]  = 32'h00409493; // slli  x9,  x1, 4       x9  = FFFF_FFF0
//     //     instr_rom[8]  = 32'h0040D513; // srli  x10, x1, 4       x10 = 0FFF_FFFF
//     //     instr_rom[9]  = 32'h4040D593; // srai  x11, x1, 4       x11 = FFFF_FFFF
//     //     instr_rom[10] = 32'hC0000613; // addi  x12, x0, -1024   x12 = FFFF_FC00
//     // end
//     // initial begin
//     //     // ---- 바이트 값 준비 ----
//     //     instr_rom[0]  = 32'h07800093; // addi x1,  x0, 0x78   x1  = 0000_0078
//     //     instr_rom[1]  = 32'hFF600113; // addi x2,  x0, -10    x2  = FFFF_FFF6
//     //     instr_rom[2]  = 32'h03400193; // addi x3,  x0, 0x34   x3  = 0000_0034
//     //     instr_rom[3]  = 32'hF9200213; // addi x4,  x0, -110   x4  = FFFF_FF92
//     //     // ---- 메모리 워드0 = 9234_F678 만들기 ----
//     //     instr_rom[4]  = 32'h00100023; // sb   x1,  0(x0)
//     //     instr_rom[5]  = 32'h002000A3; // sb   x2,  1(x0)
//     //     instr_rom[6]  = 32'h00300123; // sb   x3,  2(x0)
//     //     instr_rom[7]  = 32'h004001A3; // sb   x4,  3(x0)      M[0] = 9234_F678
//     //     // ---- 로드 테스트 ----
//     //     instr_rom[8]  = 32'h00002503; // lw   x10, 0(x0)      x10 = 9234_F678
//     //     instr_rom[9]  = 32'h00100583; // lb   x11, 1(x0)      x11 = FFFF_FFF6
//     //     instr_rom[10] = 32'h00104603; // lbu  x12, 1(x0)      x12 = 0000_00F6
//     //     instr_rom[11] = 32'h00000683; // lb   x13, 0(x0)      x13 = 0000_0078
//     //     instr_rom[12] = 32'h00201703; // lh   x14, 2(x0)      x14 = FFFF_9234
//     //     instr_rom[13] = 32'h00205783; // lhu  x15, 2(x0)      x15 = 0000_9234
//     //     instr_rom[14] = 32'h00001803; // lh   x16, 0(x0)      x16 = FFFF_F678
//     //     instr_rom[15] = 32'h00005883; // lhu  x17, 0(x0)      x17 = 0000_F678
//     //     instr_rom[16] = 32'h00304903; // lbu  x18, 3(x0)      x18 = 0000_0092
//     //     instr_rom[17] = 32'h00300983; // lb   x19, 3(x0)      x19 = FFFF_FF92
//     //     // ---- base + 음수 offset ----
//     //     instr_rom[18] = 32'h00800A13; // addi x20, x0, 8      x20 = 0000_0008
//     //     instr_rom[19] = 32'hFF8A2A83; // lw   x21, -8(x20)    x21 = 9234_F678
//     // end
    
//     // ============================================================
//     // 테스트 1: I-type 연산 (레지스터 초기값 x[i] = i)
//     // ============================================================
//     // initial begin
//     //     instr_rom[0]  = 32'hFFF00093; // addi  x1,  x0, -1      x1  = FFFF_FFFF
//     //     instr_rom[1]  = 32'h00A28113; // addi  x2,  x5, 10      x2  = 0000_000F
//     //     instr_rom[2]  = 32'h0010A193; // slti  x3,  x1, 1       x3  = 0000_0001
//     //     instr_rom[3]  = 32'h0010B213; // sltiu x4,  x1, 1       x4  = 0000_0000
//     //     instr_rom[4]  = 32'hFFF2C313; // xori  x6,  x5, -1      x6  = FFFF_FFFA
//     //     instr_rom[5]  = 32'h0F02E393; // ori   x7,  x5, 0x0F0   x7  = 0000_00F5
//     //     instr_rom[6]  = 32'h0F00F413; // andi  x8,  x1, 0x0F0   x8  = 0000_00F0
//     //     instr_rom[7]  = 32'h00409493; // slli  x9,  x1, 4       x9  = FFFF_FFF0
//     //     instr_rom[8]  = 32'h0040D513; // srli  x10, x1, 4       x10 = 0FFF_FFFF
//     //     instr_rom[9]  = 32'h4040D593; // srai  x11, x1, 4       x11 = FFFF_FFFF
//     //     instr_rom[10] = 32'hC0000613; // addi  x12, x0, -1024   x12 = FFFF_FC00
//     // end

//     // ============================================================
//     // 테스트 2: 로드 (sb로 M[0] = 9234_F678을 만든 뒤 읽기)
//     // ============================================================
//     // initial begin
//     //     instr_rom[0]  = 32'h07800093; // addi x1,  x0, 0x78   x1  = 0000_0078
//     //     instr_rom[1]  = 32'hFF600113; // addi x2,  x0, -10    x2  = FFFF_FFF6
//     //     instr_rom[2]  = 32'h03400193; // addi x3,  x0, 0x34   x3  = 0000_0034
//     //     instr_rom[3]  = 32'hF9200213; // addi x4,  x0, -110   x4  = FFFF_FF92
//     //     instr_rom[4]  = 32'h00100023; // sb   x1,  0(x0)
//     //     instr_rom[5]  = 32'h002000A3; // sb   x2,  1(x0)
//     //     instr_rom[6]  = 32'h00300123; // sb   x3,  2(x0)
//     //     instr_rom[7]  = 32'h004001A3; // sb   x4,  3(x0)      M[0] = 9234_F678
//     //     instr_rom[8]  = 32'h00002503; // lw   x10, 0(x0)      x10 = 9234_F678
//     //     instr_rom[9]  = 32'h00100583; // lb   x11, 1(x0)      x11 = FFFF_FFF6
//     //     instr_rom[10] = 32'h00104603; // lbu  x12, 1(x0)      x12 = 0000_00F6
//     //     instr_rom[11] = 32'h00000683; // lb   x13, 0(x0)      x13 = 0000_0078
//     //     instr_rom[12] = 32'h00201703; // lh   x14, 2(x0)      x14 = FFFF_9234
//     //     instr_rom[13] = 32'h00205783; // lhu  x15, 2(x0)      x15 = 0000_9234
//     //     instr_rom[14] = 32'h00001803; // lh   x16, 0(x0)      x16 = FFFF_F678
//     //     instr_rom[15] = 32'h00005883; // lhu  x17, 0(x0)      x17 = 0000_F678
//     //     instr_rom[16] = 32'h00304903; // lbu  x18, 3(x0)      x18 = 0000_0092
//     //     instr_rom[17] = 32'h00300983; // lb   x19, 3(x0)      x19 = FFFF_FF92
//     //     instr_rom[18] = 32'h00800A13; // addi x20, x0, 8      x20 = 0000_0008
//     //     instr_rom[19] = 32'hFF8A2A83; // lw   x21, -8(x20)    x21 = 9234_F678
//     // end

//     // ============================================================
//     // 테스트 3: 분기 (taken → 다음 addi 건너뜀 → 초기값 유지
//     //               not taken → addi 실행 → FFFF_FFFF)
//     // ============================================================
//     initial begin
//         instr_rom[0]  = 32'hFFF00393; // addi x7,  x0, -1    x7  = FFFF_FFFF
//         instr_rom[1]  = 32'h00528463; // beq  x5, x5, +8     taken
//         instr_rom[2]  = 32'hFFF00513; // addi x10, x0, -1    x10 = 0000_000A (유지)
//         instr_rom[3]  = 32'h00628463; // beq  x5, x6, +8     not taken
//         instr_rom[4]  = 32'hFFF00593; // addi x11, x0, -1    x11 = FFFF_FFFF
//         instr_rom[5]  = 32'h00629463; // bne  x5, x6, +8     taken
//         instr_rom[6]  = 32'hFFF00613; // addi x12, x0, -1    x12 = 0000_000C (유지)
//         instr_rom[7]  = 32'h00529463; // bne  x5, x5, +8     not taken
//         instr_rom[8]  = 32'hFFF00693; // addi x13, x0, -1    x13 = FFFF_FFFF
//         instr_rom[9]  = 32'h0053C463; // blt  x7, x5, +8     taken (-1 < 5)
//         instr_rom[10] = 32'hFFF00713; // addi x14, x0, -1    x14 = 0000_000E (유지)
//         instr_rom[11] = 32'h0072C463; // blt  x5, x7, +8     not taken
//         instr_rom[12] = 32'hFFF00793; // addi x15, x0, -1    x15 = FFFF_FFFF
//         instr_rom[13] = 32'h0072D463; // bge  x5, x7, +8     taken (5 >= -1)
//         instr_rom[14] = 32'hFFF00813; // addi x16, x0, -1    x16 = 0000_0010 (유지)
//         instr_rom[15] = 32'h0052D463; // bge  x5, x5, +8     taken (같음)
//         instr_rom[16] = 32'hFFF00893; // addi x17, x0, -1    x17 = 0000_0011 (유지)
//         instr_rom[17] = 32'h0053D463; // bge  x7, x5, +8     not taken
//         instr_rom[18] = 32'hFFF00913; // addi x18, x0, -1    x18 = FFFF_FFFF
//         instr_rom[19] = 32'h0072E463; // bltu x5, x7, +8     taken (5 < 0xFFFFFFFF)
//         instr_rom[20] = 32'hFFF00993; // addi x19, x0, -1    x19 = 0000_0013 (유지)
//         instr_rom[21] = 32'h0053E463; // bltu x7, x5, +8     not taken
//         instr_rom[22] = 32'hFFF00A13; // addi x20, x0, -1    x20 = FFFF_FFFF
//         instr_rom[23] = 32'h0053F463; // bgeu x7, x5, +8     taken
//         instr_rom[24] = 32'hFFF00A93; // addi x21, x0, -1    x21 = 0000_0015 (유지)
//         instr_rom[25] = 32'h0072F463; // bgeu x5, x7, +8     not taken
//         instr_rom[26] = 32'hFFF00B13; // addi x22, x0, -1    x22 = FFFF_FFFF
//         instr_rom[27] = 32'h00000C93; // addi x25, x0, 0     x25 = 0
//         instr_rom[28] = 32'h00300B93; // addi x23, x0, 3     x23 = 3
//         instr_rom[29] = 32'h001C8C93; // loop: addi x25, x25, 1
//         instr_rom[30] = 32'hFFFB8B93; // addi x23, x23, -1
//         instr_rom[31] = 32'hFE0B9CE3; // bne  x23, x0, -8    → x25 = 3, x23 = 0
//     end
//     assign instr =instr_rom[instr_addr[31:2]]; // 아래 두비트를 자르면 나누기 4와 같다.
// endmodule

// `timescale 1ns / 1ps

// module instruction_memory (
//     input  logic [31:0] instr_addr,
//     output logic [31:0] instr
// );

//     // 테스트 프로그램이 80개 명령어라 32 → 128로 확장
//     logic [31:0] instr_rom[0:127];

//     // ============================================================
//     // 종합 테스트: opcode 9종 전부 + RV32I 명령어 37종 (FENCE/ECALL/EBREAK 제외)
//     //  - 레지스터 초기값(x[i]=i)에 의존하지 않음 (모든 레지스터를 직접 세팅)
//     //  - x31 = 실패 카운터 : 최종값이 0 이어야 PASS
//     //  - 마지막 명령(0x13C)은 제자리 무한 루프 → PC가 0x13C에 머물면 종료
//     //
//     // 최종 기대값
//     //  x1  = 1234_5678   x9  = 1234_5670   x17 = 0000_0001   x25 = 5678_FFF6
//     //  x2  = FFFF_FFF6   x10 = 9E00_0000   x18 = EDCB_A987   x26 = FFFF_FFF6
//     //  x3  = 0000_012C   x11 = 0000_03FF   x19 = FFFF_FFF7   x27 = 0000_00F6
//     //  x4  = 0000_1010   x12 = FFFF_FFFF   x20 = 0000_0078   x28 = FFFF_FFF6
//     //  x5  = 1234_566E   x13 = 0000_0001   x21 = 2345_6780   x29 = 0000_FFF6
//     //  x6  = 1234_5682   x14 = 0000_0000   x22 = 0FFF_FFFF   x30 = 0000_0000
//     //  x7  = EDCB_A98E   x15 = 1234_5677   x23 = FFFF_FFFD   x31 = 0000_0000
//     //  x8  = FFFF_FFFE   x16 = 0000_0001   x24 = 0000_0120
//     //  M[0x40] = 1234_F678,  M[0x44] = 5678_FFF6   (data_ram[16], data_ram[17])
//     // ============================================================
//     initial begin
//         // ---- 0. 초기화: 실패 카운터 x31 = 0 (레지스터 초기값 x[i]=i 에 의존하지 않음) ----
//         instr_rom[0  ] = 32'h00000F93; // 0x000       addi  x31, x0, 0             x31 = 0000_0000

//         // ---- 1. U-type (LUI/AUIPC) + 피연산자 준비 ----
//         instr_rom[1  ] = 32'h123450B7; // 0x004       lui   x1, 0x12345            x1  = 1234_5000
//         instr_rom[2  ] = 32'h67808093; // 0x008       addi  x1, x1, 0x678          x1  = 1234_5678
//         instr_rom[3  ] = 32'hFF600113; // 0x00C       addi  x2, x0, -10            x2  = FFFF_FFF6
//         instr_rom[4  ] = 32'h00001217; // 0x010       auipc x4, 0x1                x4  = 0000_1010

//         // ---- 2. R-type 10종 (시프트량 = x2[4:0] = 22 → 상위 비트 마스킹 확인) ----
//         instr_rom[5  ] = 32'h002082B3; // 0x014       add   x5, x1, x2             x5  = 1234_566E
//         instr_rom[6  ] = 32'h40208333; // 0x018       sub   x6, x1, x2             x6  = 1234_5682
//         instr_rom[7  ] = 32'h0020C3B3; // 0x01C       xor   x7, x1, x2             x7  = EDCB_A98E
//         instr_rom[8  ] = 32'h0020E433; // 0x020       or    x8, x1, x2             x8  = FFFF_FFFE
//         instr_rom[9  ] = 32'h0020F4B3; // 0x024       and   x9, x1, x2             x9  = 1234_5670
//         instr_rom[10 ] = 32'h00209533; // 0x028       sll   x10, x1, x2            x10 = 9E00_0000
//         instr_rom[11 ] = 32'h002155B3; // 0x02C       srl   x11, x2, x2            x11 = 0000_03FF
//         instr_rom[12 ] = 32'h40215633; // 0x030       sra   x12, x2, x2            x12 = FFFF_FFFF
//         instr_rom[13 ] = 32'h001126B3; // 0x034       slt   x13, x2, x1            x13 = 0000_0001
//         instr_rom[14 ] = 32'h00113733; // 0x038       sltu  x14, x2, x1            x14 = 0000_0000

//         // ---- 3. I-type 9종 (음수 즉시값 포함) ----
//         instr_rom[15 ] = 32'hFFF08793; // 0x03C       addi  x15, x1, -1            x15 = 1234_5677
//         instr_rom[16 ] = 32'hFF712813; // 0x040       slti  x16, x2, -9            x16 = 0000_0001
//         instr_rom[17 ] = 32'hFFF0B893; // 0x044       sltiu x17, x1, -1            x17 = 0000_0001
//         instr_rom[18 ] = 32'hFFF0C913; // 0x048       xori  x18, x1, -1            x18 = EDCB_A987
//         instr_rom[19 ] = 32'h00716993; // 0x04C       ori   x19, x2, 7             x19 = FFFF_FFF7
//         instr_rom[20 ] = 32'h0FF0FA13; // 0x050       andi  x20, x1, 0xFF          x20 = 0000_0078
//         instr_rom[21 ] = 32'h00409A93; // 0x054       slli  x21, x1, 4             x21 = 2345_6780
//         instr_rom[22 ] = 32'h00415B13; // 0x058       srli  x22, x2, 4             x22 = 0FFF_FFFF
//         instr_rom[23 ] = 32'h40215B93; // 0x05C       srai  x23, x2, 2             x23 = FFFF_FFFD

//         // ---- 4. x0 쓰기 시도 (x0는 항상 0이어야 함) ----
//         instr_rom[24 ] = 32'h00500013; // 0x060       addi  x0, x0, 5              x0 변화 없음

//         // ---- 5. S-type 3종 / Load 5종 (base x24=0x50, 음수 offset) ----
//         instr_rom[25 ] = 32'h05000C13; // 0x064       addi  x24, x0, 0x50          x24 = 0000_0050
//         instr_rom[26 ] = 32'hFE1C2823; // 0x068       sw    x1, -16(x24)           M[0x40] = 1234_5678
//         instr_rom[27 ] = 32'hFE2C2A23; // 0x06C       sw    x2, -12(x24)           M[0x44] = FFFF_FFF6
//         instr_rom[28 ] = 32'hFE2C08A3; // 0x070       sb    x2, -15(x24)           M[0x40] = 1234_F678
//         instr_rom[29 ] = 32'hFE1C1B23; // 0x074       sh    x1, -10(x24)           M[0x44] = 5678_FFF6
//         instr_rom[30 ] = 32'hFF4C2C83; // 0x078       lw    x25, -12(x24)          x25 = 5678_FFF6  (addr=0x44)
//         instr_rom[31 ] = 32'hFF1C0D03; // 0x07C       lb    x26, -15(x24)          x26 = FFFF_FFF6  (addr=0x41)
//         instr_rom[32 ] = 32'hFF1C4D83; // 0x080       lbu   x27, -15(x24)          x27 = 0000_00F6  (addr=0x41)
//         instr_rom[33 ] = 32'hFF4C1E03; // 0x084       lh    x28, -12(x24)          x28 = FFFF_FFF6  (addr=0x44)
//         instr_rom[34 ] = 32'hFF4C5E83; // 0x088       lhu   x29, -12(x24)          x29 = 0000_FFF6  (addr=0x44)

//         // ---- 6. B-type taken (실패 시에만 x31 증가) ----
//         instr_rom[35 ] = 32'h00108463; // 0x08C       beq   x1, x1, +8             taken
//         instr_rom[36 ] = 32'h001F8F93; // 0x090       addi  x31, x31, 1            실행되면 안 됨 (실패 지점)
//         instr_rom[37 ] = 32'h00209463; // 0x094       bne   x1, x2, +8             taken
//         instr_rom[38 ] = 32'h001F8F93; // 0x098       addi  x31, x31, 1            실행되면 안 됨 (실패 지점)
//         instr_rom[39 ] = 32'h00114463; // 0x09C       blt   x2, x1, +8             taken
//         instr_rom[40 ] = 32'h001F8F93; // 0x0A0       addi  x31, x31, 1            실행되면 안 됨 (실패 지점)
//         instr_rom[41 ] = 32'h0020D463; // 0x0A4       bge   x1, x2, +8             taken
//         instr_rom[42 ] = 32'h001F8F93; // 0x0A8       addi  x31, x31, 1            실행되면 안 됨 (실패 지점)
//         instr_rom[43 ] = 32'h0010D463; // 0x0AC       bge   x1, x1, +8             taken
//         instr_rom[44 ] = 32'h001F8F93; // 0x0B0       addi  x31, x31, 1            실행되면 안 됨 (실패 지점)
//         instr_rom[45 ] = 32'h0020E463; // 0x0B4       bltu  x1, x2, +8             taken
//         instr_rom[46 ] = 32'h001F8F93; // 0x0B8       addi  x31, x31, 1            실행되면 안 됨 (실패 지점)
//         instr_rom[47 ] = 32'h00117463; // 0x0BC       bgeu  x2, x1, +8             taken
//         instr_rom[48 ] = 32'h001F8F93; // 0x0C0       addi  x31, x31, 1            실행되면 안 됨 (실패 지점)
//         instr_rom[49 ] = 32'h0010F463; // 0x0C4       bgeu  x1, x1, +8             taken
//         instr_rom[50 ] = 32'h001F8F93; // 0x0C8       addi  x31, x31, 1            실행되면 안 됨 (실패 지점)

//         // ---- 7. B-type not taken (잘못 분기하면 x31 증가 지점으로 감) ----
//         instr_rom[51 ] = 32'h00208463; // 0x0CC       beq   x1, x2, +8             not taken
//         instr_rom[52 ] = 32'h0080006F; // 0x0D0       jal   x0, +8                 -> 0xD8
//         instr_rom[53 ] = 32'h001F8F93; // 0x0D4       addi  x31, x31, 1            실행되면 안 됨 (실패 지점)
//         instr_rom[54 ] = 32'h00109463; // 0x0D8       bne   x1, x1, +8             not taken
//         instr_rom[55 ] = 32'h0080006F; // 0x0DC       jal   x0, +8                 -> 0xE4
//         instr_rom[56 ] = 32'h001F8F93; // 0x0E0       addi  x31, x31, 1            실행되면 안 됨 (실패 지점)
//         instr_rom[57 ] = 32'h0020C463; // 0x0E4       blt   x1, x2, +8             not taken
//         instr_rom[58 ] = 32'h0080006F; // 0x0E8       jal   x0, +8                 -> 0xF0
//         instr_rom[59 ] = 32'h001F8F93; // 0x0EC       addi  x31, x31, 1            실행되면 안 됨 (실패 지점)
//         instr_rom[60 ] = 32'h00115463; // 0x0F0       bge   x2, x1, +8             not taken
//         instr_rom[61 ] = 32'h0080006F; // 0x0F4       jal   x0, +8                 -> 0xFC
//         instr_rom[62 ] = 32'h001F8F93; // 0x0F8       addi  x31, x31, 1            실행되면 안 됨 (실패 지점)
//         instr_rom[63 ] = 32'h00116463; // 0x0FC       bltu  x2, x1, +8             not taken
//         instr_rom[64 ] = 32'h0080006F; // 0x100       jal   x0, +8                 -> 0x108
//         instr_rom[65 ] = 32'h001F8F93; // 0x104       addi  x31, x31, 1            실행되면 안 됨 (실패 지점)
//         instr_rom[66 ] = 32'h0020F463; // 0x108       bgeu  x1, x2, +8             not taken
//         instr_rom[67 ] = 32'h0080006F; // 0x10C       jal   x0, +8                 -> 0x114
//         instr_rom[68 ] = 32'h001F8F93; // 0x110       addi  x31, x31, 1            실행되면 안 됨 (실패 지점)

//         // ---- 8. x0 확인: x0 == x14(=0) 이어야 taken ----
//         instr_rom[69 ] = 32'h00E00463; // 0x114       beq   x0, x14, +8            taken
//         instr_rom[70 ] = 32'h001F8F93; // 0x118       addi  x31, x31, 1            실행되면 안 됨 (실패 지점)

//         // ---- 9. JAL/JALR: 함수 호출 후 복귀 (JALR 목적지 LSB 클리어 확인) ----
//         instr_rom[71 ] = 32'h00C00C6F; // 0x11C       jal   x24, +12 (func)        x24 = 0000_0120  (-> 0x128)
//         instr_rom[72 ] = 32'h0100006F; // 0x120 ret:  jal   x0, +16 (cont)         -> 0x130
//         instr_rom[73 ] = 32'h001F8F93; // 0x124       addi  x31, x31, 1            실행되면 안 됨 (실패 지점)
//         instr_rom[74 ] = 32'h001C01E7; // 0x128 func: jalr  x3, 1(x24)             x3  = 0000_012C  (-> 0x120)
//         instr_rom[75 ] = 32'h001F8F93; // 0x12C       addi  x31, x31, 1            실행되면 안 됨 (실패 지점)

//         // ---- 10. 역방향 분기 루프 (3회) ----
//         instr_rom[76 ] = 32'h00300F13; // 0x130 cont: addi  x30, x0, 3             x30 = 0000_0003
//         instr_rom[77 ] = 32'hFFFF0F13; // 0x134 loop: addi  x30, x30, -1           x30 = 0000_0002 → 0000_0001 → 0000_0000
//         instr_rom[78 ] = 32'hFE0F1EE3; // 0x138       bne   x30, x0, -4 (loop)     taken → taken → not taken

//         // ---- 11. 종료: 제자리 무한 루프 ----
//         instr_rom[79 ] = 32'h0000006F; // 0x13C halt: jal   x0, +0                 -> 0x13C
//     end

//     assign instr = instr_rom[instr_addr[8:2]];  // 128워드 → 주소 7비트만 사용
// endmodule

`timescale 1ns / 1ps

module instruction_memory (
    input  logic [31:0] instr_addr,
    output logic [31:0] instr
);

    // 깊이 64 워드 (주소 0x000 ~ 0x0FC)
    logic [31:0] instr_rom[0:63];

    // ============================================================
    // 종합 테스트 (64워드): opcode 9종 전부 + RV32I 명령어 37종 (FENCE/ECALL/EBREAK 제외)
    //  - 레지스터 초기값(x[i]=i)에 의존하지 않음 (모든 레지스터를 직접 세팅)
    //  - x31 = 실패 카운터 : 최종값이 0 이어야 PASS
    //  - not-taken 분기는 잘못 분기하면 공통 실패 블록(0x0F8)으로 가도록 해서 명령어 수 절약
    //  - 마지막 명령(0x0F4)은 제자리 무한 루프 → PC가 0x0F4에 머물면 종료
    //    (PC가 0x0F5에 머물면 JALR이 목적지 LSB를 클리어하지 않은 것)
    //
    // 최종 기대값
    //  x1  = 1234_5678   x9  = 1234_5670   x17 = 0000_0001   x25 = 5678_FFF6
    //  x2  = FFFF_FFF6   x10 = 9E00_0000   x18 = EDCB_A987   x26 = FFFF_FFF6
    //  x3  = 0000_00E4   x11 = 0000_03FF   x19 = FFFF_FFF7   x27 = 0000_00F6
    //  x4  = 0000_1010   x12 = FFFF_FFFF   x20 = 0000_0078   x28 = FFFF_FFF6
    //  x5  = 1234_566E   x13 = 0000_0001   x21 = 2345_6780   x29 = 0000_FFF6
    //  x6  = 1234_5682   x14 = 0000_0000   x22 = 0FFF_FFFF   x30 = 0000_0000
    //  x7  = EDCB_A98E   x15 = 1234_5677   x23 = FFFF_FFFD   x31 = 0000_0000
    //  x8  = FFFF_FFFE   x16 = 0000_0001   x24 = 0000_00DC
    //  M[0x40] = 1234_F678,  M[0x44] = 5678_FFF6   (data_ram[16], data_ram[17])
    // ============================================================
    initial begin
        // ---- 0. 초기화: 실패 카운터 x31 = 0 (레지스터 초기값 x[i]=i 에 의존하지 않음) ----
        instr_rom[0 ] = 32'h00000F93; // 0x000       addi  x31, x0, 0       x31 = 0000_0000

        // ---- 1. U-type (LUI/AUIPC) + 피연산자 준비 ----
        instr_rom[1 ] = 32'h123450B7; // 0x004       lui   x1, 0x12345      x1  = 1234_5000
        instr_rom[2 ] = 32'h67808093; // 0x008       addi  x1, x1, 0x678    x1  = 1234_5678
        instr_rom[3 ] = 32'hFF600113; // 0x00C       addi  x2, x0, -10      x2  = FFFF_FFF6
        instr_rom[4 ] = 32'h00001217; // 0x010       auipc x4, 0x1          x4  = 0000_1010

        // ---- 2. R-type 10종 (시프트량 = x2[4:0] = 22 → 상위 비트 마스킹 확인) ----
        instr_rom[5 ] = 32'h002082B3; // 0x014       add   x5, x1, x2       x5  = 1234_566E
        instr_rom[6 ] = 32'h40208333; // 0x018       sub   x6, x1, x2       x6  = 1234_5682
        instr_rom[7 ] = 32'h0020C3B3; // 0x01C       xor   x7, x1, x2       x7  = EDCB_A98E
        instr_rom[8 ] = 32'h0020E433; // 0x020       or    x8, x1, x2       x8  = FFFF_FFFE
        instr_rom[9 ] = 32'h0020F4B3; // 0x024       and   x9, x1, x2       x9  = 1234_5670
        instr_rom[10] = 32'h00209533; // 0x028       sll   x10, x1, x2      x10 = 9E00_0000
        instr_rom[11] = 32'h002155B3; // 0x02C       srl   x11, x2, x2      x11 = 0000_03FF
        instr_rom[12] = 32'h40215633; // 0x030       sra   x12, x2, x2      x12 = FFFF_FFFF
        instr_rom[13] = 32'h001126B3; // 0x034       slt   x13, x2, x1      x13 = 0000_0001
        instr_rom[14] = 32'h00113733; // 0x038       sltu  x14, x2, x1      x14 = 0000_0000

        // ---- 3. I-type 9종 (음수 즉시값 포함) ----
        instr_rom[15] = 32'hFFF08793; // 0x03C       addi  x15, x1, -1      x15 = 1234_5677
        instr_rom[16] = 32'hFF712813; // 0x040       slti  x16, x2, -9      x16 = 0000_0001
        instr_rom[17] = 32'hFFF0B893; // 0x044       sltiu x17, x1, -1      x17 = 0000_0001
        instr_rom[18] = 32'hFFF0C913; // 0x048       xori  x18, x1, -1      x18 = EDCB_A987
        instr_rom[19] = 32'h00716993; // 0x04C       ori   x19, x2, 7       x19 = FFFF_FFF7
        instr_rom[20] = 32'h0FF0FA13; // 0x050       andi  x20, x1, 0xFF    x20 = 0000_0078
        instr_rom[21] = 32'h00409A93; // 0x054       slli  x21, x1, 4       x21 = 2345_6780
        instr_rom[22] = 32'h00415B13; // 0x058       srli  x22, x2, 4       x22 = 0FFF_FFFF
        instr_rom[23] = 32'h40215B93; // 0x05C       srai  x23, x2, 2       x23 = FFFF_FFFD

        // ---- 4. x0 쓰기 시도 (x0는 항상 0이어야 함) ----
        instr_rom[24] = 32'h00500013; // 0x060       addi  x0, x0, 5        x0 변화 없음

        // ---- 5. S-type 3종 / Load 5종 (base x24=0x50, 음수 offset) ----
        instr_rom[25] = 32'h05000C13; // 0x064       addi  x24, x0, 0x50    x24 = 0000_0050
        instr_rom[26] = 32'hFE1C2823; // 0x068       sw    x1, -16(x24)     M[0x40] = 1234_5678
        instr_rom[27] = 32'hFE2C2A23; // 0x06C       sw    x2, -12(x24)     M[0x44] = FFFF_FFF6
        instr_rom[28] = 32'hFE2C08A3; // 0x070       sb    x2, -15(x24)     M[0x40] = 1234_F678
        instr_rom[29] = 32'hFE1C1B23; // 0x074       sh    x1, -10(x24)     M[0x44] = 5678_FFF6
        instr_rom[30] = 32'hFF4C2C83; // 0x078       lw    x25, -12(x24)    x25 = 5678_FFF6  (addr=0x44)
        instr_rom[31] = 32'hFF1C0D03; // 0x07C       lb    x26, -15(x24)    x26 = FFFF_FFF6  (addr=0x41)
        instr_rom[32] = 32'hFF1C4D83; // 0x080       lbu   x27, -15(x24)    x27 = 0000_00F6  (addr=0x41)
        instr_rom[33] = 32'hFF4C1E03; // 0x084       lh    x28, -12(x24)    x28 = FFFF_FFF6  (addr=0x44)
        instr_rom[34] = 32'hFF4C5E83; // 0x088       lhu   x29, -12(x24)    x29 = 0000_FFF6  (addr=0x44)

        // ---- 6. B-type taken 6종 (분기 안 하면 바로 다음 addi 로 x31 증가) ----
        instr_rom[35] = 32'h00108463; // 0x08C       beq   x1, x1, +8       taken
        instr_rom[36] = 32'h001F8F93; // 0x090       addi  x31, x31, 1      실행되면 안 됨 (실패 지점)
        instr_rom[37] = 32'h00209463; // 0x094       bne   x1, x2, +8       taken
        instr_rom[38] = 32'h001F8F93; // 0x098       addi  x31, x31, 1      실행되면 안 됨 (실패 지점)
        instr_rom[39] = 32'h00114463; // 0x09C       blt   x2, x1, +8       taken
        instr_rom[40] = 32'h001F8F93; // 0x0A0       addi  x31, x31, 1      실행되면 안 됨 (실패 지점)
        instr_rom[41] = 32'h0020D463; // 0x0A4       bge   x1, x2, +8       taken
        instr_rom[42] = 32'h001F8F93; // 0x0A8       addi  x31, x31, 1      실행되면 안 됨 (실패 지점)
        instr_rom[43] = 32'h0020E463; // 0x0AC       bltu  x1, x2, +8       taken
        instr_rom[44] = 32'h001F8F93; // 0x0B0       addi  x31, x31, 1      실행되면 안 됨 (실패 지점)
        instr_rom[45] = 32'h00117463; // 0x0B4       bgeu  x2, x1, +8       taken
        instr_rom[46] = 32'h001F8F93; // 0x0B8       addi  x31, x31, 1      실행되면 안 됨 (실패 지점)

        // ---- 7. B-type not taken 6종 (잘못 분기하면 공통 실패 블록 fail 로 감) ----
        instr_rom[47] = 32'h02208E63; // 0x0BC       beq   x1, x2, fail     not taken
        instr_rom[48] = 32'h02109C63; // 0x0C0       bne   x1, x1, fail     not taken
        instr_rom[49] = 32'h0220CA63; // 0x0C4       blt   x1, x2, fail     not taken
        instr_rom[50] = 32'h02115863; // 0x0C8       bge   x2, x1, fail     not taken
        instr_rom[51] = 32'h02116663; // 0x0CC       bltu  x2, x1, fail     not taken
        instr_rom[52] = 32'h0220F463; // 0x0D0       bgeu  x1, x2, fail     not taken

        // ---- 8. x0 확인: x0 != x14(=0) 이면 실패 ----
        instr_rom[53] = 32'h02E01263; // 0x0D4       bne   x0, x14, fail    not taken (x0 == 0 이어야 함)

        // ---- 9. JAL/JALR: 함수 호출 후 복귀 (JALR 목적지 LSB 클리어 확인) ----
        instr_rom[54] = 32'h00800C6F; // 0x0D8       jal   x24, func        x24 = 0000_00DC  (-> 0x0E0)
        instr_rom[55] = 32'h00C0006F; // 0x0DC ret:  jal   x0, cont         -> 0x0E8
        instr_rom[56] = 32'h001C01E7; // 0x0E0 func: jalr  x3, 1(x24)       x3  = 0000_00E4  (-> 0x0DC)
        instr_rom[57] = 32'h001F8F93; // 0x0E4       addi  x31, x31, 1      실행되면 안 됨 (JALR 미동작 시)

        // ---- 10. 역방향 분기 루프 (3회) ----
        instr_rom[58] = 32'h00300F13; // 0x0E8 cont: addi  x30, x0, 3       x30 = 0000_0003
        instr_rom[59] = 32'hFFFF0F13; // 0x0EC loop: addi  x30, x30, -1     x30 = 0000_0002 → 0000_0001 → 0000_0000
        instr_rom[60] = 32'hFE0F1EE3; // 0x0F0       bne   x30, x0, loop    taken → taken → not taken

        // ---- 11. 종료: 제자리 무한 루프 ----
        instr_rom[61] = 32'h0000006F; // 0x0F4 halt: jal   x0, +0           -> 0x0F4

        // ---- 12. 공통 실패 블록 (정상 흐름에서는 절대 도달하지 않음) ----
        instr_rom[62] = 32'h001F8F93; // 0x0F8 fail: addi  x31, x31, 1      not-taken 분기 실패 시에만 도달
        instr_rom[63] = 32'hFF9FF06F; // 0x0FC       jal   x0, halt         -> 0x0F4
    end

    assign instr = instr_rom[instr_addr[11:2]];  // 64워드 → 주소 6비트만 사용
endmodule