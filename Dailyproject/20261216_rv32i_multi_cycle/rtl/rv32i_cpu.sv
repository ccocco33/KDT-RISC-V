`timescale 1ns / 1ps


module rv32i_cpu (
    input               clk,
    input               rst,
    // instruction rom
    input        [31:0] instr,
    output logic [31:0] instr_addr,
    // data memory
    input logic [31:0] drdata,
    output logic        dwe,         // data memory write enable
    output logic [ 2:0] itype,       // data memory command for Stype, Ltype
    output logic [31:0] daddr,
    output logic [31:0] dwdata
);

    logic       rf_we,branch,pc_en;
    logic [3:0] alu_control;
    logic       alusrc,jal,jalr;
    logic  [2:0]     wbsrc;

    rv32i_control_unit U_RV32I_CNTL_UNIT (
        .opcode(instr[6:0]),
        .funct3(instr[14:12]),
        .funct7(instr[31:25]),
        .pc_en(pc_en),
        .*
        // .rf_we      (),  // register file write enable
        // .alu_control()  // alu control
    );

    rv32i_datapath U_RV32I_DATAPATH (
        .clk  (clk),
        .rst  (rst),
        .instr(instr),
        .en(pc_en),
        .pc   (instr_addr),
        // .rf_we      (),
        // .alu_control(),
        .*
    );

endmodule
