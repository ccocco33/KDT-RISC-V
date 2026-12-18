`timescale 1ns / 1ps

module apb_completer (
    input logic        PSel,
    input logic        PEnable,
    input logic        PWRITE,   // 1: write
    input logic [31:0] PAddr,
    input logic [31:0] PWdata,
    input logic [ 3:0] PSTRB,    // read일 땐 0, byte write enable

    // from ram
    input logic [31:0] RData_ram,

    // to ram
    output logic [3:0] wStrb,
    output logic [31:0] daddr,
    output logic [31:0] dwdata_processed,
    output logic r_en,

    //to requster
    output logic [31:0] PRData,
    output logic        PReady
);
    always_comb begin
        PRData = '0;
        PReady = '0;
        wStrb = '0;
        dwdata_processed = 0;
        daddr = {10'd0, PAddr[23:2]};
        r_en = 0;
        if (PSel) begin  //read, write 가능한 조건
            if (PEnable) begin
                if (PWRITE) begin  // write
                    wStrb = PSTRB;
                    dwdata_processed = PWdata;
                    PReady = 1;
                end else begin  // read
                    PRData = RData_ram;
                    PReady = 1;
                end
            end else begin
                if (!PWRITE) r_en = 1;
            end
        end
    end
endmodule
