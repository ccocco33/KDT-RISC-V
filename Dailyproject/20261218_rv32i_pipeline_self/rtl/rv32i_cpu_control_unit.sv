`timescale 1ns / 1ps

module rv32i_control_unit
    import rv32i_pkg::*;
(
    input  logic       clk,
    input  logic       rst,
    input  logic [6:0] opcode,
    input  logic [2:0] funct3,
    input  logic [6:0] funct7,
    output logic       rf_we,            // register file write enable
    output logic       alusrc,           // 0: RD2, 1: imm
    output logic [3:0] alu_control,      // {funct7[5], funct3}
    output logic       dwe,              // data memory write enable
    // output logic [2:0] regsrc,           // write-back source select
    output logic       branch,
    output logic       jal,
    output logic       jalr,
    output logic       pc_en,            // pc register enable
    output logic       instr_en,
    output logic [1:0] mux_4x1_control,
    output logic       mux_2x1_control

);

`ifdef SIM_DEBUG
    opcode_e          opcode_dbg;
    instr_rtype_e     rtype_dbg;
    instr_stype_e     stype_dbg;
    instr_iltype_e    iltype_dbg;
    instr_itype_e     itype_dbg;
    instr_btype_e     btype_dbg;
    // regsrc_e       regsrc_dbg;
    mux_4x1_control_e mux_4x1_control_dbg;
    mux_2x1_control_e mux_2x1_control_dbg;
    assign opcode_dbg = opcode_e'(opcode);
    assign rtype_dbg = instr_rtype_e'(alu_control);
    assign stype_dbg = instr_stype_e'(funct3);
    assign iltype_dbg = instr_iltype_e'(funct3);
    assign itype_dbg = instr_itype_e'(funct3);
    assign btype_dbg = instr_btype_e'(funct3);
    assign mux_4x1_control_dbg = mux_4x1_control_e'(mux_4x1_control);
    assign mux_2x1_control_dbg = mux_2x1_control_e'(mux_2x1_control);
    // assign regsrc_dbg = regsrc_e'(regsrc);
`endif

    always_comb begin
        rom_en          = 0;
        alusrc          = 1'b0;
        alu_control     = ADD;
        mux_4x1_control = WB_ALU;
        mux_2x1_control = WB_MUX_4X1_RESULT;
        branch          = 1'b0;
        jal             = 1'b0;
        jalr            = 1'b0;

        case (opcode)
            OP_RTYPE: begin
                rom_en      = 1;
                rf_we       = 1'b1;
                alu_control = {funct7[5], funct3};
                pc_en       = 1'b1;
            end
            OP_STYPE: begin
                rom_en      = 1;
                alusrc      = 1'b1;
                alu_control = ADD;
                dwe         = 1'b1;
            end
            OP_ITYPE: begin
                rom_en = 1;
                rf_we  = 1'b1;
                alusrc = 1'b1;
                pc_en  = 1'b1;
                case (funct3)
                    ADDI:      alu_control = ADD;
                    SLTI:      alu_control = SLT;
                    SLTIU:     alu_control = SLTU;
                    XORI:      alu_control = XOR;
                    ORI:       alu_control = OR;
                    ANDI:      alu_control = AND;
                    SLLI:      alu_control = SLL;
                    SRLI_SRAI: alu_control = funct7[5] ? SRA : SRL;
                endcase
            end
            OP_ILTYPE: begin
                rom_en          = 1;
                rf_we           = 1'b1;
                alusrc          = 1'b1;
                alu_control     = ADD;
                mux_4x1_control = WB_MEM;
            end
            OP_BTYPE: begin
                rom_en = 1;
                case (funct3)
                    BEQ, BNE, BLT, BGE, BLTU, BGEU: branch = 1'b1;
                endcase
            end
            OP_JTYPE: begin
                rom_en  = 1;
                rf_we  = 1'b1;
                mux_4x1_control = WB_PC4;
                jal    = 1'd1;
            end
            OP_JLTYPE: begin
                rom_en = 1;
                rf_we = 1'b1;
                pc_en = 1'b1;
                mux_4x1_control = WB_PC4;
                jalr = 1;
            end
            OP_UTYPE_LUI: begin
                rom_en = 1;
                rf_we = 1'b1;
                pc_en = 1'b1;
                pc_en = 1'b1;
                mux_2x1_control = WB_IMM;
            end
            OP_UTYPE_AUIPC: begin
                rom_en = 1;
                rf_we = 1'b1;
                pc_en = 1'b1;
                mux_4x1_control = WB_PCIMM;
            end
            // default: ;
        endcase
    end

endmodule

