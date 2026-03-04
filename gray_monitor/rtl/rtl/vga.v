module vga(
input   wire            pclk    ,//像素时钟
input   wire            rst_n   ,
output  wire            HSYNC   ,
output  wire            VSYNC   ,
output  wire            DE      ,//数据有效
output  wire    [15:0]  X       ,
output  wire    [15:0]  Y       
);

parameter   H_Total =   800   ,
            H_Addr  =   640   ,
            H_Left  =   8     ,
            H_Back  =   40    ,
            H_Sync  =   96    ,
            H_Front =   8     ,
            H_Right =   8     ;


parameter   V_Total  =   525,
            V_Addr   =   480,
            V_Top    =   8  ,
            V_Back   =   25 ,
            V_Sync   =   2  ,
            V_Front  =   2  ,
            V_bottom =   8  ;


reg [15:0] cnt_h,cnt_v;


always @(posedge pclk) 
if(!rst_n)
    cnt_h<=0;
else if(cnt_h == H_Total -1)
    cnt_h<=0;
else
    cnt_h<=cnt_h+1;

	 
always @(posedge pclk) 
if(!rst_n)
    cnt_v<=0;
else if(cnt_h == H_Total -1)begin
    if(cnt_v == V_Total -1)
        cnt_v<=0;
    else
        cnt_v<=cnt_v +1;
end
else
    cnt_v<=cnt_v;



assign  HSYNC   =   ( cnt_h <   H_Sync) ?1:0;
assign  VSYNC   =   ( cnt_v <   V_Sync) ?1:0;
assign  DE      =   ( cnt_h >  (H_Sync + H_Back + H_Left -1) && cnt_h <= (H_Sync + H_Back + H_Left + H_Addr -1)
                    && (cnt_v >(V_Sync + V_Back + V_Top - 1) && cnt_v <= (V_Sync + V_Back + V_Top + V_Addr - 1)));
assign  X = (DE) ? (cnt_h - (H_Sync + H_Back + H_Left)) :0;
assign  Y = (DE) ? (cnt_v - (V_Sync + V_Back + V_Top)) :0;

endmodule