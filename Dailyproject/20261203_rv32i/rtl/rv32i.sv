`timescale 1ns / 1ps

module rv32i_top (
    input clk,
    input rst
);
logic [31:0] instr, instr_addr;
    rv32i_cpu U_RV32I_CPU (.*);
    insturction_memory U_INSTR_ROM (.*);
endmodule


