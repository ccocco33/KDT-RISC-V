`timescale 1ns / 1ps

module rv32i_cpu (
    input               clk,
    input               rst_n,
    input        [31:0] instr,
    output       [31:0] instr_addr,
    // output logic        dwe,
    input  logic [31:0] rdata,      // from data memory
    output logic [31:0] wdata,
    output logic [31:0] addr,
    // APB BUS SIGNAL
    input  logic        READY,
    output logic [ 2:0] itype,
    output logic        wreq,
    output logic        rreq
);

    logic       rf_we;
    logic       branch;
    logic       jal;
    logic       jalr;
    logic [3:0] alu_control;
    logic       alusrc;
    logic [2:0] wbsrc;
    logic       pc_en;


    rv32i_control_unit U_RV32I_CONTROL_UNIT (
        .opcode(instr[6:0]),
        .funct3(instr[14:12]),
        .funct7(instr[31:25]),
        .*
        // .rf_we      (),
        // .alu_control()
    );

    rv32i_datapath U_RV32I_DATAPATH (
        .instr(instr),
        .pc   (instr_addr),
        .*
        // .rf_we      (),
        // .alu_control(),

    );
endmodule
