module flowingLed (
    input wire clk,
    input wire rst_n,
    output reg [3:0] led
);
//状态编码
parameter s1 = 4'b0001;
parameter s2 = 4'b0010;
parameter s3 = 4'b0100;
parameter s4 = 4'b1000; 
//时钟频率参数
parameter delay = 50_000_000;
//时钟计数器
reg [26:0] cnt;
//状态寄存器
reg [3:0] cur_state,next_state;
//计数
always @(posedge clk) begin
    if(!rst_n)
        cnt <= 0;
    else
        cnt <= cnt+27'd1	;
end
//描述现态，状态转移
always @(posedge clk) begin
    if(!rst_n)
        cur_state <= s1;
    else
        cur_state <= next_state;
end
//组合逻辑，描述次态，条件，状态转移规律
always @(*) begin
    case (cur_state)
        s1: if(cnt == delay-1)
                next_state = s2;
            else
                next_state = s1;
        s2: if(cnt == delay-1)
                next_state = s3;
            else
                next_state = s2;
        s3: if(cnt == delay-1)
                next_state = s4;
            else
                next_state = s3;
        s4: if(cnt == delay-1)
                next_state = s1;
            else
                next_state = s4;
        default:next_state = s1;
    endcase
	 led = cur_state;
end
endmodule