`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////

module tb_rv32i ();
    import rv32i_pkg::*; 
    logic clk = 0;
    logic rst = 1;
    rv32i_top dut (
        .clk(clk),
        .rst(rst)
    );
    always #5 clk = ~clk;
`ifdef VCS
initial begin
        $fsdbDumpfile("novas.fsdb");
        $fsdbDumpvars(0,tb_rv32i);
end
`endif
    // assign opcode_name = opcode_e'(dut.U_RV32I_CPU.instr[6:0]);
    // assign alu_op_name = instr_rtype_e'(dut.U_RV32I_CPU.alu_control);
    initial begin
        #10;
        rst = 0;
        #15000;
        $finish;
    end
endmodule
