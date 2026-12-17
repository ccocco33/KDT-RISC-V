`timescale 1ns / 1ps

module rv32i_datapath
    import rv32i_pkg::*;
(
    input  logic        clk,
    input  logic        rst,
    input  logic [31:0] instr,
    input  logic        rf_we,
    input  logic        alusrc,
    input  logic [ 3:0] alu_control,
    input  logic [ 2:0] regsrc,
    input  logic [31:0] drdata,
    input  logic        branch,
    input  logic        jal,
    input  logic        jalr,
    input  logic        en_pc,
    output logic [31:0] daddr,
    output logic [31:0] dwdata,
    output logic [31:0] pc
);
    instr_rtype_e alu_opcode_name;
    assign alu_opcode_name = instr_rtype_e'(alu_control);

    logic [31:0] RD1, RD2, alu_result, alusrc_mux;
    logic [31:0] imm_ext, regsrc_mux, load_data, pc_imm_next, pc_next;
    logic [31:0] dec_imm_ext, exe_alu_result, exe_RD2, mem_drdata;
    logic b_taken;
    assign daddr  = exe_alu_result;
    assign dwdata = exe_RD2;

    logic mem_misaligned;
    assign mem_misaligned = (instr[12] & daddr[0])  // funct3[0] & addr[0]
        | (instr[13] & |daddr[1:0]);  // funct3[1] & addr[1:0]≠0
    
    register_32bit U_MEM_DRDATA (
        .clk(clk),
        .i_data_32bit(drdata),
        .o_data_32bit(mem_drdata)
    );
    register_32bit U_EXE_RD2 (
        .clk(clk),
        .i_data_32bit(RD2),
        .o_data_32bit(exe_RD2)
    );
    load_extend U_LOAD_EXTEND (
        .drdata(mem_drdata),
        .daddr_2bit(daddr[1:0]),  // 워드 안의 바이트 위치(메모리 저장할 데이터도 이값 사용해서 변환함)
        .funct3(instr[14:12]),
        .load_data(load_data)
    );
    mux_5x1 U_REGSRC_MUX (
        .sel(regsrc),
        .in0(alu_result),
        .in1(load_data),
        .in2(pc_next),
        .in3(pc_imm_next),
        .in4(dec_imm_ext),
        .mux_out(regsrc_mux)
    );
    register_file U_REG_FILE (
        .rst(rst),
        .clk(clk),
        .rf_we(rf_we & ~((regsrc == WB_MEM) & mem_misaligned)),  // 비정렬 load면 쓰기 차단
        .RA1(instr[19:15]),  //register source1 address  : RS1
        .RA2(instr[24:20]),  //register source2 address  : RS2
        .WA(instr[11:7]),  //register destination address  :RD
        .WD(regsrc_mux),
        .RD1(RD1),  // output RS1 data
        .RD2(RD2)  // output RS2 data
    );
    mux_2x1 U_ALUSRC_MUX (
        .sel(alusrc),
        .in0(RD2),
        .in1(dec_imm_ext),
        .mux_out(alusrc_mux)
    );
    imm_extends U_IMM_EXT (
        .instr  (instr),
        .imm_ext(imm_ext)
    );
    register_32bit U_DEC_IMM (
        .clk(clk),
        .i_data_32bit(imm_ext),
        .o_data_32bit(dec_imm_ext)
    );
    alu U_ALU (
        .in1        (RD1),
        .in2        (alusrc_mux),
        .alu_control(alu_control),
        // .b_taken(b_taken),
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
        .branch(branch),
        .funct3(instr[14:12]),
        .b_taken(b_taken)
    );

    program_counter U_PC (
        .*,
        .imm_ext(dec_imm_ext),
        .b_taken(b_taken),
        .en_pc(en_pc),
        .pc_imm_next(pc_imm_next),
        .pc_next(pc_next)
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
// module load_extend (
//     input logic [31:0] drdata,
//     input  logic [ 1:0] daddr_2bit,  // 워드 안의 바이트 위치(메모리 저장할 데이터도 이값 사용해서 변환함)
//     input logic [2:0] funct3,
//     output logic [31:0] load_data
// );
//     always_comb begin
//         load_data = '0;
//         case (funct3)
//             3'b000: begin  // LB
//                 case (daddr_2bit)
//                     2'd0: load_data = {{24{drdata[7]}}, drdata[7:0]};
//                     2'd1: load_data = {{24{drdata[15]}}, drdata[15:8]};
//                     2'd2: load_data = {{24{drdata[23]}}, drdata[23:16]};
//                     2'd3: load_data = {{24{drdata[31]}}, drdata[31:24]};
//                 endcase
//             end
//             3'b001: begin  //LH
//                 case (daddr_2bit)
//                     2'd0: load_data = {{16{drdata[15]}}, drdata[15:0]};
//                     2'd2: load_data = {{16{drdata[31]}}, drdata[31:16]};
//                 endcase
//             end
//             3'b010: begin  //LW
//                 load_data = drdata;
//             end
//             3'b100: begin  //LBU
//                 case (daddr_2bit)
//                     2'd0: load_data = {24'd0, drdata[7:0]};
//                     2'd1: load_data = {24'd0, drdata[15:8]};
//                     2'd2: load_data = {24'd0, drdata[23:16]};
//                     2'd3: load_data = {24'd0, drdata[31:24]};
//                 endcase
//             end
//             3'b101: begin  //LHU
//                 case (daddr_2bit)
//                     2'd0: load_data = {16'd0, drdata[15:0]};
//                     2'd2: load_data = {16'd0, drdata[31:16]};
//                 endcase
//             end
//         endcase

//     end
// endmodule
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
    //to initial for testbench
    integer i;
    //init register x1 ~x31 : write 1~31
    // initial begin
    //     for (i = 1; i < 32; i = i + 1) begin
    //         register_file[i] = i;
    //     end
    // end

    always_ff @(posedge clk) begin
        if (rf_we && WA != 5'd0) register_file[WA] <= WD;
        RD1 <= (RA1 == 0) ? 32'd0 : register_file[RA1];
        RD2 <= (RA2 == 0) ? 32'd0 : register_file[RA2];
    end

    //output combinational
    // assign RD1 = (RA1 == 0) ? 32'd0 : register_file[RA1];
    // assign RD2 = (RA2 == 0) ? 32'd0 : register_file[RA2];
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
            case (funct3)
                BEQ:  b_taken = (rs1 == rs2);
                BNE:  b_taken = (rs1 != rs2);
                BLT:  b_taken = ($signed(rs1) < $signed(rs2));
                BGE:  b_taken = ($signed(rs1) >= $signed(rs2));
                BLTU: b_taken = (rs1 < rs2);
                BGEU: b_taken = (rs1 >= rs2);
            endcase
        end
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
module mux_5x1 (
    input  logic [ 2:0] sel,
    input  logic [31:0] in0,
    input  logic [31:0] in1,
    input  logic [31:0] in2,
    input  logic [31:0] in3,
    input  logic [31:0] in4,
    // input logic
    output logic [31:0] mux_out
);
    // assign mux_out = (sel) ? in1 : in0;
    always_comb begin
        mux_out = in0;
        case (sel)
            3'b000: mux_out = in0;
            3'b001: mux_out = in1;
            3'b010: mux_out = in2;
            3'b011: mux_out = in3;
            3'b100: mux_out = in4;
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
    input  logic        en_pc,
    output logic [31:0] pc_imm_next,
    output logic [31:0] pc_next,
    output logic [31:0] pc
);
    logic [31:0] pc_mux, pc_rs1_mux, exe_pc_mux;
    pc_alu U_PC_ALU (
        .in1(pc),
        .in2(32'd4),
        .pc_result(pc_next)
    );
    mux_2x1 U_MUX_pc_rs1 (
        .sel(jalr),
        .in0(pc),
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
        .in0(pc_next),
        .in1({pc_imm_next[31:1], 1'b0}),
        .mux_out(pc_mux)
    );
    // register_32bit exe_pc_next (
    //     .clk(clk),
    //     .i_data_32bit(pc_mux),
    //     .o_data_32bit(exe_pc_mux)
    // );
    register_pc U_PC (
        .clk (clk),
        .rst (rst),
        .pc_d(pc_mux),     // next pc
        .en_pc(en_pc),
        .pc_q(pc)    //current pc
    );

endmodule

module register_pc (
    input  logic        clk,
    input  logic        rst,
    input  logic        en_pc,
    input  logic [31:0] pc_d,   // next pc
    output logic [31:0] pc_q    //current pc
);

    always_ff @(posedge clk, posedge rst) begin
        if (rst) pc_q <= 0;
        else if (en_pc) pc_q <= pc_d;
    end
endmodule

module pc_alu (
    input  logic [31:0] in1,
    input  logic [31:0] in2,
    output logic [31:0] pc_result
);
    assign pc_result = in1 + in2;
endmodule
