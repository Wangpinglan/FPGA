`timescale 1ps/1ps
//时间尺度
module tb();
reg clk;
reg rst_n;
wire [3:0] led;
//例化
flowingLed flowingLed_u(
.   clk (clk),
.   rst_n (rst_n),
.   led (led)
);
always #10 clk=~clk;
initial begin
    clk = 0;
    rst_n = 0;
#100
    rst_n = 1;

end
endmodule