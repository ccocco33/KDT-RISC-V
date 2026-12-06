`timescale 1ns / 1ps

module instruction_memory (
    input  logic [31:0] instr_addr,
    output logic [31:0] instr
);

    logic [31:0] instr_rom[0:31];  //원래는ffff_ffff까지

    initial begin
    // ---- 패턴 준비 ----
    instr_rom[0]  = 32'h40100A33; // sub x20, x0, x1      x20 = FFFF_FFFF
    instr_rom[1]  = 32'h01889AB3; // sll x21, x17, x24    x21 = 1100_0000
    instr_rom[2]  = 32'h012AEAB3; // or  x21, x21, x18    x21 = 1100_0012

    // ---- 배경 채우기 (word0~3 = FFFF_FFFF) ----
    instr_rom[3]  = 32'h01402023; // sw x20, 0(x0)
    instr_rom[4]  = 32'h01402223; // sw x20, 4(x0)
    instr_rom[5]  = 32'h01402423; // sw x20, 8(x0)
    instr_rom[6]  = 32'h01402623; // sw x20, 12(x0)

    // ---- case 1~3: 4개 byte lane + 이웃 보존 + 하위 8bit만 ----
    instr_rom[7]  = 32'h01500023; // sb x21, 0(x0)    addr 0  → word0 = FFFF_FF12
    instr_rom[8]  = 32'h015002A3; // sb x21, 5(x0)    addr 5  → word1 = FFFF_12FF
    instr_rom[9]  = 32'h01500523; // sb x21, 10(x0)   addr 10 → word2 = FF12_FFFF
    instr_rom[10] = 32'h015007A3; // sb x21, 15(x0)   addr 15 → word3 = 12FF_FFFF

    // ---- case 4: 음수 offset (sign extension) ----
    instr_rom[11] = 32'h014C2023; // sw x20, 0(x24)   word6 = FFFF_FFFF
    instr_rom[12] = 32'hFF5E0EA3; // sb x21, -3(x28)  addr 25 → word6 = FFFF_12FF

    // ---- case 5: 같은 word에 연속 SB로 word 조립 ----
    instr_rom[13] = 32'h03900023; // sb x25, 32(x0)   byte0 = 19
    instr_rom[14] = 32'h03A000A3; // sb x26, 33(x0)   byte1 = 1A
    instr_rom[15] = 32'h03B00123; // sb x27, 34(x0)   byte2 = 1B
    instr_rom[16] = 32'h03D001A3; // sb x29, 35(x0)   byte3 = 1D → word8 = 1D1B_1A19

    // ---- case 6: 메모리 마지막 바이트 (DEPTH=64 → addr 255) ----
    instr_rom[17] = 32'h0F402E23; // sw x20, 252(x0)  word63 = FFFF_FFFF
    instr_rom[18] = 32'h0F500FA3; // sb x21, 255(x0)  word63 = 12FF_FFFF

    // ---- case 7: x0 소스 (0 저장) ----
    instr_rom[19] = 32'h000000A3; // sb x0, 1(x0)     word0 = FFFF_0012
end
    assign instr = instr_rom[instr_addr[31:2]]; // 아래 두비트를 자르면 나누기 4와 같다.
endmodule

