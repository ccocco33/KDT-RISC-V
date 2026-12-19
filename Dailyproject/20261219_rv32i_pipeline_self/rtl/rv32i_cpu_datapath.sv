`timescale 1ns / 1ps

module rv32i_datapath
    import rv32i_pkg::*;
(
    input  logic             clk,
    input  logic             rst,
    input  logic      [31:0] instr,
    // input  logic        rf_we,
    // input  logic        alusrc,
    // input  logic [ 3:0] alu_control,
    // input  logic [ 2:0] regsrc,
    input  logic      [31:0] drdata,
    // input  logic        branch,
    // input  logic        jal,
    // input  logic        jalr,
    input  logic             pc_en,
    // input  logic [ 1:0] mux_4x1_control,
    // input  logic        mux_2x1_control,
    input ex_ctrl_t  ex_ctrl_EX,
    input mem_ctrl_t mem_ctrl_EX,
    input mem_ctrl_t mem_ctrl_MEM,
    input wb_ctrl_t  wb_ctrl_WB,
    output logic mem_misaligned,
    output logic      [31:0] daddr,
    output logic      [31:0] dwdata,
    output logic      [31:0] pc
);
    instr_rtype_e alu_opcode_name;

    logic [31:0] RD1, RD2, alu_result, alusrc_mux;
    logic [31:0] imm_ext, load_data, pc_imm_next, pc_next;
    logic [31:0] dec_imm_ext, exe_alu_result, exe_RD2;
    logic [31:0] mux_4x1_control_mux_out, mux_2x1_control_mux_out;
    logic [31:0] mem_mux_2x1_control_mux_out, exe_mux_4x1_control_mux_out;
    logic b_taken;

    // logic mem_misaligned;
    // ex_ctrl_t ex_ctrl_EX;
    // mem_ctrl_t mem_ctrl_EX, mem_ctrl_MEM;
    // wb_ctrl_t wb_ctrl_EX, wb_ctrl_MEM, wb_ctrl_WB;
    assign daddr = exe_alu_result;
    assign dwdata = exe_RD2;
    assign mem_misaligned = (mem_ctrl_MEM.funct3[0] & daddr[0])
    | (mem_ctrl_MEM.funct3[1] & |daddr[1:0]);


    assign alu_opcode_name = instr_rtype_e'(ex_ctrl_EX.alu_control);
    // always_ff @(posedge clk or posedge rst) begin
    //     if (rst) begin
    //         ex_ctrl_EX   <= '0;
    //         mem_ctrl_EX  <= '0;
    //         wb_ctrl_EX   <= '0;

    //         mem_ctrl_MEM <= '0;
    //         wb_ctrl_MEM  <= '0;

    //         wb_ctrl_WB   <= '0;
    //     end else begin
    //         //ex
    //         ex_ctrl_EX <= ex_ctrl;
    //         mem_ctrl_EX <= mem_ctrl;
    //         wb_ctrl_EX <= wb_ctrl;

    //         //mem
    //         mem_ctrl_MEM <= mem_ctrl_EX;
    //         wb_ctrl_MEM <= wb_ctrl_EX;

    //         //wb
    //         wb_ctrl_WB <= wb_ctrl_MEM;
    //         wb_ctrl_WB.rf_we <= wb_ctrl_MEM.rf_we &
    //                       ~((mem_ctrl_MEM.mux_2x1_control == WB_MEM) & mem_misaligned);
    //     end
    // end

    register_32bit U_EXE_RD2 (
        .clk(clk),
        .i_data_32bit(RD2),
        .o_data_32bit(exe_RD2)
    );
    load_extend U_LOAD_EXTEND (
        .drdata(drdata),
        .daddr_2bit(daddr[1:0]),  // 워드 안의 바이트 위치(메모리 저장할 데이터도 이값 사용해서 변환함)
        .funct3(mem_ctrl_MEM.funct3),
        .load_data(load_data)
    );
    mux_4x1 U_EX_4X1_MUX (
        .sel(ex_ctrl_EX.mux_4x1_control),
        .in0(alu_result),
        .in1(dec_imm_ext),
        .in2(pc_next),
        .in3(pc_imm_next),
        .mux_out(mux_4x1_control_mux_out)
    );
    register_32bit U_EXE_MUX_4X1_OUT (
        .clk(clk),
        .i_data_32bit(mux_4x1_control_mux_out),
        .o_data_32bit(exe_mux_4x1_control_mux_out)
    );
    mux_2x1 U_MEM_2X1_MUX (
        .sel(mem_ctrl_MEM.mux_2x1_control),
        .in0(exe_mux_4x1_control_mux_out),
        .in1(load_data),
        .mux_out(mux_2x1_control_mux_out)
    );
    register_32bit U_MEM_MUX_2X1_OUT (
        .clk(clk),
        .i_data_32bit(mux_2x1_control_mux_out),
        .o_data_32bit(mem_mux_2x1_control_mux_out)
    );

    register_file U_REG_FILE (
        .rst(rst),
        .clk(clk),
        .rf_we(wb_ctrl_WB.rf_we),  // 비정렬 load 차단은 wb_ctrl_WB에 저장할 때 반영
        .RA1(instr[19:15]),  //register source1 address  : RS1
        .RA2(instr[24:20]),  //register source2 address  : RS2
        .WA(wb_ctrl_WB.WA),  //register destination address  :RD
        .WD(mem_mux_2x1_control_mux_out),
        .RD1(RD1),  // output RS1 data
        .RD2(RD2)  // output RS2 data
    );
    mux_2x1 U_ALUSRC_MUX (
        .sel    (ex_ctrl_EX.alusrc),
        .in0    (RD2),
        .in1    (dec_imm_ext),
        .mux_out(alusrc_mux)
    );
    imm_extends U_IMM_EXT (
        .instr  (instr),
        .imm_ext(imm_ext)
    );
    register_32bit U_DEC_IMM (
        .clk         (clk),
        .i_data_32bit(imm_ext),
        .o_data_32bit(dec_imm_ext)
    );
    alu U_ALU (
        .in1        (RD1),
        .in2        (alusrc_mux),
        .alu_control(ex_ctrl_EX.alu_control),
        .alu_result (alu_result)
    );
    register_32bit U_EXE_ALU (
        .clk(clk),
        .i_data_32bit(alu_result),
        .o_data_32bit(exe_alu_result)
    );
    branch_unit U_BRANCH_UNIT (
        .rs1(RD1),
        .rs2(RD2),
        .branch(ex_ctrl_EX.branch),
        .funct3(mem_ctrl_EX.funct3),
        .b_taken(b_taken)
    );

    program_counter U_PC (
        .clk(clk),
        .rst(rst),
        .RD1(RD1),
        .jal(ex_ctrl_EX.jal),
        .jalr(ex_ctrl_EX.jalr),
        .imm_ext(dec_imm_ext),
        .b_taken(b_taken),
        .pc_en(pc_en),
        .pc_imm_next(pc_imm_next),
        .pc_next(pc_next),
        .pc(pc)
    );
endmodule
module register_32bit (
    input  logic        clk,
    input  logic [31:0] i_data_32bit,
    output logic [31:0] o_data_32bit
);
    always_ff @(posedge clk) begin
        o_data_32bit <= i_data_32bit;
    end
endmodule

module load_extend (
    input  logic [31:0] drdata,
    input  logic [ 1:0] daddr_2bit,
    input  logic [ 2:0] funct3,
    output logic [31:0] load_data
);
    logic [31:0] shifted;
    logic [ 7:0] b;
    logic [15:0] h;
    logic sign_b, sign_h, misaligned;

    // 레인 선택: 주소 x 8비트만큼 오른쪽 시프트
    assign shifted    = drdata >> {daddr_2bit, 3'b000};
    assign b          = shifted[7:0];
    assign h          = shifted[15:0];

    // 채울 비트: unsigned(funct3[2]=1)면 0, signed면 최상위 비트
    assign sign_b     = ~funct3[2] & b[7];
    assign sign_h     = ~funct3[2] & h[15];

    // 정렬되지 않은 하프워드(주소 01, 11)는 기존 코드처럼 0 출력
    assign misaligned = funct3[0] & daddr_2bit[0];

    // 크기에 맞게 조립
    always_comb begin
        if (misaligned) load_data = 32'd0;
        else
            case (funct3[1:0])
                2'b00:   load_data = {{24{sign_b}}, b};  // LB / LBU
                2'b01:   load_data = {{16{sign_h}}, h};  // LH / LHU
                default: load_data = drdata;  // LW
            endcase
    end
endmodule

module register_file (
    input  logic        rst,
    input  logic        clk,
    input  logic        rf_we,  //register file write enable 
    input  logic [ 4:0] RA1,    //register source1 address  : RS1
    input  logic [ 4:0] RA2,    //register source2 address  : RS2
    input  logic [ 4:0] WA,     //register destination address  :RD
    input  logic [31:0] WD,
    output logic [31:0] RD1,    // output RS1 data
    output logic [31:0] RD2     // output RS2 data
);
    logic [31:0] register_file[0:31];

    always_ff @(posedge clk) begin
        if (rf_we && WA != 5'd0) register_file[WA] <= WD;
        RD1 <= (RA1 == 0) ? 32'd0 : register_file[RA1];
        RD2 <= (RA2 == 0) ? 32'd0 : register_file[RA2];
    end

endmodule
module alu
    import rv32i_pkg::*;
(
    input  logic [31:0] in1,
    input  logic [31:0] in2,
    input  logic [ 3:0] alu_control,
    // output logic b_taken,
    output logic [31:0] alu_result
);

    always_comb begin
        alu_result = '0;
        case (alu_control)
            // fnct7[5],funct3
            //1bit, 3bit = 4bit
            ADD: begin  // +
                alu_result = in1 + in2;
            end
            SUB: begin  // -
                alu_result = in1 - in2;
            end
            XOR: begin  // xor
                alu_result = in1 ^ in2;
            end
            OR: begin  // or
                alu_result = in1 | in2;
            end
            AND: begin  // and
                alu_result = in1 & in2;
            end
            SLL: begin  // shift left
                alu_result = in1 << in2[4:0];
            end
            SRL: begin  // shift right
                alu_result = in1 >> in2[4:0];
            end
            SRA: begin  // sra : 산술 오른쪽 시프트 (msb-extends)
                alu_result = $signed(in1) >>> in2[4:0];
            end
            SLT: begin  // slt : 부호 있는 비교
                alu_result = ($signed(in1) < $signed(in2)) ? 32'd1 : 32'd0;
            end
            SLTU: begin  // sltu : 부호 없는 비교 (zero-extends)
                alu_result = (in1 < in2) ? 32'd1 : 32'd0;
            end
        endcase
    end
endmodule

module branch_unit
    import rv32i_pkg::*;
(
    input  logic [31:0] rs1,
    input  logic [31:0] rs2,
    input  logic        branch,
    input  logic [ 2:0] funct3,
    output logic        b_taken
);
    always_comb begin
        b_taken = 1'b0;
        if (branch) begin
            if (funct3[2]) begin
                if (funct3[1]) b_taken = (rs1 < rs2);  // BLTU, BGEU
                else b_taken = ($signed(rs1) < $signed(rs2));  // BLT,  BGE
            end else begin
                b_taken = (rs1 == rs2);  // BEQ,  BNE
            end
            if (funct3[0]) b_taken = ~b_taken;  // BNE, BGE, BGEU
        end
        // case (funct3)
        //     BEQ:  b_taken = (rs1 == rs2);
        //     BNE:  b_taken = ~(rs1 == rs2);
        //     BLT:  b_taken = ($signed(rs1) < $signed(rs2));
        //     BGE:  b_taken = ~($signed(rs1) < $signed(rs2));
        //     BLTU: b_taken = (rs1 < rs2);
        //     BGEU: b_taken = ~(rs1 < rs2);
        // endcase

    end
endmodule

module imm_extends
    import rv32i_pkg::*;
(
    input  logic [31:0] instr,
    output logic [31:0] imm_ext
);
    always_comb begin
        imm_ext = 32'd0;
        case (instr[6:0])
            OP_STYPE: begin
                imm_ext = {{20{instr[31]}}, instr[31:25], instr[11:7]};
            end
            OP_ILTYPE, OP_ITYPE, OP_JLTYPE: begin
                imm_ext = {{20{instr[31]}}, instr[31:20]};
            end
            OP_BTYPE: begin
                imm_ext = {
                    {19{instr[31]}},
                    instr[31],
                    instr[7],
                    instr[30:25],
                    instr[11:8],
                    1'b0
                };
            end
            OP_JTYPE: begin
                imm_ext = {
                    {11{instr[31]}},
                    instr[31],
                    instr[19:12],
                    instr[20],
                    instr[30:21],
                    1'b0
                };
            end
            OP_UTYPE_LUI, OP_UTYPE_AUIPC: begin  //상위 20비트를 지정
                imm_ext = {instr[31:12], 12'b0};
            end

        endcase
    end

endmodule
module mux_4x1 (
    input  logic [ 1:0] sel,
    input  logic [31:0] in0,
    input  logic [31:0] in1,
    input  logic [31:0] in2,
    input  logic [31:0] in3,
    // input  logic [31:0] in4,
    // input logic
    output logic [31:0] mux_out
);
    // assign mux_out = (sel) ? in1 : in0;
    always_comb begin
        mux_out = in0;
        case (sel)
            2'b00: mux_out = in0;
            2'b01: mux_out = in1;
            2'b10: mux_out = in2;
            2'b11: mux_out = in3;
            // 3'b100: mux_out = in4;
        endcase
    end
endmodule

module mux_2x1 (
    input  logic        sel,
    input  logic [31:0] in0,
    input  logic [31:0] in1,
    // input logic
    output logic [31:0] mux_out
);
    assign mux_out = (sel) ? in1 : in0;
endmodule

//program counter logic
module program_counter (
    input  logic        clk,
    input  logic        rst,
    input  logic [31:0] imm_ext,
    input  logic        b_taken,
    input  logic        jal,
    input  logic        jalr,
    input  logic [31:0] RD1,
    input  logic        pc_en,
    output logic [31:0] pc_imm_next,
    output logic [31:0] pc_next,
    output logic [31:0] pc
);
    logic [31:0] pc_mux, pc_rs1_mux, dec_pc, ex_pc, pc_plus4;
    always_ff @(posedge clk, posedge rst) begin
        if (rst) begin
            dec_pc  <= '0;
            ex_pc <= '0;
        end else begin
            dec_pc  <= pc;
            ex_pc <= dec_pc;
        end
    end
    // IF: 다음에 가져올 주소 (지금 pc 기준)
    pc_alu U_PC_PLUS4 (
        .in1(pc),
        .in2(32'd4),
        .pc_result(pc_plus4)
    );

    // EX: 링크 값 (EX 명령어의 pc 기준) → 4x1 mux in2로 나감
    pc_alu U_PC_ALU (
        .in1(ex_pc),
        .in2(32'd4),
        .pc_result(pc_next)
    );
    mux_2x1 U_MUX_pc_rs1 (
        .sel(jalr),
        .in0(ex_pc),
        .in1(RD1),
        .mux_out(pc_rs1_mux)
    );
    pc_alu U_PC_IMM_ALU (
        .in1(pc_rs1_mux),
        .in2(imm_ext),
        .pc_result(pc_imm_next)
    );
    mux_2x1 U_MUX_4_IMM (
        .sel(b_taken | jal | jalr),
        .in0(pc_plus4),
        .in1({pc_imm_next[31:1], 1'b0}),
        .mux_out(pc_mux)
    );
    register_pc U_PC (
        .clk (clk),
        .rst (rst),
        .pc_d(pc_mux),     // next pc
        .pc_en(pc_en),
        .pc_q(pc)    //current pc
    );
endmodule

module register_pc (
    input  logic        clk,
    input  logic        rst,
    input  logic        pc_en,
    input  logic [31:0] pc_d,   // next pc
    output logic [31:0] pc_q    //current pc
);

    always_ff @(posedge clk, posedge rst) begin
        if (rst) pc_q <= 0;
        else if (pc_en) pc_q <= pc_d;
    end
endmodule

module pc_alu (
    input  logic [31:0] in1,
    input  logic [31:0] in2,
    output logic [31:0] pc_result
);
    assign pc_result = in1 + in2;
endmodule
