module  data1(
input   wire            pclk    ,
input   wire            rst_n   ,
input   wire    [15:0]  X       ,
input   wire    [15:0]  Y       ,
output  wire    [15:0]  DATA_RGB
);
//移动方格(可替换圆，椭圆......)
parameter   H_Addr  = 640,
            V_Addr  = 480;

parameter   SIZE    = 200;//边长,圆的半径
parameter   delay   = 40*800*525;//10ms移动速度

reg [15:0] data_x,data_y;//首坐标
reg [15:0] data_reg;
reg [31:0] cnt;//速度寄存器
reg vector_x,vector_y ;//方向：0：左，上；1：右，下

assign  DATA_RGB = data_reg;


//速度计数
always@(posedge pclk)
if(!rst_n)
    cnt<=0;
else if(cnt == delay -1)
    cnt<=0;
else
    cnt<=cnt+1;

//控制方向
always@(posedge pclk)
if(!rst_n)begin
    vector_x <=1;//右
    vector_y <=1;//下
end
else begin
    if(X + SIZE >= H_Addr -1)
        vector_x<=0;//左
    else if(X <=0)
        vector_x<=1;//右

    if(Y + SIZE >= V_Addr -1)
        vector_y<=0;//上
    else if(Y <=0)
        vector_y<=1;//下
end


//控制方格移动  通过控制首坐标移动来控制方格移动
always@(posedge pclk)
if(!rst_n)begin
    data_x<=50;
    data_y<=50;
end
else begin
    if(vector_x == 1 && cnt == delay -1)
        data_x<=data_x+1;
    else if(vector_x == 0 && cnt == delay -1)
        data_x <=data_x -1;

    if(vector_y == 1 && cnt == delay -1)
        data_y<=data_y+1;
    else if(vector_y == 0 && cnt == delay -1)
        data_y <=data_y -1;

end

//动态的方格
always@(posedge pclk)
if(!rst_n)
    data_reg<=0;
else if(X > data_x && X <= data_x + SIZE && Y > data_y && Y <= data_y + SIZE)
    data_reg<= 16'h001F;    
else
    data_reg<=0;



endmodule