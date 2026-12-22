`timescale 1ns / 1ps

module mem_wb_reg(
input logic clk,
input logic [31:0] mux_2x1_control_mux_out,
output logic [31:0]mem_mux_2x1_control_mux_out
    );
    register_32bit U_MEM_MUX_2X1_OUT (
        .clk(clk),
        .i_data_32bit(mux_2x1_control_mux_out),
        .o_data_32bit(mem_mux_2x1_control_mux_out)
    );
endmodule
