`timescale 1ns / 1ps

module data_mem #(
    parameter DEPTH = 64
) (
    input  logic        clk,
    input  logic [ 3:0] wStrb,             // byte write enable
    input  logic [31:0] daddr,
    input  logic [31:0] dwdata_processed,
    input  logic        r_en,
    output logic [31:0] drdata
);
    logic [31:0] data_ram[0:(DEPTH-1)];

    always_ff @(posedge clk) begin
        if (wStrb[0]) begin
            data_ram[daddr][7:0] <= dwdata_processed[7:0];
        end
        if (wStrb[1]) begin
            data_ram[daddr][15:8] <= dwdata_processed[15:8];
        end
        if (wStrb[2]) begin
            data_ram[daddr][23:16] <= dwdata_processed[23:16];
        end
        if (wStrb[3]) begin
            data_ram[daddr][31:24] <= dwdata_processed[31:24];
        end
        if (r_en) drdata <= data_ram[daddr];
    end
endmodule
