`timescale 1ns / 1ps

// ============================================================================
// RV32I Multi-cycle Control Unit
// ----------------------------------------------------------------------------
//  블록 다이어그램 기준 타이밍 (ROM 조합 읽기, PC 앞에 exe_pc 레지스터)
//   FETCH   : pc <= exe_pc_mux (이전 명령어가 마지막 상태에서 계산한 다음 PC)
//   DECODE  : instr = ROM[pc] (조합), RD1/RD2 <= RF, dec_imm_ext <= imm
//   EXECUTE : ALU / 분기 / 점프 계산, exe_pc_mux <= pc_mux
//             R/I/U/J 는 alu_result / imm / pc+4 를 바로 write-back
//   MEM     : store 쓰기 / mem_drdata <= data_mem[daddr]
//   WB      : load write-back
//
//  명령어별 사이클 수
//   R, I, B, JAL, JALR, LUI, AUIPC : FETCH-DECODE-EXECUTE         (3)
//   STORE                          : FETCH-DECODE-EXECUTE-MEM     (4)
//   LOAD                           : FETCH-DECODE-EXECUTE-MEM-WB  (5)
//
//  설계 방침
//   1) mux select / ALU 제어(alusrc, alu_control, regsrc, branch, jal, jalr)는
//      opcode로 모든 상태에서 계속 출력한다.
//      -> exe_alu_result, exe_pc_mux 는 enable 없이 매 클럭 갱신되므로
//         MEM/WB 까지 daddr, 다음 PC 값이 유지되려면 제어 신호도 유지돼야 함.
//   2) 상태를 바꾸는 쓰기 enable(rf_we, dwe, en_pc)만 FSM이 해당 상태에서 1로 만든다.
// ============================================================================
module rv32i_control_unit
    import rv32i_pkg::*;
(
    input  logic       clk,
    input  logic       rst,
    input  logic [6:0] opcode,
    input  logic [2:0] funct3,
    input  logic [6:0] funct7,
    output logic       rf_we,        // register file write enable
    output logic       alusrc,       // 0: RD2, 1: imm
    output logic [3:0] alu_control,  // {funct7[5], funct3}
    output logic       dwe,          // data memory write enable
    output logic [2:0] regsrc,       // write-back source select
    output logic       branch,
    output logic       jal,
    output logic       jalr,
    output logic       en_pc         // pc register enable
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
    always_ff @(posedge clk, posedge rst) begin
        if (rst) c_state <= FETCH;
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

    always_comb begin
        n_state = c_state;
        rf_we   = 1'b0;
        dwe     = 1'b0;
        en_pc   = 1'b0;

        case (c_state)
            // pc <= exe_pc_mux (pc+4 / 분기 / 점프 주소)
            FETCH: begin
                en_pc   = 1'b1;
                n_state = DECODE;
            end

            // instr 유효, RD1, RD2, dec_imm_ext 래치
            DECODE: n_state = EXECUTE;

            // ALU / 분기 / 점프 주소 계산 (다음 PC는 이 클럭 끝에 exe_pc_mux 로)
            EXECUTE: begin
                case (opcode)
                    OP_RTYPE, OP_ITYPE,
                    OP_UTYPE_LUI, OP_UTYPE_AUIPC,
                    OP_JTYPE, OP_JLTYPE: begin
                        rf_we   = 1'b1;
                        n_state = FETCH;
                    end
                    OP_ILTYPE, OP_STYPE: n_state = MEM;
                    default:
                    n_state = FETCH;  // B-type, 정의되지 않은 opcode
                endcase
            end

            // daddr(exe_alu_result) 유효
            MEM: begin
                case (opcode)
                    OP_STYPE: begin  // 이 클럭 끝에 메모리 쓰기
                        dwe     = 1'b1;
                        n_state = FETCH;
                    end
                    OP_ILTYPE: n_state = WB;  // mem_drdata 래치
                    default:   n_state = FETCH;
                endcase
            end

            // Load 전용 : load_data write-back
            WB: begin
                rf_we   = 1'b1;
                n_state = FETCH;
            end

            default: n_state = FETCH;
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
