`timescale 1ns / 1ps


module rv32i_cpu
    import rv32i_pkg::*;
(
    input  logic        clk,
    input  logic        rst,
    input  logic [31:0] instr,
    input  logic [31:0] drdata,
    output logic [31:0] instr_addr,
    output logic [ 3:0] byte_we,
    output logic [31:0] daddr,
    output logic [31:0] dwdata_processed,
    output logic        instr_en
);


    logic [31:0] dwdata;
    logic mem_misaligned;
    ex_ctrl_t ex_ctrl_EX, ex_ctrl_ID;
    mem_ctrl_t mem_ctrl_EX, mem_ctrl_ID;
    mem_ctrl_t mem_ctrl_MEM;
    wb_ctrl_t wb_ctrl_WB, wb_ctrl_ID;
    logic [31:0]mux_2x1_control_mux_out,mem_mux_2x1_control_mux_out,mux_4x1_control_mux_out,RD2,alu_result,exe_alu_result,exe_RD2,exe_mux_4x1_control_mux_out,imm_ext,dec_imm_ext;

    rv32i_decode_unit U_RV32I_DECODE_UNIT (
        // .clk(),
        // .rst(),
        .opcode(instr[6:0]),
        .funct3(instr[14:12]),
        .funct7(instr[31:25]),
        .WA(instr[11:7]),
        .instr_en(instr_en),
        .ex_ctrl_ID(ex_ctrl_ID),
        .mem_ctrl_ID(mem_ctrl_ID),
        .wb_ctrl_ID(wb_ctrl_ID),
        .*
    );
    rv32i_control_unit U_RV32I_CONTROL_UNIT (
        // .clk(),
        // .rst(),
        .mem_misaligned(mem_misaligned),  // 69~70줄 차단을 여기서 한다면
        .ex_ctrl_ID(ex_ctrl_ID),
        .mem_ctrl_ID(mem_ctrl_ID),
        .wb_ctrl_ID(wb_ctrl_ID),

        .ex_ctrl_EX  (ex_ctrl_EX),
        .mem_ctrl_EX (mem_ctrl_EX),
        .mem_ctrl_MEM(mem_ctrl_MEM),
        .wb_ctrl_WB  (wb_ctrl_WB),
        .*
    );
     mem_wb_reg U_MEM_WB_REG(
        .clk(clk),
.mux_2x1_control_mux_out(mux_2x1_control_mux_out),
.mem_mux_2x1_control_mux_out(mem_mux_2x1_control_mux_out)
    );
     ex_mem_reg U_EX_MEM_REG(
    .clk(clk),
    .RD2(RD2),
    .mux_4x1_control_mux_out(mux_4x1_control_mux_out),
    .alu_result(alu_result),
    .exe_alu_result(exe_alu_result),
    .exe_RD2(exe_RD2),
    .exe_mux_4x1_control_mux_out(exe_mux_4x1_control_mux_out)
);
 id_ex_reg U_ID_EX_REG(
    .clk(clk),
    .imm_ext(imm_ext),
    .dec_imm_ext(dec_imm_ext)
);
    rv32i_datapath U_RV32I_DATA_PATH (
        // .clk(),
        // .rst(),
        .instr(instr),
        // .drdata(),
        .pc_en(1),
        .ex_ctrl_EX(ex_ctrl_EX),
        .mem_ctrl_EX(mem_ctrl_EX),
        .mem_ctrl_MEM(mem_ctrl_MEM),
        .wb_ctrl_WB(wb_ctrl_WB),
        .mem_misaligned(mem_misaligned),
        .daddr(daddr),
        .dwdata(dwdata),
        .pc   (instr_addr),
        .RD2(RD2),
    .mux_4x1_control_mux_out(mux_4x1_control_mux_out),
    .alu_result(alu_result),
    .exe_alu_result(exe_alu_result),
    .exe_RD2(exe_RD2),
    .exe_mux_4x1_control_mux_out(exe_mux_4x1_control_mux_out),
    .mux_2x1_control_mux_out(mux_2x1_control_mux_out),
.mem_mux_2x1_control_mux_out(mem_mux_2x1_control_mux_out),
.imm_ext(imm_ext),
    .dec_imm_ext(dec_imm_ext),
        .*
        );
        byte_write_enable U_BYTE_WRITE_ENABLE (
            .dwe(mem_ctrl_MEM.dwe),
            .daddr_2bit(daddr[1:0]),
            .funct3(mem_ctrl_MEM.funct3),
            .dwdata(dwdata),
            .dwdata_processed(dwdata_processed),
            .byte_we(byte_we)
        );
    
endmodule
