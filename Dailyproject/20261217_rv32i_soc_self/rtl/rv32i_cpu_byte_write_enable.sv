module byte_write_enable (
    input  logic        dwe,
    input  logic [ 1:0] daddr_2bit,
    input  logic [ 2:0] funct3,
    input  logic [31:0] dwdata,
    output logic [31:0] dwdata_processed,
    output logic [ 3:0] byte_we
);
    logic [3:0] mask;
    logic       misaligned;

    always_comb begin
        mask             = 4'b1111;
        dwdata_processed = dwdata;
        case (funct3[1:0])
            2'b00: begin
                mask             = 4'b0001;
                dwdata_processed = {4{dwdata[7:0]}};
            end
            2'b01: begin
                mask             = 4'b0011;
                dwdata_processed = {2{dwdata[15:0]}};
            end
            default: ;
        endcase
    end
    // 정렬 검사
    assign misaligned = (funct3[0] & daddr_2bit[0]) | (funct3[1] & |daddr_2bit);
    // 시프트
    assign byte_we = (dwe & ~misaligned) ? (mask << daddr_2bit) : 4'b0000;
endmodule
