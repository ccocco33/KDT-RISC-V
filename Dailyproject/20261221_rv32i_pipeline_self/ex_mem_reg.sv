`timescale 1ns / 1ps
module ex_mem_reg(
    input logic clk,
    input logic [31:0] RD2,
    input logic [31:0]mux_4x1_control_mux_out,
    input logic [31:0]alu_result,
    output logic [31:0]exe_alu_result,
    output logic [31:0]exe_RD2,
    output logic [31:0]exe_mux_4x1_control_mux_out
);
always_ff @(posedge clk) begin 
    
    exe_mux_4x1_control_mux_out<=mux_4x1_control_mux_out;
    exe_RD2<=RD2;
    exe_alu_result <=alu_result;
end

endmodule
