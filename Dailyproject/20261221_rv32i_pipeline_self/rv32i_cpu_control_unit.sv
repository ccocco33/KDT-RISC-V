`timescale 1ns / 1ps

module rv32i_decode_unit
    import rv32i_pkg::*;
(
    input  logic            clk,
    input  logic            rst,
    input  logic      [6:0] opcode,
    input  logic      [2:0] funct3,
    input  logic      [6:0] funct7,
    input  logic      [4:0] WA,
    // output logic       rf_we,            // register file write enable
    // output logic       alusrc,           // 0: RD2, 1: imm
    // output logic [3:0] alu_control,      // {funct7[5], funct3}
    // output logic       dwe,              // data memory write enable
    // // output logic [2:0] regsrc,           // write-back source select
    // output logic       branch,
    // output logic       jal,
    // output logic       jalr,
    output logic            instr_en,
    // output logic [1:0] mux_4x1_control,
    // output logic       mux_2x1_control,
    output ex_ctrl_t        ex_ctrl_ID,
    output mem_ctrl_t       mem_ctrl_ID,
    output wb_ctrl_t        wb_ctrl_ID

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
    assign rtype_dbg = instr_rtype_e'(ex_ctrl_ID.alu_control);
    assign stype_dbg = instr_stype_e'(funct3);
    assign iltype_dbg = instr_iltype_e'(funct3);
    assign itype_dbg = instr_itype_e'(funct3);
    assign btype_dbg = instr_btype_e'(funct3);
    assign mux_4x1_control_dbg = mux_4x1_control_e'(ex_ctrl_ID.mux_4x1_control);
    assign mux_2x1_control_dbg = mux_2x1_control_e'(mem_ctrl_ID.mux_2x1_control);
    // assign regsrc_dbg = regsrc_e'(regsrc);
`endif

    always_comb begin
        ex_ctrl_ID         = '0;
        mem_ctrl_ID        = '0;
        wb_ctrl_ID         = '0;
        instr_en        = 0;
        wb_ctrl_ID.WA      = WA;
        mem_ctrl_ID.funct3 = funct3;

        // alusrc          = 1'b0;
        // alu_control     = ADD;
        // mux_4x1_control = WB_ALU;
        // mux_2x1_control = WB_MUX_4X1_RESULT;
        // branch          = 1'b0;
        // jal             = 1'b0;
        // jalr            = 1'b0;

        case (opcode)
            OP_RTYPE: begin
                instr_en            = 1;
                wb_ctrl_ID.rf_we       = 1'b1;
                ex_ctrl_ID.alu_control = {funct7[5], funct3};
            end
            OP_STYPE: begin
                instr_en            = 1;
                ex_ctrl_ID.alusrc      = 1'b1;
                ex_ctrl_ID.alu_control = ADD;
                mem_ctrl_ID.dwe        = 1'b1;
            end
            OP_ITYPE: begin
                instr_en = 1;
                wb_ctrl_ID.rf_we = 1'b1;
                ex_ctrl_ID.alusrc = 1'b1;
                case (funct3)
                    ADDI:      ex_ctrl_ID.alu_control = ADD;
                    SLTI:      ex_ctrl_ID.alu_control = SLT;
                    SLTIU:     ex_ctrl_ID.alu_control = SLTU;
                    XORI:      ex_ctrl_ID.alu_control = XOR;
                    ORI:       ex_ctrl_ID.alu_control = OR;
                    ANDI:      ex_ctrl_ID.alu_control = AND;
                    SLLI:      ex_ctrl_ID.alu_control = SLL;
                    SRLI_SRAI: ex_ctrl_ID.alu_control = funct7[5] ? SRA : SRL;
                endcase
            end
            OP_ILTYPE: begin
                instr_en                 = 1;
                wb_ctrl_ID.rf_we            = 1'b1;
                ex_ctrl_ID.alusrc           = 1'b1;
                ex_ctrl_ID.alu_control      = ADD;
                mem_ctrl_ID.mux_2x1_control = WB_MEM;
            end
            OP_BTYPE: begin
                instr_en = 1;
                case (funct3)
                    BEQ, BNE, BLT, BGE, BLTU, BGEU: ex_ctrl_ID.branch = 1'b1;
                endcase
            end
            OP_JTYPE: begin
                instr_en  = 1;
                wb_ctrl_ID.rf_we  = 1'b1;
                ex_ctrl_ID.mux_4x1_control = WB_PC4;
                ex_ctrl_ID.jal    = 1'd1;
            end
            OP_JLTYPE: begin
                instr_en = 1;
                wb_ctrl_ID.rf_we = 1'b1;
                ex_ctrl_ID.mux_4x1_control = WB_PC4;
                ex_ctrl_ID.jalr = 1;
            end
            OP_UTYPE_LUI: begin
                instr_en = 1;
                wb_ctrl_ID.rf_we = 1'b1;
                ex_ctrl_ID.mux_4x1_control = WB_IMM;
            end
            OP_UTYPE_AUIPC: begin
                instr_en = 1;
                wb_ctrl_ID.rf_we = 1'b1;
                ex_ctrl_ID.mux_4x1_control = WB_PCIMM;
            end
            // default: ;
        endcase
    end

endmodule

module rv32i_control_unit
    import rv32i_pkg::*;  // 구조체 타입을 포트에 쓰려면 필요
(
    input  logic      clk,
    input  logic      rst,
    input  logic      mem_misaligned,  // 69~70줄 차단을 여기서 한다면
    input  ex_ctrl_t  ex_ctrl_ID,
    input  mem_ctrl_t mem_ctrl_ID,
    input  wb_ctrl_t  wb_ctrl_ID,

    output ex_ctrl_t  ex_ctrl_EX,
    output mem_ctrl_t mem_ctrl_EX,
    output mem_ctrl_t mem_ctrl_MEM,
    output wb_ctrl_t  wb_ctrl_WB
);
    wb_ctrl_t wb_ctrl_EX, wb_ctrl_MEM ;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            ex_ctrl_EX   <= '0;
            mem_ctrl_EX  <= '0;
            wb_ctrl_EX   <= '0;

            mem_ctrl_MEM <= '0;
            wb_ctrl_MEM  <= '0;

            wb_ctrl_WB   <= '0;
        end else begin
            //ex
            ex_ctrl_EX <= ex_ctrl_ID;
            mem_ctrl_EX <= mem_ctrl_ID;
            wb_ctrl_EX <= wb_ctrl_ID;

            //mem
            mem_ctrl_MEM <= mem_ctrl_EX;
            wb_ctrl_MEM <= wb_ctrl_EX;

            //wb
            wb_ctrl_WB <= wb_ctrl_MEM;
            wb_ctrl_WB.rf_we <= wb_ctrl_MEM.rf_we &
                          ~((mem_ctrl_MEM.mux_2x1_control == WB_MEM) & mem_misaligned);
        end
    end
endmodule
