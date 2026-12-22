`timescale 1ns / 1ps

module rv32i_top (
    input  logic       clk,
    input  logic       btn_c,
    input  logic [7:0] GPI,               
    output logic [7:0] GPO
);

    localparam RAM_DEPTH   = 256;
    localparam RAM_A_WIDTH = $clog2(RAM_DEPTH) - 1;

    logic rst_n;
    assign rst_n = ~btn_c;

    logic [31:0] instr, instr_addr;
    // logic        dwe;  // data memory write enable
    logic [ 2:0] itype;  // data memory command for Stype, Ltype
    logic [31:0] addr;
    logic [31:0] wdata;
    logic [31:0] rdata;

    // APB REQUESTER
    logic [31:0] PADDR;     // to completer
    logic [ 5:0] PSELx;     // to select completer
    logic        PENABLE;   // APB enable
    logic        PWRITE;    // write enable
    logic [31:0] PWDATA;    // from CPU
    logic [ 5:0] PREADY;    // from completer
    logic [31:0] PRDATA0;   // RAM
    logic [31:0] PRDATA1;   // GPO
    logic [31:0] PRDATA2;   // GPI
    logic [31:0] PRDATA3;   // GPIO (미사용)
    logic [31:0] PRDATA4;   // FND  (미사용)
    logic [31:0] PRDATA5;   // UART (미사용)

    // SYSTEM
    logic        wreq;  // write transfer
    logic        rreq;  // read transfer
    logic        READY; // to CPU

    rv32i_cpu U_RV32I_CPU (.*);
    instruction_mem U_INSTR_ROM (.*);
    //    data_mem U_DATA_MEM (.*);

    apb_requester U_APB_REQ (
        .PCLK   (clk),
        .PRESETn(rst_n),

        // APB REQUESTER
        .*,
        .PSELx  (PSELx),
        .PREADY (PREADY),    // from completer
        .PRDATA0(PRDATA0),
        .PRDATA1(PRDATA1),
        .PRDATA2(PRDATA2),
        .PRDATA3(PRDATA3),
        .PRDATA4(PRDATA4),
        .PRDATA5(PRDATA5)
    );

    apb_data_mem #(
        .DEPTH  (RAM_DEPTH),
        .A_WIDTH(RAM_A_WIDTH)
    ) U_APB_DATA_MEM (
        .PCLK  (clk),
        .PSEL  (PSELx[0]),
        .PREADY(PREADY[0]),
        .PRDATA(PRDATA0),
        .PADDR (PADDR[RAM_A_WIDTH:0]),
        .*
    );

    apb_gpo U_APB_GPO (
        .PCLK   (clk),
        .PRESETn(rst_n),
        .PADDR  (PADDR),
        .PSEL   (PSELx[1]),
        .PENABLE(PENABLE),
        .PWRITE (PWRITE),
        .PWDATA (PWDATA),
        .PREADY (PREADY[1]),
        .PRDATA (PRDATA1),
        .GPO    (GPO)
    );


    apb_gpi U_APB_GPI (
        .PCLK   (clk),
        .PRESETn(rst_n),
        .PADDR  (PADDR),
        .PSEL   (PSELx[2]),
        .PENABLE(PENABLE),
        .PWRITE (PWRITE),
        .PWDATA (PWDATA),
        .PREADY (PREADY[2]),
        .PRDATA (PRDATA2),
        .GPI    (GPI)
    );


endmodule