`timescale 1ns / 1ps

module rv32i_soc (
    input logic clk,
    input logic rst
    // output logic [31:0] instr,
    // output logic [31:0] drdata
);

    logic [31:0] instr, drdata;
    logic [31:0] instr_addr, daddr, dwdata, dwdata_processed;
    logic [3:0] byte_we;
    logic instr_en;
    // logic wReq,rReq,PREADY,PWRITE,PEnable,READY;
    // logic [2:0] itype;
    rv32i_cpu U_RV32I_CPU (.*);
    instruction_memory U_INSTR_ROM (
        .*,
        .instr_en(1)
    );
    data_mem U_DATA_MEM (
        .*,
        .daddr({2'b00, daddr[31:2]})
    );

endmodule


