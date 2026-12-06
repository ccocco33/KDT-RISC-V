`timescale 1ns / 1ps

// package rv32i_pkg;
//     `define SIM_DEBUG
//     //opcode
//     typedef enum logic [6:0] {
//         OP_RTYPE  = 7'b011_0011,
//         OP_BTYPE  = 7'b110_0011,
//         OP_STYPE  = 7'b010_0011,
//         OP_ILTYPE = 7'b000_0011,
//         OP_ITYPE  = 7'b001_0011
//     } opcode_e;
//     //r-type
//     typedef enum logic [3:0] {
//         ADD  = 4'b0_000,
//         SUB  = 4'b1_000,
//         XOR  = 4'b0_100,
//         OR   = 4'b0_110,
//         AND  = 4'b0_111,
//         SLL  = 4'b0_001,
//         SRL  = 4'b0_101,
//         SRA  = 4'b1_101,
//         SLT  = 4'b0_010,
//         SLTU = 4'b0_011
//     } instr_rtype_e;
//     //s-type
//     typedef enum logic [2:0] {
//         SB = 3'b000,
//         SH = 3'b001,
//         SW = 3'b010
//     } instr_stype_e;
// endpackage

module computer (
    input clk,
    input rst
);
    logic [31:0] instr, instr_addr, daddr, dwdata,dwdata_processed,drdata;
    logic [3:0]byte_we;
    // logic [2:0] itype;
    rv32i_cpu U_RV32I_CPU (.*);
    instruction_memory U_INSTR_ROM (.*);
    data_mem U_DATA_MEM (.*,
    .daddr({2'b00,daddr[31:2]})
    );
endmodule


