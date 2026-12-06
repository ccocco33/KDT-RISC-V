`timescale 1ns / 1ps

module rv32i_datapath import rv32i_pkg::*;(
    input  logic        clk,
    input  logic        rst,
    input  logic [31:0] instr,
    input  logic        rf_we,
    input  logic        alusrc,
    input  logic [ 3:0] alu_control,
    output logic [31:0] daddr,
    output logic [31:0] dwdata,
    output logic [31:0] pc
);
    instr_rtype_e alu_opcode_name;
    assign alu_opcode_name = instr_rtype_e'(alu_control);

    logic [31:0] RD1, RD2, alu_result, alusrc_mux, imm_ext;
    assign daddr = alu_result;
    assign dwdata = RD2;
    register_file U_REG_FILE (
        .clk  (clk),
        .rf_we(rf_we),  //register file write enable 
        .RA1  (instr[19:15]),  //register source1 address  : RS1
        .RA2  (instr[24:20]),  //register source2 address  : RS2
        .WA   (instr[11:7]),  //register destination address  :RD
        .WD   (alu_result),
        .RD1  (RD1),  // output RS1 data
        .RD2  (RD2)   // output RS2 data
    );
    mux_2x1 U_ALUSRC_MUX (
        .sel(alusrc),
        .in0(RD2),
        .in1(imm_ext),
        .mux_out(alusrc_mux)
    );
    imm_extends U_IMM_EXT (
        .instr  (instr),
        .imm_ext(imm_ext)
    );

    alu U_ALU (
        .in1        (RD1),
        .in2        (alusrc_mux),
        .alu_control(alu_control),
        .alu_result (alu_result)
    );

    program_counter U_PC (.*);
endmodule

module register_file (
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
    initial begin
        for (i = 1; i < 32; i = i + 1) begin
            register_file[i] = i;
        end
    end

    always_ff @(posedge clk) begin
        if (rf_we) begin
            register_file[WA] <= WD;
        end
    end

    //output combinational
    assign RD1 = (RA1 == 0) ? 32'd0 : register_file[RA1];
    assign RD2 = (RA2 == 0) ? 32'd0 : register_file[RA2];
endmodule
module alu
    import rv32i_pkg::*;
(
    input  logic [31:0] in1,
    input  logic [31:0] in2,
    input  logic [ 3:0] alu_control,
    output logic [31:0] alu_result
);

    always_comb begin
        alu_result = 'x;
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

module imm_extends 
    import rv32i_pkg::*;(
    input  logic [31:0] instr,
    output logic [31:0] imm_ext
);
    always_comb begin
        imm_ext = 32'd0;
        case (instr[6:0])
            OP_STYPE: begin
                imm_ext = {{20{instr[31]}}, instr[31:25], instr[11:7]};
            end
        endcase
    end

endmodule

module mux_2x1 (
    input  logic        sel,
    input  logic [31:0] in0,
    input  logic [31:0] in1,
    output logic [31:0] mux_out
);
    assign mux_out = (sel) ? in1 : in0;
endmodule
//program counter logic
module program_counter (
    input  logic        clk,
    input  logic        rst,
    output logic [31:0] pc
);
    logic [31:0] pc_next;
    pc_alu U_PC_ALU (
        .in1(pc),
        .in2(32'd4),
        .pc_result(pc_next)
    );
    register_pc U_PC (
        .clk (clk),
        .rst (rst),
        .pc_d(pc_next),     // next pc
        .pc_q(pc)    //current pc
    );

endmodule

module register_pc (
    input  logic        clk,
    input  logic        rst,
    input  logic [31:0] pc_d,  // next pc
    output logic [31:0] pc_q   //current pc
);

    always_ff @(posedge clk, posedge rst) begin
        if (rst) pc_q <= 0;
        else pc_q <= pc_d;
    end
endmodule

module pc_alu (
    input  logic [31:0] in1,
    input  logic [31:0] in2,
    output logic [31:0] pc_result
);
    assign pc_result = in1 + in2;
endmodule
