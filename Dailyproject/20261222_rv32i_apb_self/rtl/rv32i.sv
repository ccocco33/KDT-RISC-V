`timescale 1ns / 1ps

module rv32i_soc (
    input  logic       clk,
    input  logic       rst,       // active-low reset (0 = 리셋)
    input  logic [7:0] sw,        // 보드 스위치  -> GPI
    output logic [7:0] led        // 보드 LED     <- GPO
);
    // CPU <-> 명령어 ROM
    logic [31:0] instr, instr_addr;

    // CPU <-> apb_peripherals
    logic [31:0] cpu_addr;        // 바이트 주소
    logic [31:0] cpu_wdata;       // sb/sh 정렬된 쓰기 데이터
    logic [ 3:0] cpu_wstrb;       // 바이트 쓰기 enable
    logic        cpu_wreq, cpu_rreq;
    logic        cpu_ready;       // 전송 완료
    logic [31:0] cpu_rdata;       // 읽은 데이터 (cpu_ready 일 때 유효)
    logic rst_n;
    assign rst_n = ~rst;

    // CPU
    rv32i_cpu U_RV32I_CPU (
        .clk             (clk),
        .rst             (rst_n),
        .instr           (instr),
        .instr_addr      (instr_addr),
        .daddr           (cpu_addr),
        .dwdata_processed(cpu_wdata),
        .byte_we         (cpu_wstrb),
        .wReq            (cpu_wreq),
        .rReq            (cpu_rreq),
        .READY           (cpu_ready),
        .drdata          (cpu_rdata)
    );

    // 명령어 ROM
    instruction_memory U_INSTR_ROM (
        .clk       (clk),
        .rst       (rst_n),
        .instr_addr(instr_addr),
        .instr     (instr)
    );

    // APB 주변장치 (requester + RAM + GPO + GPI ...)
    apb_peripherals U_APB_PERIPHERALS (
        .clk      (clk),
        .rst      (rst_n),
        .cpu_addr (cpu_addr),
        .cpu_wdata(cpu_wdata),
        .cpu_wstrb(cpu_wstrb),
        .cpu_wreq (cpu_wreq),
        .cpu_rreq (cpu_rreq),
        .cpu_ready(cpu_ready),
        .cpu_rdata(cpu_rdata),
        .sw       (sw),
        .led      (led)
    );

endmodule