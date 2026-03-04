module 	led(
	input 	wire 		clk	 ,//50MHz
	input 	wire 	 	rst_n,//reset negetive复位信号下降沿有效
	output 	reg [3:0]	led //4个led灯
);


reg [25:0]	cnt;//计数器，计数0.2sx4=0.8s,10_000_000x4=40_000_000

//计数器模块
always@(posedge clk or negedge rst_n)begin
	if(!rst_n)begin
		cnt <= 26'd0;//复位的时候，计数器从0开始计数
	end 
	else if(cnt == 40_000_000 - 1)begin//从0开始计数，所以只记到39_999_999
		cnt <= 26'd0;
	end 
	else begin
		cnt = cnt + 1'd1;
	end 
end 

always@(posedge clk or negedge rst_n)begin
	if(!rst_n)begin
		led <= 4'b0000;//led灯高电平有效，低电平无效，1亮0不亮
	end 
	else if(cnt == 10_000_000 -1 )begin//0.2s时亮右边第一个led灯  
		led <= 4'b0001;
	end
	else if(cnt == 20_000_000 -1 )begin//0.4s时亮右边第二个led灯  
		led <= 4'b0010;
	end
	else if(cnt == 30_000_000 -1 )begin//0.6s时亮右边第三个led灯  
		led <= 4'b0100;
	end
	else if(cnt == 40_000_000 -1 )begin//0.8s时亮右边第四个led灯  
		led <= 4'b1000;
	end
	else begin
		led <= led;//否则让led为当前状态，可以不写
	end 
end 
endmodule 
