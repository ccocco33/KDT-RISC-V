`timescale 1ns / 1ps

module rv32i_control_unit
    import rv32i_pkg::*;
(
    input  logic       clk,
    input  logic       rst_n,
    input  logic [6:0] opcode,
    input  logic [2:0] funct3,
    input  logic [6:0] funct7,
    output logic       pc_en,
    output logic       rf_we,
    output logic       branch,
    output logic       jal,
    output logic       jalr,
    output logic       alusrc,
    output logic [3:0] alu_control,
    output logic [2:0] wbsrc,
    output logic [2:0] itype,
    // output logic       // // dwe
    // APB BUS SIGNAL
    input  logic       READY,
    output logic       wreq,
    output logic       rreq
);

    state_e c_state, n_state;

`ifdef SIGNAL_DEBUG
    opcode_e opcode_dbg;
    rtype_e  rtype_dbg;
    stype_e  stype_dbg;
    iltype_e iltype_dbg;
    btype_e  btype_dbg;
    state_e  state_dbg;

    assign opcode_dbg = opcode_e'(opcode);
    assign rtype_dbg  = rtype_e'(alu_control);
    assign stype_dbg  = stype_e'(funct3);
    assign iltype_dbg = iltype_e'(funct3);
    assign btype_dbg  = btype_e'(funct3);
    assign state_dbg  = c_state;
`endif

    always_ff @(posedge clk, negedge rst_n) begin
        if (!rst_n) c_state <= FETCH;
        else     c_state <= n_state;
    end

    always_comb begin
        n_state = c_state;
        case (c_state)
            FETCH:   n_state = DECODE;
            DECODE:  n_state = EXECUTE;
            EXECUTE: begin
                case (opcode)
                    OP_STYPE, OP_ILTYPE: n_state = MEM;
                    default:             n_state = FETCH;
                endcase
            end
            MEM: begin
                if(READY) begin
                    case (opcode)
                        OP_ILTYPE: n_state = WB;
                        default:   n_state = FETCH;
                    endcase
                end
            end
            WB:      n_state = FETCH;
            default: n_state = FETCH;
        endcase
    end

    always_comb begin
        pc_en       = 1'b0;
        rf_we       = 1'b0;
        alusrc      = 1'b0;
        branch      = 1'b0;
        jal         = 1'b0;
        jalr        = 1'b0;
        alu_control = 4'b0_000;
        wbsrc       = 3'b000;
        itype       = 3'b000;
        // // dwe         = 1'b0;
        wreq        = 1'b0;
        rreq        = 1'b0;

        case (c_state)
            FETCH: begin
                pc_en   = 1'b1;
                rf_we   = 1'b0;
                branch  = 1'b0;
                jal     = 1'b0;
                jalr    = 1'b0;
                // dwe     = 1'b0;
            end

            DECODE: begin
                pc_en   = 1'b0;
                rf_we   = 1'b0;
                branch  = 1'b0;
                jal     = 1'b0;
                jalr    = 1'b0;
                // dwe     = 1'b0;

            end

            EXECUTE: begin
                case (opcode)
                    OP_RTYPE: begin
                        rf_we       = 1'b1;
                        alusrc      = 1'b0;
                        branch      = 1'b0;
                        jal         = 1'b0;
                        jalr        = 1'b0;
                        alu_control = {funct7[5], funct3};
                        wbsrc       = 3'b000;
                        itype       = 3'b000;
                        // dwe         = 1'b0;
                    end

                    OP_STYPE: begin
                        rf_we       = 1'b0;
                        alusrc      = 1'b1;
                        branch      = 1'b0;
                        jal         = 1'b0;
                        jalr        = 1'b0;
                        alu_control = ADD;
                        wbsrc       = 3'b000;
                        itype       = funct3;
                        // dwe         = 1'b0;
                    end

                    OP_ILTYPE: begin
                        rf_we       = 1'b0;
                        alusrc      = 1'b1;
                        branch      = 1'b0;
                        jal         = 1'b0;
                        jalr        = 1'b0;
                        alu_control = ADD;
                        wbsrc       = 3'b000;
                        itype       = funct3;
                        // dwe         = 1'b0;
                    end

                    OP_ITYPE: begin
                        rf_we       = 1'b1;
                        alusrc      = 1'b1;
                        branch      = 1'b0;
                        jal         = 1'b0;
                        jalr        = 1'b0;
                        if (funct3 != 3'b101) alu_control = {1'b0, funct3};
                        else                  alu_control = {funct7[5], funct3};
                        wbsrc       = 3'b000;
                        itype       = 3'b000;
                        // dwe         = 1'b0;
                    end

                    OP_BTYPE: begin
                        rf_we       = 1'b0;
                        alusrc      = 1'b0;
                        branch      = 1'b1;
                        jal         = 1'b0;
                        jalr        = 1'b0;
                        alu_control = {1'b0, funct3};
                        wbsrc       = 3'b000;
                        itype       = 3'b000;
                        // dwe         = 1'b0;
                    end

                    OP_ULTYPE, OP_UATYPE: begin
                        rf_we       = 1'b1;
                        alusrc      = 1'b0;
                        branch      = 1'b0;
                        jal         = 1'b0;
                        jalr        = 1'b0;
                        alu_control = ADD;
                        if (opcode == OP_ULTYPE) wbsrc = 3'b010;
                        else                     wbsrc = 3'b011;
                        itype       = 3'b000;
                        // dwe         = 1'b0;
                    end

                    OP_JTYPE, OP_JLTYPE: begin
                        rf_we       = 1'b1;
                        alusrc      = 1'b0;
                        branch      = 1'b0;
                        jal         = 1'b1;
                        if (opcode == OP_JLTYPE) jalr = 1'b1;
                        else                     jalr = 1'b0;
                        alu_control = ADD;
                        wbsrc       = 3'b100;
                        itype       = 3'b000;
                        // dwe         = 1'b0;
                    end

                    default: ;
                endcase
            end

           MEM: begin
                itype = funct3;
                if (!READY) begin
                    case (opcode)
                        OP_STYPE:  wreq = 1'b1;
                        OP_ILTYPE: rreq = 1'b1;
                        default: ;
                    endcase
                end
            end

            WB: begin
                rf_we       = 1'b1;
                wbsrc       = 3'b001;
                itype       = funct3;
            end

            default: ;
        endcase
    end

endmodule
