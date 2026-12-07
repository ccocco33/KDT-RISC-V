`timescale 1ns / 1ps
package rv32i_pkg;
    `define SIM_DEBUG
    //opcode
    typedef enum logic [6:0] {
        OP_RTYPE  = 7'b011_0011,
        OP_BTYPE  = 7'b110_0011,
        OP_STYPE  = 7'b010_0011,
        OP_ILTYPE = 7'b000_0011,
        OP_ITYPE  = 7'b001_0011,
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
endpackage
