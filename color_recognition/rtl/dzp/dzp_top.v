module dzp_top(
input   wire            clk         ,
input   wire            rst_n       ,
input   wire    [23:0]  data_RGB    ,
input   wire            cmd_vaild   ,
output  wire            MT_IN 
);

//ctrl
wire            start       ;
wire            vaild       ;
wire    [23:0]  data        ;
//dzp
wire            done_bety   ;
wire            done        ;


ctrl_dzp    ctrl_dzp_u(
.   clk         (clk        ),
.   rst_n       (rst_n      ),
.   done_bety   (done_bety  ),
.   data_RGB    (data_RGB   ),
.   cmd_vaild   (cmd_vaild  ),
.   start       (start      ),
.   vaild       (vaild      ),
.   data        (data       )
);


dzp dzp_u(
.       clk         (clk        ),
.       rst_n       (rst_n      ),
.       start       (start      ),
.       vaild       (vaild      ),
.       data        (data       ),
.       MT_IN       (MT_IN      ),
.       done_bety   (done_bety  ),
.       done        (done       )

);
endmodule