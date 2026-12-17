`timescale 1ns / 1ps
package rv32i_pkg;
    `define SIM_DEBUG
    //opcode
    `define SIGNAL_DEBUG
    `define SIM_ROM
    `define VCS
    typedef enum logic [6:0] {
        OP_RTYPE = 7'b011_0011,
        OP_BTYPE = 7'b110_0011,
        OP_STYPE = 7'b010_0011,
        OP_ILTYPE = 7'b000_0011,
        OP_ITYPE = 7'b001_0011,
        OP_JTYPE = 7'b110_1111,
        OP_JLTYPE = 7'b110_0111,
        OP_UTYPE_LUI = 7'b011_0111,
        OP_UTYPE_AUIPC = 7'b001_0111
    } opcode_e;
    //r-type
    typedef enum logic [3:0] {
        ADD  = 4'b0_000,
        SUB  = 4'b1_000,
        XOR  = 4'b0_100,
        OR   = 4'b0_110,
        AND  = 4'b0_111,
        SLL  = 4'b0_001,
        SRL  = 4'b0_101,
        SRA  = 4'b1_101,
        SLT  = 4'b0_010,
        SLTU = 4'b0_011
    } instr_rtype_e;
    //s-type
    typedef enum logic [2:0] {
        SB = 3'b000,
        SH = 3'b001,
        SW = 3'b010
    } instr_stype_e;
    // IL Type instruction
    typedef enum logic [2:0] {
        LB  = 3'b000,
        LBU = 3'b100,
        LH  = 3'b001,
        LHU = 3'b101,
        LW  = 3'b010
    } instr_iltype_e;
    typedef enum logic [2:0] {
        ADDI  = 3'b000,
        SLTI  = 3'b010,
        SLTIU = 3'b011,
        XORI  = 3'b100,
        ORI   = 3'b110,
        ANDI  = 3'b111,
        SLLI  = 3'b001,
        SRLI_SRAI = 3'b101// funct7[5]로 구분
    } instr_itype_e;
    typedef enum logic [2:0] {
        BEQ  = 3'b000,
        BNE  = 3'b001,
        BLT  = 3'b100,
        BGE  = 3'b101,
        BLTU = 3'b110,
        BGEU = 3'b111
    } instr_btype_e;
    typedef enum logic [2:0] {
        WB_ALU   = 3'b000,
        WB_MEM   = 3'b001,
        WB_PC4   = 3'b010,
        WB_PCIMM = 3'b011,
        WB_IMM   = 3'b100
    } regsrc_e;
endpackage
