module keyDebouncing(
    input wire clk,
    input wire rst_n,
    input wire key,
    output reg key_out
);

parameter s1 = 4'b0001;
parameter s2 = 4'b0010;
parameter s3 = 4'b0100;
parameter s4 = 4'b1000;

reg [3:0] cur_state,next_state;
parameter delay=10_000_000;
reg [26:0] cnt;
always @(posedge clk) begin
    if(!rst_n)
    cur_state<=s1;
    else
    cur_state<=next_state;
end

always @(*) begin
    case (cur_state)
        s1:begin
            if (key==0) 
            next_state=s2;
            else
            next_state=s1;            
        end 
        s2:begin
            if (key==1)
            next_state=s1;
            else if(cnt==delay-1)
            next_state=s3;
            else
            next_state=s2;
        end
        s3:next_state=s4;
        s4:begin
            if(key==1)
            next_state=s1;
            else
            next_state=s4;
        end
        default: next_state=s1;
    endcase
end

always @(posedge clk) begin
    if(!rst_n)begin
        cnt<=0;
        key_out<=0;
    end
    else
    case (cur_state)
        s1: begin
            cnt<=0;
            key_out<=0;
        end
        s2:begin
            cnt<=cnt+1;
            key_out<=0;
        end
        s3:begin
            cnt<=0;
            key_out<=1;
        end
        s4:begin
            cnt<=0;
            key_out<=0;
        end 
        default:begin
            cnt<=0;
            key_out<=0;
        end 
    endcase
end
endmodule
