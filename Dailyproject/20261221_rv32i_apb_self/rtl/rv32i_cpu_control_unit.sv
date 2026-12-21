`timescale 1ns / 1ps

module rv32i_control_unit
    import rv32i_pkg::*;
(
    input  logic       clk,
    input  logic       rst,
    input  logic [6:0] opcode,
    input  logic [2:0] funct3,
    input  logic [6:0] funct7,
    input  logic       READY,
    output logic       rf_we,        // register file write enable
    output logic       alusrc,       // 0: RD2, 1: imm
    output logic [3:0] alu_control,  // {funct7[5], funct3}
    output logic       dwe,          // data memory write enable
    output logic [2:0] regsrc,       // write-back source select
    output logic       branch,
    output logic       jal,
    output logic       jalr,
    output logic       pc_en,        // pc register enable
    output logic       wReq,
    output logic       rReq
);

    typedef enum logic [2:0] {
        FETCH   = 3'd0,
        DECODE  = 3'd1,
        EXECUTE = 3'd2,
        MEM     = 3'd3,
        WB      = 3'd4
    } state_e;

    state_e c_state, n_state;

`ifdef SIM_DEBUG
    opcode_e       opcode_dbg;
    instr_rtype_e  rtype_dbg;
    instr_stype_e  stype_dbg;
    instr_iltype_e iltype_dbg;
    instr_itype_e  itype_dbg;
    instr_btype_e  btype_dbg;
    regsrc_e       regsrc_dbg;
    assign opcode_dbg = opcode_e'(opcode);
    assign rtype_dbg  = instr_rtype_e'(alu_control);
    assign stype_dbg  = instr_stype_e'(funct3);
    assign iltype_dbg = instr_iltype_e'(funct3);
    assign itype_dbg  = instr_itype_e'(funct3);
    assign btype_dbg  = instr_btype_e'(funct3);
    assign regsrc_dbg = regsrc_e'(regsrc);
`endif
    always_ff @(posedge clk, negedge rst) begin  // active-low reset
        if (!rst) c_state <= FETCH;
        else c_state <= n_state;
    end

    always_comb begin
        alusrc      = 1'b0;
        alu_control = ADD;
        regsrc      = WB_ALU;
        branch      = 1'b0;
        jal         = 1'b0;
        jalr        = 1'b0;

        case (opcode)
            OP_RTYPE: begin
                alu_control = {funct7[5], funct3};
            end
            OP_ITYPE: begin
                alusrc = 1'b1;
                if (funct3 == SRLI_SRAI)
                    alu_control = {funct7[5], funct3};  // SRLI / SRAI
                else alu_control = {1'b0, funct3};
            end
            OP_ILTYPE: begin
                alusrc      = 1'b1;  // rs1 + imm (MEM, WB 동안 daddr 유지)
                alu_control = ADD;
                regsrc      = WB_MEM;
            end
            OP_STYPE: begin
                alusrc      = 1'b1;  // rs1 + imm
                alu_control = ADD;
            end
            OP_BTYPE: begin
                branch = 1'b1;  // branch_unit이 b_taken 판단
            end
            OP_JTYPE: begin
                jal    = 1'b1;  // pc + imm
                regsrc = WB_PC4;
            end
            OP_JLTYPE: begin
                jalr   = 1'b1;  // rs1 + imm
                regsrc = WB_PC4;
            end
            OP_UTYPE_LUI: begin
                regsrc = WB_IMM;
            end
            OP_UTYPE_AUIPC: begin
                regsrc = WB_PCIMM;
            end
            default: ;
        endcase
    end

    // 버스 요청 : 상태와 opcode 로만 정해짐
    //  READY 를 읽는 FSM 블록 안에서 0 -> 1 로 덮어쓰면, requester 의 PREADY 와
    //  서로 다시 계산을 부르는 시뮬레이션 무한 루프가 생기므로 밖으로 뺌
    assign wReq = (c_state == MEM) && (opcode == OP_STYPE);
    assign rReq = (c_state == MEM) && (opcode == OP_ILTYPE);

    always_comb begin
        n_state = c_state;
        rf_we   = 1'b0;
        dwe     = 1'b0;
        pc_en   = 1'b0;

        case (c_state)
            // instr <= ROM[pc]  (동기식 읽기, 이 클럭 끝에 instr 갱신)
            FETCH: n_state = DECODE;

            // RD1, RD2, dec_imm_ext 래치
            DECODE: n_state = EXECUTE;

            // ALU / 분기 / 점프 계산 → 이 클럭 끝에 pc <= pc_mux
            EXECUTE: begin
                case (opcode)
                    OP_RTYPE, OP_ITYPE,
                    OP_UTYPE_LUI, OP_UTYPE_AUIPC,
                    OP_JTYPE, OP_JLTYPE: begin
                        rf_we   = 1'b1;
                        pc_en   = 1'b1;
                        n_state = FETCH;
                    end
                    OP_ILTYPE, OP_STYPE: n_state = MEM;
                    default: begin  // B-type, 정의되지 않은 opcode
                        pc_en   = 1'b1;
                        n_state = FETCH;
                    end
                endcase
            end

            // daddr(exe_alu_result) 유효
            MEM: begin
                case (opcode)
                    OP_STYPE: begin  // 메모리 쓰기 + pc 갱신
                        dwe = 1'b1;
                    if (READY) begin
                            pc_en = 1'b1;
                            n_state = FETCH;
                        end
                    end
                    OP_ILTYPE: begin
                        if (READY) n_state = WB;  // mem_drdata 래치
                    end
                    default: begin
                        pc_en   = 1'b1;
                        n_state = FETCH;
                    end
                endcase
            end

            // Load 전용(iltype) : load_data write-back + pc 갱신
            WB: begin
                rf_we   = 1'b1;
                pc_en   = 1'b1;
                n_state = FETCH;
            end

            default: n_state = FETCH;
        endcase
    end
endmodule