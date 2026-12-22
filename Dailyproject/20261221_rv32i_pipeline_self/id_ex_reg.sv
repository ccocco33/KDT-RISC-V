`timescale 1ns / 1ps

module id_ex_reg (
    input  logic        clk,
    input  logic [31:0] imm_ext,
    output logic [31:0] dec_imm_ext
);

    register_32bit U_DEC_IMM (
        .clk         (clk),
        .i_data_32bit(imm_ext),
        .o_data_32bit(dec_imm_ext)
    );
endmodule
