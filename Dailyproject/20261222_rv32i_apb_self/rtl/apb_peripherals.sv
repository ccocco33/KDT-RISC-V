`timescale 1ns / 1ps

// apb_peripherals
//  CPU 쪽 요청(cpu_*)을 받아 APB 버스로 각 주변장치에 전달하는 묶음
//  바깥에는 CPU 신호와 보드 핀만 보이고, APB 신호(PSEL, PENABLE ...)는 내부에만 존재
//
//  메모리 맵
//   PSEL0 : RAM   0x1000_0000 ~
//   PSEL1 : GPO   0x2000_0000 ~ 0x2000_0FFF
//   PSEL2 : GPI   0x2000_1000 ~ 0x2000_1FFF
//   PSEL3 : GPIO  0x2000_2000 ~ 0x2000_2FFF  (미구현)
//   PSEL4 : FND   0x2000_3000 ~ 0x2000_3FFF  (미구현)
//   PSEL5 : UART  0x2000_4000 ~ 0x2000_4FFF  (미구현)
module apb_peripherals (
    input  logic        clk,
    input  logic        rst,        // active-low reset
    // CPU 요청
    input  logic [31:0] cpu_addr,   // 바이트 주소
    input  logic [31:0] cpu_wdata,  // sb/sh 정렬된 쓰기 데이터
    input  logic [ 3:0] cpu_wstrb,  // 바이트 쓰기 enable
    input  logic        cpu_wreq,   // store
    input  logic        cpu_rreq,   // load
    // CPU 응답
    output logic        cpu_ready,  // 전송 완료
    output logic [31:0] cpu_rdata,  // 읽은 데이터 (cpu_ready 일 때 유효)
    // 보드 핀
    input  logic [ 7:0] sw,         // -> GPI
    output logic [ 7:0] led         // <- GPO
);
    // APB 버스
    logic        PRESETn;
    logic [31:0] PADDR, PWDATA;
    logic        PENABLE, PWRITE;
    logic [ 3:0] PSTRB;
    logic        PSEL0, PSEL1, PSEL2, PSEL3, PSEL4, PSEL5;
    logic [31:0] PRDATA0, PRDATA1, PRDATA2, PRDATA3, PRDATA4, PRDATA5;
    logic        PREADY0, PREADY1, PREADY2, PREADY3, PREADY4, PREADY5;

    assign PRESETn = rst;           // 시스템 리셋이 active-low 이므로 그대로 사용

    // Requester (bridge + decoder + rsp mux)
    apb_requester U_APB_REQUESTER (
        .PCLK   (clk),
        .PRESETn(PRESETn),
        // cpu
        .Addr   (cpu_addr),
        .wData  (cpu_wdata),
        .wStrb  (cpu_wstrb),
        .wReq   (cpu_wreq),
        .rReq   (cpu_rreq),
        .PREADY (cpu_ready),
        .rData  (cpu_rdata),
        // apb
        .PEnable(PENABLE),
        .PWRITE (PWRITE),
        .PAddr  (PADDR),
        .PWdata (PWDATA),
        .PSTRB  (PSTRB),
        .PSel0  (PSEL0),
        .PSel1  (PSEL1),
        .PSel2  (PSEL2),
        .PSel3  (PSEL3),
        .PSel4  (PSEL4),
        .PSel5  (PSEL5),
        .PRData0(PRDATA0),
        .PRData1(PRDATA1),
        .PRData2(PRDATA2),
        .PRData3(PRDATA3),
        .PRData4(PRDATA4),
        .PRData5(PRDATA5),
        .PReady0(PREADY0),
        .PReady1(PREADY1),
        .PReady2(PREADY2),
        .PReady3(PREADY3),
        .PReady4(PREADY4),
        .PReady5(PREADY5)
    );

    // PSEL0 : RAM
    apb_ram U_APB_RAM (
        .PCLK   (clk),
        .PSel   (PSEL0),
        .PEnable(PENABLE),
        .PWRITE (PWRITE),
        .PAddr  (PADDR),
        .PWdata (PWDATA),
        .PSTRB  (PSTRB),
        .PRData (PRDATA0),
        .PReady (PREADY0)
    );

    // PSEL1 : GPO
    apb_completer_gpo U_APB_COMPLETER_GPO (
        .PCLK   (clk),
        .PRESETn(PRESETn),
        .PSel   (PSEL1),
        .PEnable(PENABLE),
        .PWRITE (PWRITE),
        .PAddr  (PADDR),
        .PWdata (PWDATA),
        .gpo_out(led),
        .PRData (PRDATA1),
        .PReady (PREADY1)
    );

    // PSEL2 : GPI
    apb_completer_gpi U_APB_COMPLETER_GPI (
        .PCLK     (clk),
        .PRESETn  (PRESETn),
        .PSel     (PSEL2),
        .PEnable  (PENABLE),
        .PWRITE   (PWRITE),
        .PAddr    (PADDR),
        .PWdata   (PWDATA),
        .data_8bit(sw),
        .PRData   (PRDATA2),
        .PReady   (PREADY2)
    );
     apb_completer_gpio U_APB_COMPLETER_GPIO(
        .PCLK       (),
        .PRESETn(),
        .PSel(),
        .PEnable(),
        .PWRITE(),   // 1: write
        .PAddr(),
        .PWdata(),
        .data_8bit(),
        .gpio_odr(),
        .gpio_ddr(),
        .PRData(),
        .PReady()
    );

    // PSEL3~5 : GPIO / FND / UART (미구현)
    //  -> 접근해도 버스가 멈추지 않도록 ready = 1, 읽으면 0
    assign PRDATA3 = '0;  assign PREADY3 = 1'b1;
    assign PRDATA4 = '0;  assign PREADY4 = 1'b1;
    assign PRDATA5 = '0;  assign PREADY5 = 1'b1;

endmodule


// apb_ram : RAM completer + data_mem
//  바깥에는 APB 포트만 보이도록 묶음 (GPO, GPI 와 같은 모양)
module apb_ram (
    input  logic        PCLK,
    input  logic        PSel,
    input  logic        PEnable,
    input  logic        PWRITE,
    input  logic [31:0] PAddr,
    input  logic [31:0] PWdata,
    input  logic [ 3:0] PSTRB,
    output logic [31:0] PRData,
    output logic        PReady
);
    logic [31:0] ram_addr, ram_wdata, ram_rdata;
    logic [ 3:0] ram_wstrb;
    logic        ram_ren;

    apb_completer_ram U_APB_COMPLETER_RAM (
        .PSel            (PSel),
        .PEnable         (PEnable),
        .PWRITE          (PWRITE),
        .PAddr           (PAddr),
        .PWdata          (PWdata),
        .PSTRB           (PSTRB),
        .RData_ram       (ram_rdata),
        .wStrb           (ram_wstrb),
        .daddr           (ram_addr),
        .dwdata_processed(ram_wdata),
        .r_en            (ram_ren),
        .PRData          (PRData),
        .PReady          (PReady)
    );

    data_mem U_DATA_MEM (
        .clk             (PCLK),
        .wStrb           (ram_wstrb),
        .daddr           (ram_addr),
        .dwdata_processed(ram_wdata),
        .r_en            (ram_ren),
        .drdata          (ram_rdata)
    );
endmodule