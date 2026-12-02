module tb_cpu2();
logic [31:0]out;
logic clk =0;
logic rst =1;
dedicated_cpu2 dut(.*);
always #5 clk = ~clk;
initial begin
	$fsdbDumpfile("wave.fsdb");
	$fsdbDumpvars(0,tb_cpu2);
end
initial begin
	#10;
	rst = 0;
#400;
$display("out = %d",out);
$finish;

end
endmodule
