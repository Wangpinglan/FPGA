module data(
input   wire            pclk    ,
input   wire            rst_n   ,
input   wire    [15:0]  X       , 
input   wire    [15:0]  Y       , 
output  wire    [15:0]  DATA_RGB
);
parameter   H_Addr  = 640,
            V_Addr  = 480;

parameter   SIZEx = 90*2,
            SIZEy = 50*2;

parameter a=45;
parameter b=25;            
//rom
reg  [12:0] addr;
wire [15:0] data;

//起点坐标
wire [15:0] data_x;
wire [15:0] data_y;

assign data_x =100;
assign data_y =100;

//有效范围
wire flag;

assign flag =(X >= data_x && X<data_x+SIZEx && Y >= data_y && Y <data_y+SIZEy);

// wire [23:0] in_x;
// wire [23:0] in_y;
// wire  in_circle;//圆有效范围使能

// assign in_x =( X > 145) ? (X - 145)**2 : (145 - X)**2;
// assign in_y =( Y > 125) ? (Y - 125)**2 : (125 - Y)**2; 

// assign in_circle = in_x + in_y <= 25**2;

// assign in_circle = in_x * b**2 + in_y * a**2 <= (a**2) * (b**2);

//(dx * dx * B * B + dy * dy * A * A) <= (A * A * B * B)
//(dx * dx )+(dy * dy) <= r*r

//2整次方
//wire [15:0] datar_x,datar_y;
//assign datar_x = (flag) ?(X - data_x) :0;
//assign datar_y = (flag) ?(Y - data_y ):0;
//assign addr={datar_y,datar_x};

//Y放大倍数计数
reg [3:0] numr;
always@(posedge pclk)
if(!rst_n)
    numr<=0;
else if(Y >= data_y && Y <data_y+SIZEy)begin
    if(X >= H_Addr - 1)begin
        if(numr == 1)
            numr<=0;
        else
            numr<=numr+1;
    end
end
else if(Y >= V_Addr - 1)
    numr<=0;


//X 的放大
always@(posedge pclk)
if(!rst_n)
	addr<=0;
else if (X>= H_Addr-1 && Y>=V_Addr-1 )
	addr<=0;			
else if(flag && X%2==1)
	addr<=addr+1;
else if(X >= H_Addr - 1 && Y >= data_y && Y <data_y+SIZEy && numr==0)
    addr<=addr - SIZEx/2;
else 
	addr<=addr;
	






reg [15:0] data_reg;
assign DATA_RGB=data_reg;



rom	rom_inst (
	.address ( addr ),
	.clock ( pclk ),
	.q ( data )
	);





always@(posedge pclk)
if(!rst_n)
    data_reg<=0;
else if(flag)    
    data_reg<=data; 	 
else
    data_reg<=0;



    

endmodule