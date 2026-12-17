`timescale 1ns / 1ps


module rv32i_cpu
    import rv32i_pkg::*;
(
    input  logic        clk,
    input  logic        rst,
    input  logic [31:0] instr,
    input  logic [31:0] drdata,
    input               READY,
    output logic [31:0] instr_addr,
    // output logic        dwe,
    output logic [ 3:0] byte_we,
    // output logic [2:0]  itype,
    output logic [31:0] daddr,
    output logic [31:0] dwdata_processed,
    output logic        wReq,
    output logic        rReq
);

    logic [ 3:0] alu_control;
    logic [31:0] dwdata;
    logic rf_we, alusrc, dwe, branch, jal, jalr, pc_en;
    logic [2:0] regsrc;

    byte_write_enable U_BYTE_WRITE_ENABLE (
        .dwe(dwe),
        .daddr_2bit(daddr[1:0]),
        .funct3(instr[14:12]),
        .dwdata(dwdata),
        .dwdata_processed(dwdata_processed),
        .byte_we(byte_we)
    );
    rv32i_control_unit U_RV32I_CNTL_UNIT (
        .opcode(instr[6:0]),
        .funct3(instr[14:12]),
        .funct7(instr[31:25]),
        // .rf_we      (rf_we),         //register file write enable
        // .alu_control(alu_control)    // alu control
        .alusrc(alusrc),
        // .itype(),
        .dwe(dwe),
        .pc_en(pc_en),
        .*
    );
    rv32i_datapath U_RV32I_DATA_PATH (
        .*,
        // .clk        (clk),
        // .rst        (rst),
        .instr(instr),
        // .rf_we      (rf_we),
        .alusrc(alusrc),
        .pc_en(pc_en),
        // .alu_control(alu_control),
        .pc   (instr_addr)
    );
endmodule
