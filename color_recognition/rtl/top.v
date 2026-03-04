module top(
input   wire            clk    ,
input   wire            rst_n   ,
output  wire            HSYNC   ,
output  wire            VSYNC   ,
output  wire    [15:0]  DATA_RGB
);
//pll
wire    pclk;
wire    locked;
//data
wire            flag   ;
wire            flag1  ;
wire    [15:0]  data565;
//vge
wire            DE ;
wire    [15:0]  X  ;
wire    [15:0]  Y  ;

pll	pll_inst (
	.areset ( !rst_n ),
	.inclk0 ( clk),
	.c0 ( pclk ),
	.locked ( locked )
	);

data2 data2_u(
.  pclk    (pclk   ),
.  rst_n   (rst_n  ),
.  X       (X      ), 
.  Y       (Y      ), 
.  flag    (flag   ),//放大2倍
.  flag1   (flag1  ),//原
.  data565 (data565)
);
vga vga_u(
.   pclk    (pclk   ),
.   rst_n   (locked ),
.   HSYNC   (HSYNC  ),
.   VSYNC   (VSYNC  ),
.   DE      (DE     ),
.   X       (X      ),
.   Y       (Y      ) 
);  

gray gray_u(
.	 pclk    (pclk    ),
.	 rst_n   (rst_n   ),
.	 flag    (flag    ),
.	 flag1   (flag1   ),
.	 data565 (data565 ),
.	 DATA_RGB(DATA_RGB)
);



endmodule