`timescale 1ns / 1ps

module instruction_mem (
    input  logic [31:0] instr_addr,
    output logic [31:0] instr
);

    logic [31:0] instr_rom[0:127];

    initial begin
		`ifdef SIM_DEBUG
        // // for testbench stimuls

        // // instruction
        // //R-type
        // // x7 = x5 + x6
        // // funct7  : rs2  : rs1 :funct3:rd:opcoed
        // // 0000000, 00110, 00101, 000, 00111, 0110011
        // instr_rom[0]  = 32'h006283b3;
        // // x8 = x5 - x6
        // // 0100000 : 00110 : 00101 : 000 : 01000 : 0110011
        // instr_rom[1]  = 32'h40628433;
        // // x9 = x2 ^ x8
        // // 0000000 : 01000 : 00010 : 100 : 01001 : 0110011
        // instr_rom[2]  = 32'h008144B3;
        // // x10 = x2 << x31
        // instr_rom[3]  = 32'h01f09533;
        // // x11 = x10 >>> x4
        // instr_rom[4]  = 32'h404555b3;
        // // x12 = x4 >>> x2
        // instr_rom[5]  = 32'h40225633;
        // // stype
        // // M[x3 + 9] = x11, mem addr : 12
        // instr_rom[6]  = 32'h00b1a4a3;
        // // IL type
        // //rd = M[rs1 + imm][31:0]
        // instr_rom[7]  = 32'h0091A603;
        // // B type BEQ
        // // if(x4==x3)imm =-8
        // instr_rom[8]  = 32'h0091a603;

        // instr_rom[9]  = 32'h2000_1797;
        // instr_rom[10] = 32'hfe320ce3;
		// //nop
		// //ADDI x0,x0,0
        // // instr_rom[11] = 32'h0000_13;
        // // instr_rom[12] = 32'h0000_13;
        // // instr_rom[13] = 32'hfe320ce3;
        // // instr_rom[14] = 32'hfe321ae3;
        //         // [11] PC=44 : jal x1, +8      -> PC 52, x1 = 48
        // instr_rom[11] = 32'h008000ef;
        // // [12] PC=48 : jal x0, 0       -> 제자리 무한루프 (halt 용도)
        // instr_rom[12] = 32'h0000006f;
        // // [13] PC=52 : jalr x0, 0(x1)  -> PC = x1 = 48 로 복귀
        // instr_rom[13] = 32'h00008067;
        // // [14]는 이제 도달하지 않음

        // // x13 = x8 >> x2  (SRL)
        // // 0000000 : 00010 : 01000 : 101 : 01101 : 0110011
        // //instr_rom[6] = 32'h002456B3;
        // // x14 = x8 >>> x2  (SRA)
        // // 0100000 : 00010 : 01000 : 101 : 01110 : 0110011
        // //instr_rom[7] = 32'h40245733;
        // // x15 = (x8 < x5) ? 1 : 0  (SLT, signed)
        // // 0000000 : 00101 : 01000 : 010 : 01111 : 0110011
        // //instr_rom[8] = 32'h005427B3;
        // // x16 = (x8 < x5) ? 1 : 0  (SLTU, unsigned)
        // // 0000000 : 00101 : 01000 : 011 : 10000 : 0110011
        // //instr_rom[9] = 32'h00543833;


                // [0]  PC=00 : addi x1, x0, 5       I    -> x1 = 5
        instr_rom[0]  = 32'h00500093;
        // [1]  PC=04 : addi x2, x0, 3       I    -> x2 = 3
        instr_rom[1]  = 32'h00300113;
        // [2]  PC=08 : add  x3, x1, x2      R    -> x3 = 8
        instr_rom[2]  = 32'h002081B3;
        // [3]  PC=0C : sub  x4, x1, x2      R    -> x4 = 2
        instr_rom[3]  = 32'h40208233;
        // [4]  PC=10 : sw   x3, 0(x0)       S    -> M[0] = 8   (4 cycle)
        instr_rom[4]  = 32'h00302023;
        // [5]  PC=14 : lw   x5, 0(x0)       IL   -> x5 = 8     (5 cycle)
        instr_rom[5]  = 32'h00002283;
        // [6]  PC=18 : beq  x3, x5, +8      B    -> taken, PC = 0x20
        instr_rom[6]  = 32'h00518463;
        // [7]  PC=1C : addi x6, x0, 99      skip -> x6 = 0 이어야 함
        instr_rom[7]  = 32'h06300313;
        // [8]  PC=20 : lui  x7, 0x12345     LUI  -> x7 = 0x12345000
        instr_rom[8]  = 32'h123453B7;
        // [9]  PC=24 : auipc x8, 1          AUIPC-> x8 = 0x00001024
        instr_rom[9]  = 32'h00001417;
        // [10] PC=28 : jal  x9, +8          J    -> x9 = 0x2C, PC = 0x30
        instr_rom[10] = 32'h008004EF;
        // [11] PC=2C : addi x10, x0, 77     skip -> x10 = 0 이어야 함
        instr_rom[11] = 32'h04D00513;
        // [12] PC=30 : addi x11, x0, 1      I    -> x11 = 1
        instr_rom[12] = 32'h00100593;
        // [13] PC=34 : jal  x0, 0           halt (무한 루프)
        instr_rom[13] = 32'h0000006F;
		`endif
		`ifdef SIM_ROM
		$readmemh("./rtl/rv32i_instr.rom",instr_rom);
		`endif
    end

    assign instr = instr_rom[instr_addr[9:2]];
endmodule
