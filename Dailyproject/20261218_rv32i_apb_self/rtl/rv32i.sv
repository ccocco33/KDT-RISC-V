`timescale 1ns / 1ps

module rv32i_soc(
    input  logic        clk,
    input  logic        rst
    // output logic [31:0] instr,
    // output logic [31:0] drdata
);

    logic [31:0] instr,drdata;
    logic [31:0] instr_addr, daddr, dwdata, dwdata_processed;
    logic [3:0] byte_we,PSTRB;
    logic wReq,rReq,PREADY,PWRITE,PEnable,READY;
    // logic [2:0] itype;
    rv32i_cpu U_RV32I_CPU (.*);
    instruction_memory U_INSTR_ROM (.*);
    // data_mem U_DATA_MEM (
    //     .*,
    //     .daddr({2'b00, daddr[31:2]})
    // );
     bridge U_REQUESTER_APB(
    .PCLK(clk),
    .PRESETn(rst),
    .Addr({2'b00, daddr[31:2]}),
    .wData(dwdata_processed),
    // .wReq(),
    // .rReq(),
    .PRData0(),
    .PRData1(),
    .PRData2(),
    .PRData3(),
    .PRData4(),
    .PRData5(),

    .PReady0(),
    .PReady1(),
    .PReady2(),
    .PReady3(),
    .PReady4(),
    .PReady5(),
    .wStrb(byte_we),
    // .PREADY(),
    .PSel0(),
    .PSel1(),
    .PSel2(),
    .PSel3(),
    .PSel4(),
    .PSel5(),
    .rData(drdata),
    .PEnable(PEnable),
    .PWRITE(PWRITE),
    .PAddr(daddr),
    .PWdata(dwdata),
    .PSTRB(PSTRB),
    .*
);
endmodule


