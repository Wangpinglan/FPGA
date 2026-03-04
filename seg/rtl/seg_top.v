module seg_top(
    input wire clk,
    input wire rst_n,
    output wire [7:0] dig,//段选
    output wire [5:0] sel//位选
);

wire [3:0] num_input;
wire [7:0] num_output;

assign dig = num_output;

show show_u(
.num_input (num_input),
.num_output (num_output)
);

ctrl ctrl_u(
.clk    (clk),
.rst_n  (rst_n),
.num_h  (23),
.num_f  (59),
.num_s  (59),
.sel    (sel),
.num_in (num_in)
);


endmodule