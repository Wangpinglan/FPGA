module gray (
input   wire        pclk,
input   wire        rst_n,
input   wire        flag,
input   wire        flag1,
input   wire [15:0] data565,
output  reg  [15:0] DATA_RGB
);
wire    [23:0]  data888;
assign data888  = {data565[15:11],3'b0,data565[10:5],2'b0,data565[4:0],3'b0};
reg [2:0] flag_reg;
reg [2:0] flag1_reg;

//加权，乘法-----------1
reg [15:0] Y_R,Y_G,Y_B;
always @(posedge pclk)
if(!rst_n) begin
    Y_R<=0;
    Y_G<=0;
    Y_B<=0;
end
else begin
    Y_R<= 77 *data888[23:16];
    Y_G<= 150*data888[15:8];
    Y_B<= 29 *data888[7:0];
end

//求和------------------2
reg [15:0] Y_temp;
always @(posedge pclk)
if(!rst_n)
    Y_temp<=0;
else
    Y_temp<=Y_R +Y_G +Y_B;

//缩位-----------------3
reg     [7:0]  data_gray;
always @(posedge pclk)
if(!rst_n)
    data_gray = 0;
else
    data_gray = Y_temp[15:8];


always @(posedge pclk)
if(!rst_n)begin
    flag_reg    <=0;
    flag1_reg   <=0;

end
else begin
    flag_reg    <={flag_reg [1:0],flag };
    flag1_reg   <={flag1_reg[1:0],flag1};

end





always @(posedge pclk)
if(!rst_n)
    DATA_RGB<=0;
else if(flag)
    DATA_RGB<=data565;
else if(flag1_reg[2])
    DATA_RGB<={data_gray[7:3],data_gray[7:2],data_gray[7:3]};
else
    DATA_RGB<=0;


endmodule