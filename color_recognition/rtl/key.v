module key(
    input   wire    clk,
    input   wire    rst_n,
    input   wire    key,
    output  reg     key_out
);

parameter   delay = 100_000;
reg [16:0]cnt ;
always@(posedge clk)
if(!rst_n)
    cnt<=0;
else if (key==0)begin
    if(cnt==delay-1)
        cnt<=cnt;
    else
        cnt<=cnt+1;
end
else    
    cnt<=0;

always@(posedge clk)
if(!rst_n)
    key_out<=0;
else if(cnt==delay-2)
    key_out<=1;
else
    key_out<=0;

endmodule
