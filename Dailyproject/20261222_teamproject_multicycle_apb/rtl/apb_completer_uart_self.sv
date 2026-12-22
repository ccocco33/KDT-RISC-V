`timescale 1ns / 1ps
module apb_completer_uart_self(
    input  logic        PCLK,
    input  logic        PRESETn,
    input  logic [31:0] PADDR,     // from requester
    input  logic        PSEL,      // from requester
    input  logic        PENABLE,   //
    input  logic        PWRITE,    //
    input  logic [31:0] PWDATA,    //

    //from fifo
    input logic fifo_tx_empty,
    input logic fifo_tx_full,
    input logic fifo_rx_empty,
    input logic fifo_rx_full,
    input logic [7:0] fifo_rx_pop_data,

    //to fifo
    output logic fifo_tx_push,
    output logic [7:0]fifo_tx_push_data,
    output logic fifo_rx_pop,
    
    //to requester
    output logic        PREADY,
    output logic [31:0] PRDATA
    );
    assign PREADY = PSEL & PENABLE;

    always_comb begin
        PRDATA = '0;
        fifo_tx_push=0;
        fifo_tx_push_data='0;
        fifo_rx_pop=0;
        if(PSEL& PENABLE)begin
        case(PADDR[3:0])
            4'b0000:begin // fifo status
            if(!PWRITE)begin
            PRDATA = {28'd0,fifo_tx_empty,fifo_tx_full,fifo_rx_empty,fifo_rx_full};
        end
            end
            4'b0100:begin // fifo tx push
            if(PWRITE)begin
                //full 이면 무시할지 안할지 설정할 코드 추가하고싶으면 하기
            fifo_tx_push =1;
            fifo_tx_push_data = PWDATA[7:0];
            end
        end
            4'b1000:begin // fifo rx pop
            if(!PWRITE)begin
                // empty이면 무시할지 안할지 설정할 코드 추가하고싶으면 하기
            PRDATA = {24'd0,fifo_rx_pop_data};
            fifo_rx_pop=1;
            end
        end
        endcase
    end
    
    end
endmodule
