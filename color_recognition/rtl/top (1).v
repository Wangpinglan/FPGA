module  top(
input   wire            clk     ,
input   wire            rst_n   ,
input   wire            key     ,
output  wire    [7:0]   dig     ,
output  wire    [5:0]   sel     ,
output  wire            MT_IN   ,
inout   wire            sda     ,
inout   wire            scl 
);

//cmd
wire            start_iic;
wire            worr     ;
wire   [7:0]    sendnum  ;
wire   [7:0]    recvnum  ;
wire   [7:0]    data_cmd ;
wire   [23:0]   data_RGB ;
wire   [15:0]   data_seg ;
wire            cmd_vaild;

//iic
wire            done_send;
wire   [7:0]    data_out ;
wire            done_recv;
wire            done_iic ;

key key_u(
.  clk     (clk    ),
.  rst_n   (rst_n  ),
.  key     (key    ),
.  key_out (key_out)
);

cmd cmd_u   (
.   clk             (clk       ),
.   rst_n           (rst_n     ),
.   key_out         (key_out   ),
.   done_send       (done_send ),
.   data_iic        (data_out  ),
.   done_recv       (done_recv ),
.   done_iic        (done_iic  ),
.   start_iic       (start_iic ),
.   worr            (worr      ),
.   sendnum         (sendnum   ),    
.   recvnum         (recvnum   ),
.   data_cmd        (data_cmd  ),
.   data_RGB        (data_RGB  ),
.   data_seg        (data_seg  ),
.   cmd_vaild       (cmd_vaild )

);


iic iic_u(
.   clk         (clk      ),
.   rst_n       (rst_n    ),
.   start       (start_iic),//开始信号
.   worr        (worr     ),//读写方向：1.只写(0)，2.只读(1)，3.写读(0)
.   sendnum     (sendnum  ),//写的数据个数
.   recvnum     (recvnum  ),//读的数据个数
.   data_in     (data_cmd  ),//写数据
.   done_send   (done_send),//写数据的完成信号
.   data_out    (data_out ),//读数据
.   done_recv   (done_recv),//每读一次数据的 有效信号
.   done_iic    (done_iic ),  //iicz工作结束
.   sda         (sda      ),//数据线
.   scl         (scl      ) //时钟线  
);

seg_top seg_top_u(
.   clk     (clk   ),
.   rst_n   (rst_n ),
.   num_h   (data_seg/10000 ),//23
.   num_f   ((data_seg/100)%100 ),//59
.   num_s   (data_seg%100 ),//59
.   dig     (dig   ),//0--9
.   sel     (sel   )
);

dzp_top dzp_top_u(
.  clk         (clk      ),
.  rst_n       (rst_n    ),
.  data_RGB    (data_RGB ),
.  cmd_vaild   (cmd_vaild),
.  MT_IN       (MT_IN    )
);


endmodule