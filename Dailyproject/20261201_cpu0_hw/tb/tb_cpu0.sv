module tb_cpu0();
logic [31:0]out;
logic clk =0;
logic rst =1;
dedicated_cpu0 dut(.*);
always #5 clk = ~clk;
initial begin
	$fsdbDumpfile("wave.fsdb");
	$fsdbDumpvars(0,tb_cpu0);
end
initial begin
	#10;
	rst = 0;
#1000;
$display("out = %d",out);
$finish;

end
endmodule
