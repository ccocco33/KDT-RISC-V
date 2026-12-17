`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
`timescale 1ns / 1ps

// =============================================================
// Simple APB completer model
//  - 4 registers (offset 0x0, 0x4, 0x8, 0xC)
//  - WAIT : number of wait cycles in ACCESS (0 = PREADY tied high)
//  - honors PSTRB on writes
//  - PRDATA is valid only in the last ACCESS cycle; otherwise DEAD_BEEF
// =============================================================
module apb_slave_model #(
    parameter int WAIT = 0
) (
    input  logic        PCLK,
    input  logic        PRESETn,
    input  logic        PSEL,
    input  logic        PENABLE,
    input  logic        PWRITE,
    input  logic [31:0] PADDR,
    input  logic [31:0] PWDATA,
    input  logic [ 3:0] PSTRB,
    output logic [31:0] PRDATA,
    output logic        PREADY
);
    logic [31:0] mem[4];
    int          cnt;

    assign PREADY = (cnt >= WAIT);

    always_ff @(posedge PCLK, negedge PRESETn) begin
        if (!PRESETn) begin
            cnt <= 0;
            foreach (mem[i]) mem[i] <= '0;
        end else begin
            if (PSEL && PENABLE && !PREADY) cnt <= cnt + 1;
            else                            cnt <= 0;

            if (PSEL && PENABLE && PREADY && PWRITE)
                for (int b = 0; b < 4; b++)
                    if (PSTRB[b]) mem[PADDR[3:2]][8*b+:8] <= PWDATA[8*b+:8];
        end
    end

    assign PRDATA = (PSEL && PENABLE && PREADY && !PWRITE) ? mem[PADDR[3:2]]
                                                           : 32'hDEAD_BEEF;
endmodule


// =============================================================
// Testbench
// =============================================================
module tb_requester;
    // ---------------- clock / reset ----------------
    logic PCLK = 0;
    logic PRESETn;
    always #5 PCLK = ~PCLK;

    // ---------------- CPU side ----------------
    logic [31:0] Addr, wData;
    logic        wReq, rReq;
    logic [ 3:0] wStrb;
    logic        PREADY;
    logic [31:0] rData;

    // ---------------- APB side ----------------
    logic        PEnable, PWRITE;
    logic [31:0] PAddr, PWdata;
    logic [ 3:0] PSTRB;
    logic PSel0, PSel1, PSel2, PSel3, PSel4, PSel5;
    logic [31:0] PRData0, PRData1, PRData2, PRData3, PRData4, PRData5;
    logic PReady0, PReady1, PReady2, PReady3, PReady4, PReady5;

    logic [5:0] psel;
    assign psel = {PSel5, PSel4, PSel3, PSel2, PSel1, PSel0};

    // ---------------- DUT ----------------
    requester dut (.*);

    // ---------------- completers ----------------
    // RAM: 1 wait, UART: 2 waits, others: PREADY tied high
    apb_slave_model #(.WAIT(1)) s_ram  (.PCLK, .PRESETn, .PSEL(PSel0), .PENABLE(PEnable), .PWRITE,
                                        .PADDR(PAddr), .PWDATA(PWdata), .PSTRB, .PRDATA(PRData0), .PREADY(PReady0));
    apb_slave_model #(.WAIT(0)) s_gpo  (.PCLK, .PRESETn, .PSEL(PSel1), .PENABLE(PEnable), .PWRITE,
                                        .PADDR(PAddr), .PWDATA(PWdata), .PSTRB, .PRDATA(PRData1), .PREADY(PReady1));
    apb_slave_model #(.WAIT(0)) s_gpi  (.PCLK, .PRESETn, .PSEL(PSel2), .PENABLE(PEnable), .PWRITE,
                                        .PADDR(PAddr), .PWDATA(PWdata), .PSTRB, .PRDATA(PRData2), .PREADY(PReady2));
    apb_slave_model #(.WAIT(0)) s_gpio (.PCLK, .PRESETn, .PSEL(PSel3), .PENABLE(PEnable), .PWRITE,
                                        .PADDR(PAddr), .PWDATA(PWdata), .PSTRB, .PRDATA(PRData3), .PREADY(PReady3));
    apb_slave_model #(.WAIT(0)) s_fnd  (.PCLK, .PRESETn, .PSEL(PSel4), .PENABLE(PEnable), .PWRITE,
                                        .PADDR(PAddr), .PWDATA(PWdata), .PSTRB, .PRDATA(PRData4), .PREADY(PReady4));
    apb_slave_model #(.WAIT(2)) s_uart (.PCLK, .PRESETn, .PSEL(PSel5), .PENABLE(PEnable), .PWRITE,
                                        .PADDR(PAddr), .PWDATA(PWdata), .PSTRB, .PRDATA(PRData5), .PREADY(PReady5));

    // ---------------- memory map ----------------
    localparam logic [31:0] BASE[6] = '{
        32'h1000_0000,  // RAM
        32'h2000_0000,  // GPO
        32'h2000_1000,  // GPI
        32'h2000_2000,  // GPIO
        32'h2000_3000,  // FND
        32'h2000_4000   // UART
    };
    localparam string NAME[6] = '{"RAM", "GPO", "GPI", "GPIO", "FND", "UART"};

    int errors = 0;

    // =============================================================
    // Protocol monitor (checked at negedge, when signals are stable)
    // =============================================================
    logic        hold;
    logic [31:0] p_addr, p_wdata;
    logic        p_write;
    logic [ 3:0] p_strb;
    logic [ 5:0] p_sel;

    always @(negedge PCLK) begin
        if (!PRESETn) begin
            hold <= 0;
        end else begin
            // only one PSEL at a time
            if (!$onehot0(psel)) begin
                $error("[%0t] more than one PSEL: %b", $time, psel);
                errors++;
            end
            // PSTRB must be 0 on reads
            if (|psel && !PWRITE && PSTRB != 4'b0000) begin
                $error("[%0t] PSTRB=%b on a read", $time, PSTRB);
                errors++;
            end
            // signals must not change during SETUP->ACCESS and wait cycles
            if (hold) begin
                if (PAddr !== p_addr || PWRITE !== p_write || PSTRB !== p_strb || psel !== p_sel ||
                    (p_write && PWdata !== p_wdata)) begin
                    $error("[%0t] APB signals changed during a transfer", $time);
                    errors++;
                end
            end
            hold    <= (|psel) && !(PEnable && PREADY);  // transfer continues next cycle
            p_addr  <= PAddr;
            p_wdata <= PWdata;
            p_write <= PWRITE;
            p_strb  <= PSTRB;
            p_sel   <= psel;
        end
    end

    // =============================================================
    // CPU model tasks (stall-style CPU: hold request until PREADY)
    // =============================================================
    task automatic wait_done();
        int n = 0;
        do begin
            @(negedge PCLK);
            n++;
            if (n > 50) begin
                $error("[%0t] timeout: PREADY never came", $time);
                errors++;
                return;
            end
        end while (!PREADY);
    endtask

    task automatic cpu_write(input logic [31:0] a, input logic [31:0] d,
                             input logic [3:0] s = 4'b1111);
        @(negedge PCLK);
        Addr = a; wData = d; wStrb = s; wReq = 1; rReq = 0;
        wait_done();
        @(negedge PCLK);
        wReq = 0;
    endtask

    task automatic cpu_read(input logic [31:0] a, output logic [31:0] d);
        @(negedge PCLK);
        Addr = a; wStrb = 4'b0000; rReq = 1; wReq = 0;
        wait_done();
        d = rData;                 // value in the PREADY cycle
        @(negedge PCLK);
        rReq = 0;
        $display("    read %h : PREADY cycle rData=%h, next cycle rData=%h", a, d, rData);
    endtask

    task automatic check(input string what, input logic [31:0] got, input logic [31:0] exp);
        if (got !== exp) begin
            $error("FAIL %s : got %h, expected %h", what, got, exp);
            errors++;
        end else begin
            $display("PASS %s : %h", what, got);
        end
    endtask

    // =============================================================
    // Tests
    // =============================================================
    logic [31:0] rd;

    initial begin
        Addr = 0; wData = 0; wReq = 0; rReq = 0; wStrb = 0;
        PRESETn = 0;
        repeat (3) @(negedge PCLK);
        PRESETn = 1;

        // ---- T1: write then read back on every completer ----
        $display("\n== T1: write / read every completer ==");
        for (int i = 0; i < 6; i++) begin
            cpu_write(BASE[i] + 32'h4, 32'hA5A5_0000 + i);
            cpu_read (BASE[i] + 32'h4, rd);
            check($sformatf("T1 %s", NAME[i]), rd, 32'hA5A5_0000 + i);
        end

        // ---- T2: byte stores with PSTRB (RAM) ----
        $display("\n== T2: sb x4 to RAM, then lw ==");
        cpu_write(BASE[0] + 32'h8, 32'h0000_0000);
        cpu_write(BASE[0] + 32'h8, {4{8'h11}}, 4'b0001);
        cpu_write(BASE[0] + 32'h9, {4{8'h22}}, 4'b0010);
        cpu_write(BASE[0] + 32'hA, {4{8'h33}}, 4'b0100);
        cpu_write(BASE[0] + 32'hB, {4{8'h44}}, 4'b1000);
        cpu_read (BASE[0] + 32'h8, rd);
        check("T2 sb", rd, 32'h4433_2211);

        // ---- T3: request is a 1-cycle pulse, then CPU changes Addr/wData ----
        $display("\n== T3: 1-cycle pulse write ==");
        @(negedge PCLK);
        Addr = BASE[3] + 32'hC; wData = 32'hCAFE_0001; wStrb = 4'b1111; wReq = 1; rReq = 0;
        @(negedge PCLK);
        wReq = 0; Addr = BASE[5]; wData = 32'h0;   // CPU moves on
        wait_done();
        cpu_read(BASE[3] + 32'hC, rd);
        check("T3 pulse write", rd, 32'hCAFE_0001);

        // ---- T4: unmapped address must not hang ----
        $display("\n== T4: unmapped address ==");
        cpu_read(32'h3000_0000, rd);
        check("T4 unmapped read returns 0", rd, 32'h0);

        // ---- result ----
        $display("\n==============================");
        if (errors == 0) $display(" ALL TESTS PASSED");
        else             $display(" %0d ERROR(S)", errors);
        $display("==============================\n");
        $finish;
    end
endmodule

// module tb_rv32i ();
//     import rv32i_pkg::*;
//     logic clk = 0;
//     logic rst = 1;
//     rv32i dut (
//         .clk(clk),
//         .rst(rst)
//     );
//     opcode_e      opcode_name;
//     instr_rtype_e alu_op_name;
//     always #5 clk = ~clk;
// `ifdef VCS
//     initial begin
//         $fsdbDumpfile("novas.fsdb");
//         $fsdbDumpvars(0, tb_rv32i,"+all");
//     end
// `endif

//     // assign opcode_name = opcode_e'(dut.U_RV32I_CPU.instr[6:0]);
//     // assign alu_op_name = instr_rtype_e'(dut.U_RV32I_CPU.alu_control);
//     initial begin
//         #10;
//         rst = 0;
//         // #10;
//         // rst = 0;
//         #4000;
//         $finish;
//     end
// endmodule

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
