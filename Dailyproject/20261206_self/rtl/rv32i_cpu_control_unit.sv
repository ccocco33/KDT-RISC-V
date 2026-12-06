`timescale 1ns / 1ps

module rv32i_control_unit
    import rv32i_pkg::*;
(
    input  logic [6:0] opcode,
    input  logic [2:0] funct3,
    input  logic [6:0] funct7,
    output logic       rf_we,        //register file write enable
    output logic       alusrc,       // control alu source mux in 1 or RD2
    output logic [3:0] alu_control,  // alu control
    // output logic [2:0] itype,
    output logic       dwe           //data memory write enable
);
`ifdef SIM_DEBUG
    opcode_e opcode_dbg;
    assign opcode_dbg = opcode_e'(opcode);

    instr_rtype_e rtype_dbg;
    assign rtype_dbg = instr_rtype_e'(alu_control);

    instr_stype_e stype_dbg;
    assign stype_dbg = instr_stype_e'(funct3);
`endif
    always_comb begin
        rf_we       = 1'b0;
        alusrc      = 1'b0;
        // alu_control = 10'b000_000_0000; // default : ADD
        alu_control = 4'b0_000;  // default : ADD
        // itype       = 3'b000;
        dwe         = 1'b0;
        case (opcode)
            OP_RTYPE: begin
                rf_we       = 1'b1;
                alusrc      = 1'b0;
                alu_control = {funct7[5], funct3};
                // itype       = 3'b000;
                dwe         = 1'b0;
            end
            OP_STYPE: begin
                rf_we       = 1'b0;
                alusrc      = 1'b1;
                alu_control = ADD;
                // itype       = funct3;
                dwe         = 1'b1;
            end
        endcase
    end
endmodule

module byte_write_enable (
    input  logic        dwe,
    input  logic [ 1:0] daddr_2bit,
    input  logic [ 2:0] funct3,
    input  logic [31:0] dwdata,
    output logic [31:0] dwdata_processed,
    output logic [ 3:0] byte_we
);

    always_comb begin
        byte_we = 4'b0000;
        dwdata_processed = dwdata;
        if (dwe)
            case (funct3)
                3'b000: begin
                    dwdata_processed = {4{dwdata[7:0]}};
                    case (daddr_2bit)
                        2'd0: byte_we = 4'b0001;
                        2'd1: byte_we = 4'b0010;
                        2'd2: byte_we = 4'b0100;
                        2'd3: byte_we = 4'b1000;
                    endcase

                end
                3'b001: begin
                    dwdata_processed = {2{dwdata[15:0]}};
                    case (daddr_2bit)
                        2'd0: byte_we = 4'b0011;
                        2'd2: byte_we = 4'b1100;

                    endcase
                end
                3'b010: begin
                    if (daddr_2bit == 0) byte_we = 4'b1111;

                end
            endcase

    end
endmodule
