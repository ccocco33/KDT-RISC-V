`timescale 1ns / 1ps

module data_mem #(
    parameter DEPTH = 64
) (
    input         clk,
    input  [ 3:0] byte_we,
    // input  [ 2:0] itype,
    input  [31:0] daddr,
    input  [31:0] dwdata_processed,
    output [31:0] drdata
);
    logic [31:0] data_ram[0:(DEPTH-1)];

    always_ff @(posedge clk) begin
        if (byte_we[0]) begin
            data_ram[daddr][7:0] <= dwdata_processed[7:0];
        end

        if (byte_we[1]) begin
            data_ram[daddr][15:8] <= dwdata_processed[15:8];
        end

        if (byte_we[2]) begin
            data_ram[daddr][23:16] <= dwdata_processed[23:16];
        end

        if (byte_we[3]) begin
            data_ram[daddr][31:24] <= dwdata_processed[31:24];
        end

    end
    //vivado 를 위한 출력, 없으면 문제됨
    assign drdata = {
        data_ram[daddr+3], data_ram[daddr+2], data_ram[daddr+1], data_ram[daddr]
    };
endmodule
