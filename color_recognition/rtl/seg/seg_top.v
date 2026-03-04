module  seg_top(
input   wire             clk     ,
input   wire             rst_n   ,
input   wire     [6:0]   num_h   ,//23
input   wire     [6:0]   num_f   ,//59
input   wire     [6:0]   num_s   ,//59
output   wire    [7:0]   dig     ,//0--9
output   wire    [5:0]   sel


);

//动态显示123456

wire    [3:0]   num_in; //ctrl
wire    [7:0]   num_out;//show

assign  dig = num_out;

ctrl_seg ctrl_seg_u(
.   clk     (clk    ),
.   rst_n   (rst_n  ),
.   num_h   (num_h  ),
.   num_f   (num_f  ),
.   num_s   (num_s  ),
.   sel     (sel    ),//0--9
.   num_in  (num_in )
);

show    show_u(
. num_in    (num_in),//0--
. num_out   (num_out)
);

endmodule