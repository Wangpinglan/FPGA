module ctrl_dzp(
input   wire            clk         ,
input   wire            rst_n       ,
input   wire            done_bety   ,
input   wire    [23:0]  data_RGB    ,
input   wire            cmd_vaild   ,
output  reg             start       ,
output  reg             vaild       ,
output  reg    [23:0]   data
);

reg [23:0]  data_t[63:0];
reg [7:0]   cnt_bety    ;
reg         vaild_reg   ;
reg [23:0]  data_reg    ;


// always@(posedge clk)begin

//     data_t[0]<=24'h000000;data_t[1]  <=24'h002000;data_t[2] <=24'h002000;data_t[3] <=24'h002000;data_t[4] <=24'h002000;data_t[5] <=24'h002000;data_t[6] <=24'h002000;data_t[7] <=24'h000000;
//     data_t[8]<=24'h000000;data_t[9]  <=24'h002000;data_t[10]<=24'h002000;data_t[11]<=24'h002000;data_t[12]<=24'h002000;data_t[13]<=24'h002000;data_t[14]<=24'h002000;data_t[15]<=24'h000000;
//     data_t[16]<=24'h000000;data_t[17]<=24'h000000;data_t[18]<=24'h000000;data_t[19]<=24'h002000;data_t[20]<=24'h002000;data_t[21]<=24'h000000;data_t[22]<=24'h000000;data_t[23]<=24'h000000;
//     data_t[24]<=24'h000000;data_t[25]<=24'h000000;data_t[26]<=24'h000000;data_t[27]<=24'h002000;data_t[28]<=24'h002000;data_t[29]<=24'h000000;data_t[30]<=24'h000000;data_t[31]<=24'h000000;
//     data_t[32]<=24'h000000;data_t[33]<=24'h000000;data_t[34]<=24'h000000;data_t[35]<=24'h002000;data_t[36]<=24'h002000;data_t[37]<=24'h000000;data_t[38]<=24'h000000;data_t[39]<=24'h000000;
//     data_t[40]<=24'h000000;data_t[41]<=24'h000000;data_t[42]<=24'h000000;data_t[43]<=24'h002000;data_t[44]<=24'h002000;data_t[45]<=24'h000000;data_t[46]<=24'h000000;data_t[47]<=24'h000000;
//     data_t[48]<=24'h000000;data_t[49]<=24'h000000;data_t[50]<=24'h000000;data_t[51]<=24'h002000;data_t[52]<=24'h002000;data_t[53]<=24'h000000;data_t[54]<=24'h000000;data_t[55]<=24'h000000;
//     data_t[56]<=24'h000000;data_t[57]<=24'h000000;data_t[58]<=24'h000000;data_t[59]<=24'h002000;data_t[60]<=24'h002000;data_t[61]<=24'h000000;data_t[62]<=24'h000000;data_t[63]<=24'h000000;
// end



always @(posedge clk)
if(!rst_n)
    start<=0;
else if(cmd_vaild)
    start<=1;
else
    start<=0;

always @(posedge clk)
if(!rst_n)
    data_reg<=0;
else if(cmd_vaild)
    data_reg<=data_RGB;


///////////////1
//数据计数0-63
always@(posedge clk)
if(!rst_n)
    cnt_bety<=0;
else if(done_bety)begin
    if(cnt_bety==63)
        cnt_bety<=0;
    else
        cnt_bety<=cnt_bety+1;
end
else
    cnt_bety<=cnt_bety;



///////////////1
always@(posedge clk)
if(!rst_n)
    vaild_reg<=0;
else if(done_bety)
    vaild_reg<=1;
else    
    vaild_reg<=0;


/////////////////2
always @(posedge clk)
if(!rst_n)
    data<=0;
else    
    case(cnt_bety)
        cnt_bety:data<=data_reg;
        default:data<=0;
    
    endcase


////////////////2
always@(posedge clk)
if(!rst_n)
    vaild<=0;
else 
    vaild<=vaild_reg;


endmodule