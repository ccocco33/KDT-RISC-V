`timescale 1ns / 1ps

module data_mem #(parameter DEPTH = 256)(
    input         clk,
    input         dwe,
    input  [ 2:0] itype,
    input  [31:0] daddr,
    input  [31:0] dwdata,
    output [31:0] drdata
);
    logic [7:0] data_ram[0:(DEPTH-1)];
    always_ff @(posedge clk) begin
        if (dwe) begin
            case (itype)
                3'b000: begin //SB
                data_ram[daddr] <= dwdata[7:0];
            end
                3'b001: begin //SH
                data_ram[daddr] <= dwdata[7:0];
                data_ram[daddr+1] <= dwdata[15:8];
            end
            3'b010: begin //SW
            data_ram[daddr] <= dwdata[7:0];
            data_ram[daddr+1] <= dwdata[15:8];
            data_ram[daddr+2] <= dwdata[23:16];
            data_ram[daddr+3] <= dwdata[31:24];
        end
    endcase
    
end
end
//vivado 를 위한 출력, 없으면 문제됨
assign drdata = {data_ram[daddr+3],data_ram[daddr+2],data_ram[daddr+1],data_ram[daddr]};
endmodule
