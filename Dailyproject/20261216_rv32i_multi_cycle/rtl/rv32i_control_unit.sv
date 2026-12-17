`timescale 1ns / 1ps

module rv32i_control_unit
    import rv32i_pkg::*;
(
    input  logic       clk,
    input  logic       rst,
    input  logic [6:0] opcode,
    input  logic [2:0] funct3,
    input  logic [6:0] funct7,
    output logic       rf_we,        // register file write enable
    output logic       alusrc,       // control to alu source2 mux
    output logic [3:0] alu_control,  // alu control
    output logic [2:0] wbsrc,
    output logic [2:0] itype,        // data memory command for Stype, Ltype
    output logic       dwe,          // data memory write enable
    output logic       branch,
    output logic       jal,
    output logic       jalr,
    output logic       pc_en
);

`ifdef SIGNAL_DEBUG
    opcode_e opcode_dbg;
    rtype_e  rtype_dbg;
    stype_e  stype_dbg;
    iltype_e iltype_dbg;
    btype_e  btype_dbg;
    assign opcode_dbg = opcode_e'(opcode);
    assign rtype_dbg  = rtype_e'(alu_control);
    assign stype_dbg  = stype_e'(funct3);
    assign iltype_dbg = iltype_e'(funct3);
    assign btype_dbg  = btype_e'(funct3);
`endif

    // typedef enum logic [2:0] {
    //     FETCH = 3'd0,
    //     DECODE = 3'd1,
    //     EXECUTE = 3'd2,
    //     MEM = 3'd3,
    //     WB = 3'd4
    // } state;
    state_e n_state, c_state;
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            c_state <= FETCH;
        end else begin
            c_state <= n_state;
        end
    end
    always_comb begin
        n_state     = c_state;
        pc_en       = 0;
        rf_we       = 1'b0;
        alusrc      = 1'b0;
        alu_control = 4'b0_000;  // default : funct7[5], funct3 : ADD
        wbsrc       = 3'b0;
        itype       = 3'b000;
        dwe         = 1'b0;
        branch      = 1'b0;
        jal         = 0;
        jalr        = 0;

        case (c_state)
            FETCH: begin
                pc_en   = 1;
                n_state = DECODE;
            end
            DECODE: n_state = EXECUTE;
            EXECUTE: begin
                case (opcode)
                    OP_RTYPE: begin  // R-type
                        rf_we       = 1'b1;
                        alu_control = {funct7[5], funct3};
                        n_state     = FETCH;
                    end
                    OP_STYPE: begin  // S-type
                        alusrc      = 1'b1;
                        alu_control = ADD;
                        n_state     = MEM;
                    end
                    OP_ILTYPE: begin  // IL-type
                        alusrc      = 1'b1;
                        alu_control = ADD;
                        n_state     = MEM;
                    end
                    OP_ITYPE: begin  // I-type
                        rf_we  = 1'b1;
                        alusrc = 1'b1;  // select imm ext
                        if (funct3 != 3'b101) alu_control = {1'b0, funct3};
                        else alu_control = {funct7[5], funct3};  // SRA
                        itype   = funct3;  // i type
                        n_state = FETCH;
                    end
                    OP_BTYPE: begin
                        branch = 1;
                        alu_control = {1'b0, funct3};
                        n_state = FETCH;
                    end
                    OP_ULTYPE: begin
                        rf_we   = 1'b1;
                        wbsrc   = 3'b010;
                        n_state = FETCH;
                    end
                    OP_UATYPE: begin
                        wbsrc   = 3'b011;
                        rf_we   = 1'b1;
                        n_state = FETCH;
                    end
                    OP_JLTYPE, OP_JTYPE: begin
                        rf_we = 1;
                        jal   = 1;
                        if (opcode == OP_JLTYPE) jalr = 1;
                        alu_control = ADD;
                        wbsrc = 3'b100;
                        n_state = FETCH;
                    end

                endcase
            end
            MEM: begin
                case (opcode)
                    OP_STYPE: begin
                        dwe = 1;
                        itype = funct3;
                        n_state = FETCH;
                    end
                    OP_ILTYPE: begin
                        itype   = funct3;
                        n_state = WB;
                    end
                endcase
            end
            WB: begin
                case (opcode)
                    OP_ILTYPE: begin
                        wbsrc   = 3'b001;
                        rf_we   = 1;
                        n_state = FETCH;
                    end
                endcase
            end
        endcase
    end

    // always_comb begin
    //     rf_we       = 1'b0;
    //     alusrc      = 1'b0;
    //     alu_control = 4'b0_000;  // default : funct7[5], funct3 : ADD
    //     wbsrc       = 2'b0;
    //     itype       = 3'b000;
    //     dwe         = 1'b0;
    //     branch      = 1'b0;
    //     jal         = 0;
    //     jalr        = 0;

    //     case (opcode)
    //         OP_RTYPE: begin  // R-type
    //             rf_we       = 1'b1;
    //             alu_control = {funct7[5], funct3};
    //         end

    //         OP_STYPE: begin  // S-type

    //             alusrc      = 1'b1;
    //             alu_control = ADD;
    //             itype       = funct3;  // SB, SH, SW
    //             dwe         = 1'b1;  // store type
    //         end
    //         OP_ILTYPE: begin  // IL-type
    //             rf_we       = 1'b1;
    //             alusrc      = 1'b1;
    //             alu_control = ADD;
    //             wbsrc       = 3'b001;
    //             itype       = funct3;  // LB, LBU, LH, LHU, LW
    //         end
    //         OP_ITYPE: begin  // I-type
    //             rf_we  = 1'b1;
    //             alusrc = 1'b1;  // select imm ext
    //             if (funct3 != 3'b101) alu_control = {1'b0, funct3};
    //             else alu_control = {funct7[5], funct3};  // SRA
    //             itype = funct3;  // i type
    //         end
    //         OP_BTYPE: begin
    //             branch = 1;
    //             alu_control = {1'b0, funct3};
    //         end
    //         OP_ULTYPE: begin
    //             rf_we = 1'b1;
    //             wbsrc = 3'b010;
    //         end
    //         OP_UATYPE: begin
    //             wbsrc = 3'b011;
    //             rf_we = 1'b1;
    //         end
    //         OP_JLTYPE, OP_JTYPE: begin
    //             rf_we = 1;
    //             jal   = 1;
    //             if (opcode == OP_JLTYPE) jalr = 1;
    //             alu_control = ADD;
    //             wbsrc = 3'b100;
    //         end
    //     endcase
    // end
endmodule
