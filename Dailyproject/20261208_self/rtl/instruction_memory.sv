`timescale 1ns / 1ps

module instruction_memory (
    input  logic [31:0] instr_addr,
    output logic [31:0] instr
);

    logic [31:0] instr_rom[0:31];  //원래는ffff_ffff까지

    //     initial begin
    //     instr_rom[0]  = 32'hFFF00093; // addi  x1,  x0, -1      x1  = FFFF_FFFF
    //     instr_rom[1]  = 32'h00A28113; // addi  x2,  x5, 10      x2  = 0000_000F
    //     instr_rom[2]  = 32'h0010A193; // slti  x3,  x1, 1       x3  = 0000_0001 (-1 < 1)
    //     instr_rom[3]  = 32'h0010B213; // sltiu x4,  x1, 1       x4  = 0000_0000 (unsigned로는 큼)
    //     instr_rom[4]  = 32'hFFF2C313; // xori  x6,  x5, -1      x6  = FFFF_FFFA (not 5)
    //     instr_rom[5]  = 32'h0F02E393; // ori   x7,  x5, 0x0F0   x7  = 0000_00F5
    //     instr_rom[6]  = 32'h0F00F413; // andi  x8,  x1, 0x0F0   x8  = 0000_00F0
    //     instr_rom[7]  = 32'h00409493; // slli  x9,  x1, 4       x9  = FFFF_FFF0
    //     instr_rom[8]  = 32'h0040D513; // srli  x10, x1, 4       x10 = 0FFF_FFFF
    //     instr_rom[9]  = 32'h4040D593; // srai  x11, x1, 4       x11 = FFFF_FFFF
    //     instr_rom[10] = 32'hC0000613; // addi  x12, x0, -1024   x12 = FFFF_FC00
    // end
    // initial begin
    //     // ---- 바이트 값 준비 ----
    //     instr_rom[0]  = 32'h07800093; // addi x1,  x0, 0x78   x1  = 0000_0078
    //     instr_rom[1]  = 32'hFF600113; // addi x2,  x0, -10    x2  = FFFF_FFF6
    //     instr_rom[2]  = 32'h03400193; // addi x3,  x0, 0x34   x3  = 0000_0034
    //     instr_rom[3]  = 32'hF9200213; // addi x4,  x0, -110   x4  = FFFF_FF92
    //     // ---- 메모리 워드0 = 9234_F678 만들기 ----
    //     instr_rom[4]  = 32'h00100023; // sb   x1,  0(x0)
    //     instr_rom[5]  = 32'h002000A3; // sb   x2,  1(x0)
    //     instr_rom[6]  = 32'h00300123; // sb   x3,  2(x0)
    //     instr_rom[7]  = 32'h004001A3; // sb   x4,  3(x0)      M[0] = 9234_F678
    //     // ---- 로드 테스트 ----
    //     instr_rom[8]  = 32'h00002503; // lw   x10, 0(x0)      x10 = 9234_F678
    //     instr_rom[9]  = 32'h00100583; // lb   x11, 1(x0)      x11 = FFFF_FFF6
    //     instr_rom[10] = 32'h00104603; // lbu  x12, 1(x0)      x12 = 0000_00F6
    //     instr_rom[11] = 32'h00000683; // lb   x13, 0(x0)      x13 = 0000_0078
    //     instr_rom[12] = 32'h00201703; // lh   x14, 2(x0)      x14 = FFFF_9234
    //     instr_rom[13] = 32'h00205783; // lhu  x15, 2(x0)      x15 = 0000_9234
    //     instr_rom[14] = 32'h00001803; // lh   x16, 0(x0)      x16 = FFFF_F678
    //     instr_rom[15] = 32'h00005883; // lhu  x17, 0(x0)      x17 = 0000_F678
    //     instr_rom[16] = 32'h00304903; // lbu  x18, 3(x0)      x18 = 0000_0092
    //     instr_rom[17] = 32'h00300983; // lb   x19, 3(x0)      x19 = FFFF_FF92
    //     // ---- base + 음수 offset ----
    //     instr_rom[18] = 32'h00800A13; // addi x20, x0, 8      x20 = 0000_0008
    //     instr_rom[19] = 32'hFF8A2A83; // lw   x21, -8(x20)    x21 = 9234_F678
    // end
    
    // ============================================================
    // 테스트 1: I-type 연산 (레지스터 초기값 x[i] = i)
    // ============================================================
    // initial begin
    //     instr_rom[0]  = 32'hFFF00093; // addi  x1,  x0, -1      x1  = FFFF_FFFF
    //     instr_rom[1]  = 32'h00A28113; // addi  x2,  x5, 10      x2  = 0000_000F
    //     instr_rom[2]  = 32'h0010A193; // slti  x3,  x1, 1       x3  = 0000_0001
    //     instr_rom[3]  = 32'h0010B213; // sltiu x4,  x1, 1       x4  = 0000_0000
    //     instr_rom[4]  = 32'hFFF2C313; // xori  x6,  x5, -1      x6  = FFFF_FFFA
    //     instr_rom[5]  = 32'h0F02E393; // ori   x7,  x5, 0x0F0   x7  = 0000_00F5
    //     instr_rom[6]  = 32'h0F00F413; // andi  x8,  x1, 0x0F0   x8  = 0000_00F0
    //     instr_rom[7]  = 32'h00409493; // slli  x9,  x1, 4       x9  = FFFF_FFF0
    //     instr_rom[8]  = 32'h0040D513; // srli  x10, x1, 4       x10 = 0FFF_FFFF
    //     instr_rom[9]  = 32'h4040D593; // srai  x11, x1, 4       x11 = FFFF_FFFF
    //     instr_rom[10] = 32'hC0000613; // addi  x12, x0, -1024   x12 = FFFF_FC00
    // end

    // ============================================================
    // 테스트 2: 로드 (sb로 M[0] = 9234_F678을 만든 뒤 읽기)
    // ============================================================
    // initial begin
    //     instr_rom[0]  = 32'h07800093; // addi x1,  x0, 0x78   x1  = 0000_0078
    //     instr_rom[1]  = 32'hFF600113; // addi x2,  x0, -10    x2  = FFFF_FFF6
    //     instr_rom[2]  = 32'h03400193; // addi x3,  x0, 0x34   x3  = 0000_0034
    //     instr_rom[3]  = 32'hF9200213; // addi x4,  x0, -110   x4  = FFFF_FF92
    //     instr_rom[4]  = 32'h00100023; // sb   x1,  0(x0)
    //     instr_rom[5]  = 32'h002000A3; // sb   x2,  1(x0)
    //     instr_rom[6]  = 32'h00300123; // sb   x3,  2(x0)
    //     instr_rom[7]  = 32'h004001A3; // sb   x4,  3(x0)      M[0] = 9234_F678
    //     instr_rom[8]  = 32'h00002503; // lw   x10, 0(x0)      x10 = 9234_F678
    //     instr_rom[9]  = 32'h00100583; // lb   x11, 1(x0)      x11 = FFFF_FFF6
    //     instr_rom[10] = 32'h00104603; // lbu  x12, 1(x0)      x12 = 0000_00F6
    //     instr_rom[11] = 32'h00000683; // lb   x13, 0(x0)      x13 = 0000_0078
    //     instr_rom[12] = 32'h00201703; // lh   x14, 2(x0)      x14 = FFFF_9234
    //     instr_rom[13] = 32'h00205783; // lhu  x15, 2(x0)      x15 = 0000_9234
    //     instr_rom[14] = 32'h00001803; // lh   x16, 0(x0)      x16 = FFFF_F678
    //     instr_rom[15] = 32'h00005883; // lhu  x17, 0(x0)      x17 = 0000_F678
    //     instr_rom[16] = 32'h00304903; // lbu  x18, 3(x0)      x18 = 0000_0092
    //     instr_rom[17] = 32'h00300983; // lb   x19, 3(x0)      x19 = FFFF_FF92
    //     instr_rom[18] = 32'h00800A13; // addi x20, x0, 8      x20 = 0000_0008
    //     instr_rom[19] = 32'hFF8A2A83; // lw   x21, -8(x20)    x21 = 9234_F678
    // end

    // ============================================================
    // 테스트 3: 분기 (taken → 다음 addi 건너뜀 → 초기값 유지
    //               not taken → addi 실행 → FFFF_FFFF)
    // ============================================================
    initial begin
        instr_rom[0]  = 32'hFFF00393; // addi x7,  x0, -1    x7  = FFFF_FFFF
        instr_rom[1]  = 32'h00528463; // beq  x5, x5, +8     taken
        instr_rom[2]  = 32'hFFF00513; // addi x10, x0, -1    x10 = 0000_000A (유지)
        instr_rom[3]  = 32'h00628463; // beq  x5, x6, +8     not taken
        instr_rom[4]  = 32'hFFF00593; // addi x11, x0, -1    x11 = FFFF_FFFF
        instr_rom[5]  = 32'h00629463; // bne  x5, x6, +8     taken
        instr_rom[6]  = 32'hFFF00613; // addi x12, x0, -1    x12 = 0000_000C (유지)
        instr_rom[7]  = 32'h00529463; // bne  x5, x5, +8     not taken
        instr_rom[8]  = 32'hFFF00693; // addi x13, x0, -1    x13 = FFFF_FFFF
        instr_rom[9]  = 32'h0053C463; // blt  x7, x5, +8     taken (-1 < 5)
        instr_rom[10] = 32'hFFF00713; // addi x14, x0, -1    x14 = 0000_000E (유지)
        instr_rom[11] = 32'h0072C463; // blt  x5, x7, +8     not taken
        instr_rom[12] = 32'hFFF00793; // addi x15, x0, -1    x15 = FFFF_FFFF
        instr_rom[13] = 32'h0072D463; // bge  x5, x7, +8     taken (5 >= -1)
        instr_rom[14] = 32'hFFF00813; // addi x16, x0, -1    x16 = 0000_0010 (유지)
        instr_rom[15] = 32'h0052D463; // bge  x5, x5, +8     taken (같음)
        instr_rom[16] = 32'hFFF00893; // addi x17, x0, -1    x17 = 0000_0011 (유지)
        instr_rom[17] = 32'h0053D463; // bge  x7, x5, +8     not taken
        instr_rom[18] = 32'hFFF00913; // addi x18, x0, -1    x18 = FFFF_FFFF
        instr_rom[19] = 32'h0072E463; // bltu x5, x7, +8     taken (5 < 0xFFFFFFFF)
        instr_rom[20] = 32'hFFF00993; // addi x19, x0, -1    x19 = 0000_0013 (유지)
        instr_rom[21] = 32'h0053E463; // bltu x7, x5, +8     not taken
        instr_rom[22] = 32'hFFF00A13; // addi x20, x0, -1    x20 = FFFF_FFFF
        instr_rom[23] = 32'h0053F463; // bgeu x7, x5, +8     taken
        instr_rom[24] = 32'hFFF00A93; // addi x21, x0, -1    x21 = 0000_0015 (유지)
        instr_rom[25] = 32'h0072F463; // bgeu x5, x7, +8     not taken
        instr_rom[26] = 32'hFFF00B13; // addi x22, x0, -1    x22 = FFFF_FFFF
        instr_rom[27] = 32'h00000C93; // addi x25, x0, 0     x25 = 0
        instr_rom[28] = 32'h00300B93; // addi x23, x0, 3     x23 = 3
        instr_rom[29] = 32'h001C8C93; // loop: addi x25, x25, 1
        instr_rom[30] = 32'hFFFB8B93; // addi x23, x23, -1
        instr_rom[31] = 32'hFE0B9CE3; // bne  x23, x0, -8    → x25 = 3, x23 = 0
    end
    assign instr =instr_rom[instr_addr[31:2]]; // 아래 두비트를 자르면 나누기 4와 같다.
endmodule

