`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////

module tb_rv32i ();
    import rv32i_pkg::*;
    logic clk = 0;
    logic rst = 1;
    rv32i dut (
        .clk(clk),
        .rst(rst)
    );
    opcode_e      opcode_name;
    instr_rtype_e alu_op_name;
    always #5 clk = ~clk;
`ifdef VCS
    initial begin
        $fsdbDumpfile("novas.fsdb");
        $fsdbDumpvars(0, tb_rv32i,"+all");
    end
`endif

    // assign opcode_name = opcode_e'(dut.U_RV32I_CPU.instr[6:0]);
    // assign alu_op_name = instr_rtype_e'(dut.U_RV32I_CPU.alu_control);
    initial begin
        #10;
        rst = 0;
        // #10;
        // rst = 0;
        #4000;
        $finish;
    end
endmodule

// ============================================================
// RV32I 37개 명령어 종합 테스트 자동 판정 테스트벤치
//  - 기본      : 64워드 버전 (rv32i_full64.rom, 종료 PC = 0x0F4)
//  - +define+TEST80 : 80워드 버전 (rv32i_full80.rom, 종료 PC = 0x13C)
//                     instruction_memory 를 instr_rom[0:127] 로 늘려야 함
//  - +define+FSDB   : novas.fsdb 파형 저장
// 판정 : 종료 PC 에 도착한 뒤 x1~x31, data_ram[16], data_ram[17] 을
//        기대값과 비교해서 PASS / FAIL 출력
// ============================================================
// module tb_rv32i_full;

//     logic clk, rst;

//     rv32i dut (
//         .clk(clk),
//         .rst(rst)
//     );

// `ifdef TEST80
//     localparam logic [31:0] HALT_PC = 32'h0000_013C;
//     localparam logic [31:0] EXP_X3  = 32'h0000_012C;
//     localparam logic [31:0] EXP_X24 = 32'h0000_0120;
// `else
//     localparam logic [31:0] HALT_PC = 32'h0000_00F4;
//     localparam logic [31:0] EXP_X3  = 32'h0000_00E4;
//     localparam logic [31:0] EXP_X24 = 32'h0000_00DC;
// `endif
//     localparam int TIMEOUT = 2000;  // 사이클

//     // 기대값 (x0 는 비교하지 않음)
//     logic [31:0] exp_reg[1:31];
//     initial begin
//         exp_reg[1]  = 32'h1234_5678;  exp_reg[2]  = 32'hFFFF_FFF6;
//         exp_reg[3]  = EXP_X3;         exp_reg[4]  = 32'h0000_1010;
//         exp_reg[5]  = 32'h1234_566E;  exp_reg[6]  = 32'h1234_5682;
//         exp_reg[7]  = 32'hEDCB_A98E;  exp_reg[8]  = 32'hFFFF_FFFE;
//         exp_reg[9]  = 32'h1234_5670;  exp_reg[10] = 32'h9E00_0000;
//         exp_reg[11] = 32'h0000_03FF;  exp_reg[12] = 32'hFFFF_FFFF;
//         exp_reg[13] = 32'h0000_0001;  exp_reg[14] = 32'h0000_0000;
//         exp_reg[15] = 32'h1234_5677;  exp_reg[16] = 32'h0000_0001;
//         exp_reg[17] = 32'h0000_0001;  exp_reg[18] = 32'hEDCB_A987;
//         exp_reg[19] = 32'hFFFF_FFF7;  exp_reg[20] = 32'h0000_0078;
//         exp_reg[21] = 32'h2345_6780;  exp_reg[22] = 32'h0FFF_FFFF;
//         exp_reg[23] = 32'hFFFF_FFFD;  exp_reg[24] = EXP_X24;
//         exp_reg[25] = 32'h5678_FFF6;  exp_reg[26] = 32'hFFFF_FFF6;
//         exp_reg[27] = 32'h0000_00F6;  exp_reg[28] = 32'hFFFF_FFF6;
//         exp_reg[29] = 32'h0000_FFF6;  exp_reg[30] = 32'h0000_0000;
//         exp_reg[31] = 32'h0000_0000;
//     end

//     // 클럭 10 ns
//     initial clk = 1'b0;
//     always #5 clk = ~clk;

// `ifdef FSDB
//     initial begin
//         $fsdbDumpfile("novas.fsdb");
//         $fsdbDumpvars(0, tb_rv32i_full, "+all");
//     end
// `endif

//     int cycle, stay, err;
//     logic [31:0] got;

//     initial begin
//         err = 0;
//         rst = 1'b1;
//         repeat (2) @(posedge clk);
//         #1 rst = 1'b0;

//         // 종료 PC 에 3 사이클 연속 머물 때까지 대기
//         cycle = 0; stay = 0;
//         while (stay < 3 && cycle < TIMEOUT) begin
//             @(posedge clk);
//             cycle++;
//             if (dut.instr_addr == HALT_PC) stay++;
//             else stay = 0;
//         end
//         #1;

//         $display("");
//         $display("============================================================");
//         if (cycle >= TIMEOUT) begin
//             $display(" TIMEOUT : %0d 사이클 안에 종료 PC 0x%h 에 도착하지 못함 (현재 PC 0x%h)",
//                      TIMEOUT, HALT_PC, dut.instr_addr);
//             err++;
//         end else begin
//             $display(" 종료 PC 0x%h 도착 : %0d 사이클", HALT_PC, cycle);
//         end

//         // 레지스터 비교
//         for (int i = 1; i < 32; i++) begin
//             got = dut.U_RV32I_CPU.U_RV32I_DATA_PATH.U_REG_FILE.register_file[i];
//             if (got !== exp_reg[i]) begin
//                 $display(" [FAIL] x%0d = %h  (기대 %h)", i, got, exp_reg[i]);
//                 err++;
//             end
//         end

//         // 메모리 비교 : M[0x40] = data_ram[16], M[0x44] = data_ram[17]
//         got = dut.U_DATA_MEM.data_ram[16];
//         if (got !== 32'h1234_F678) begin
//             $display(" [FAIL] M[0x40] = %h  (기대 1234f678)", got);
//             err++;
//         end
//         got = dut.U_DATA_MEM.data_ram[17];
//         if (got !== 32'h5678_FFF6) begin
//             $display(" [FAIL] M[0x44] = %h  (기대 5678fff6)", got);
//             err++;
//         end

//         // 분기 실패 카운터
//         got = dut.U_RV32I_CPU.U_RV32I_DATA_PATH.U_REG_FILE.register_file[31];
//         if (got !== 32'd0)
//             $display(" 분기/점프 실패 횟수 x31 = %0d", got);

//         $display("------------------------------------------------------------");
//         if (err == 0)
//             $display(" PASS : 레지스터 31개 + 메모리 2워드 모두 기대값과 일치");
//         else
//             $display(" FAIL : 불일치 %0d 건", err);
//         $display("============================================================");
//         $finish;
//     end

// endmodule
