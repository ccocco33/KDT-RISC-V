`timescale 1ns / 1ps

module apb_gpo (
    // APB COMPLETER
    input  logic        PCLK,
    input  logic        PRESETn,
    input  logic [31:0] PADDR,     // from requester
    input  logic        PSEL,      // from requester
    input  logic        PENABLE,   //
    input  logic        PWRITE,    //
    input  logic [31:0] PWDATA,    //
    output logic        PREADY,    //
    output logic [31:0] PRDATA,
    // GPO output port to TOP
    output logic [ 7:0] GPO
);

    logic [7:0] DDR;
    logic [7:0] ODR;

    // response
    assign PREADY = PENABLE & PSEL;
    assign PRDATA = (PADDR[7:0] == 8'h00) ? {24'h00_0000, DDR} :
                    (PADDR[7:0] == 8'h04) ? {24'h00_0000, ODR} : 32'h0000_0000;

    // GPO output control
    genvar i;
    generate
        for (i = 0; i < 8; i = i + 1) begin : g_gpo
            assign GPO[i] = (DDR[i]) ? ODR[i] : 1'bz;
        end
    endgenerate

    // write SL
    always_ff @(posedge PCLK) begin
        if (!PRESETn) begin                        // ★ 수정: PRESETn → !PRESETn
            DDR <= 8'd0;
            ODR <= 8'd0;
        end else begin
            if (PREADY & PWRITE) begin             // ★ 수정: READY → PREADY
                case (PADDR[7:0])
                    8'h00: DDR <= PWDATA[7:0];     // offset addr : 0x00
                    8'h04: ODR <= PWDATA[7:0];     // offset addr : 0x04
                    default: ;
                endcase
            end
        end
    end

endmodule

module apb_gpi (
    // APB COMPLETER
    input  logic        PCLK,
    input  logic        PRESETn,
    input  logic [31:0] PADDR,     // from requester
    input  logic        PSEL,      // from requester
    input  logic        PENABLE,   //
    input  logic        PWRITE,    //
    input  logic [31:0] PWDATA,    //
    output logic        PREADY,    //
    output logic [31:0] PRDATA,
    // GPI input port from TOP
    input  logic [ 7:0] GPI
);

    logic [7:0] DDR;
    logic [7:0] IDR;
    logic [7:0] gpi_in;
    logic [7:0] gpi_sync_ff0;

    // response
    assign PREADY = PENABLE & PSEL;
    assign PRDATA = (PADDR[7:0] == 8'h00) ? {24'h00_0000, DDR} :
                    (PADDR[7:0] == 8'h04) ? {24'h00_0000, IDR} : 32'h0000_0000;

    // GPI input control
    genvar i;
    generate
        for (i = 0; i < 8; i = i + 1) begin : g_gpi
            assign gpi_in[i] = (DDR[i]) ? GPI[i] : 1'b0;
        end
    endgenerate

    // input synchronizer
    always_ff @(posedge PCLK) begin
        if (!PRESETn) begin
            IDR          <= 8'h00;
            gpi_sync_ff0 <= 8'h00;
        end else begin
            gpi_sync_ff0 <= gpi_in;        // 1st FF
            IDR          <= gpi_sync_ff0;  // 2nd FF
        end
    end

    // write SL
    always_ff @(posedge PCLK) begin
        if (!PRESETn) begin
            DDR <= 8'd0;
        end else begin
            if (PREADY & PWRITE) begin
                case (PADDR[7:0])
                    8'h00: DDR <= PWDATA[7:0];     // offset addr : 0x00
                    default: ;                     // 0x04 (IDR) : read only
                endcase
            end
        end
    end
endmodule
