`timescale 1ns / 1ps

module rv32i_control_unit
    import rv32i_pkg::*;
(
    input logic [6:0] opcode,
    input logic [2:0] funct3,
    input logic [6:0] funct7,
    output logic rf_we,  //register file write enable
    output logic alusrc,  // control alu source mux in 1 or RD2
    output logic [3:0] alu_control,  // alu control
    // output logic [2:0] itype,
    output logic dwe,  //data memory write enable
    output logic [2:0] regsrc, //reg에 저장할 데이터 , 0: alu결과 | 1: data memory
    output logic branch,
    output logic jal,
    output logic jalr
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
        regsrc      = 0;
        branch      = 0;
        jal         = 1'd0;
        jalr        = 0;
        case (opcode)
            OP_RTYPE: begin
                rf_we       = 1'b1;
                alusrc      = 1'b0;
                alu_control = {funct7[5], funct3};
                // itype       = 3'b000;
                dwe         = 1'b0;
                regsrc      = 0;
            end
            OP_STYPE: begin
                rf_we       = 1'b0;
                alusrc      = 1'b1;
                alu_control = ADD;
                // itype       = funct3;
                dwe         = 1'b1;
                regsrc      = 0;
            end
            OP_ITYPE: begin
                rf_we  = 1'b1;
                alusrc = 1'b1;
                // alu_control = ADD;
                // itype       = funct3;
                dwe    = 1'b0;
                regsrc = 0;
                case (funct3)
                    3'b000: alu_control = ADD;
                    3'b010: alu_control = SLT;
                    3'b011: alu_control = SLTU;
                    3'b100: alu_control = XOR;
                    3'b110: alu_control = OR;
                    3'b111: alu_control = AND;
                    3'b001: alu_control = SLL;
                    3'b101: alu_control = funct7[5] ? SRA : SRL;
                endcase
            end
            OP_ILTYPE: begin
                rf_we       = 1'b1;
                alusrc      = 1'b1;
                alu_control = ADD;
                dwe         = 1'b0;
                regsrc      = 3'b001;
            end
            OP_BTYPE: begin
                rf_we  = 1'b0;
                alusrc = 1'b0;
                // alu_control = ;
                dwe    = 1'b0;
                regsrc = 0;
                branch = 1;
                case (funct3)
                    3'b000, 3'b001: alu_control = SUB;
                    3'b100, 3'b101: alu_control = SLT;
                    3'b110, 3'b111: alu_control = SLTU;

                endcase
            end
            OP_JTYPE: begin
                rf_we  = 1'b1;
                regsrc = 3'b010;
                jal    = 1'd1;
            end
            OP_JLTYPE: begin
                rf_we  = 1'b1;
                regsrc = 3'b010;
                jalr   = 1;

            end
            OP_UTYPE_LUI: begin
                rf_we  = 1'b1;
                regsrc = 3'b100;
            end
            OP_UTYPE_AUIPC: begin
                rf_we  = 1'b1;
                regsrc = 3'b011;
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
