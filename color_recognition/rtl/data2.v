module data2(
input   wire            pclk    ,
input   wire            rst_n   ,
input   wire    [15:0]  X       , 
input   wire    [15:0]  Y       , 
output  wire            flag    ,//放大2倍
output  wire            flag1   ,//原
output  wire    [15:0]  data565
);
parameter   H_Addr  = 640,
            V_Addr  = 480;

parameter   SIZEx = 90*2,
            SIZEy = 50*2;   
// reg [15:0] data_reg;         
//rom
reg  [12:0] addr;
wire [15:0] data;

//起点坐标
wire [15:0] data_x;
wire [15:0] data_y;

assign data_x =50;
assign data_y =50;

//有效范围
//wire flag;
//wire flag1;

assign flag =(X >= data_x && X<data_x+SIZEx && Y >= data_y && Y <data_y+SIZEy);
assign flag1=(X >= 300 && X<300+SIZEx/2 && Y >= 300 && Y <300+SIZEy/2);

reg [15:0] data1;
 
//Y放大倍数计数
reg [3:0] numr;
always@(posedge pclk)
if(!rst_n)
    numr<=0;
else if(Y >= data_y && Y <data_y+SIZEy)begin
    if(X == 290)begin
        if(numr == 1)
            numr<=0;
        else
            numr<=numr+1;
    end
end
else if(Y == 290)
    numr<=0;


//X 的放大
always@(posedge pclk)
if(!rst_n)
	addr<=0;
else if (X>= H_Addr-1 && Y>=V_Addr-1 )
	addr<=0;	    
else if (X== 299 && Y==299 )
	addr<=0;	
else if(flag1  || (flag && X%2==1))		
    addr<=addr+1;
else if(X == 290 && Y >= data_y && Y <data_y+SIZEy && numr==0)
    addr<=addr - SIZEx/2;
else 
	addr<=addr;
	




// assign DATA_RGB=data_reg;



rom	rom_inst (
	.address ( addr ),
	.clock ( pclk ),
	.q ( data )
	);


assign data565 = data;


// always@(posedge pclk)
// if(!rst_n)
//     data_reg<=0;
// else if(flag1 || flag)    
//     data_reg<=data;     
// else
//     data_reg<=0;



    

endmodule