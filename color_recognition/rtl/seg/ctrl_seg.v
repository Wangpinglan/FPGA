module ctrl_seg(
input   wire            clk     ,
input   wire            rst_n   ,
input   wire    [6:0]   num_h   ,//23
input   wire    [6:0]   num_f   ,//59
input   wire    [6:0]   num_s   ,//59
output  reg     [5:0]   sel     ,
output  reg     [3:0]   num_in  

);
//1.位选
//2.译码数值

wire [3:0] num_hh;
wire [3:0] num_hl;
wire [3:0] num_fh;
wire [3:0] num_fl;
wire [3:0] num_sh;
wire [3:0] num_sl;


assign num_hh = num_h/10;
assign num_hl = num_h%10;
assign num_fh = num_f/10;
assign num_fl = num_f%10;
assign num_sh = num_s/10;//shi
assign num_sl = num_s%10;//ge



parameter   S1 = 6'B000001,
            S2 = 6'B000010,
            S3 = 6'B000100,
            S4 = 6'B001000,
            S5 = 6'B010000,
            S6 = 6'B100000;
            
parameter delay =50_000;//1ms
reg [15:0] cnt;
reg [5:0] cur_state,next_state;


always@(posedge clk)
if(!rst_n)
    cur_state<=S1;
else
    cur_state<=next_state;


always@(*)
case (cur_state)
    S1:begin
        if(cnt== delay -1)
            next_state =S2;
        else
            next_state =cur_state;
    end

    S2:begin
        if(cnt== delay -1)
            next_state =S3;
        else
            next_state =cur_state;
    end

    S3:begin
        if(cnt== delay -1)
            next_state =S4;
        else
            next_state =cur_state;
    end
    S4:begin
        if(cnt== delay -1)
            next_state =S5;
        else
            next_state =cur_state;
    end
    S5:begin
        if(cnt== delay -1)
            next_state =S6;
        else
            next_state =cur_state;
    end
    S6: begin
        if(cnt== delay -1)
            next_state =S1;
        else
            next_state =cur_state;
    end
    default: next_state =S1;
endcase


//cnt
always@(posedge clk)
if(!rst_n)
    cnt<=0;
else if(cnt== delay -1)
    cnt<=0;
else
    cnt<=cnt+1;

//sel   
//num_in

always@(posedge clk)
if(!rst_n)begin//全亮为0
    sel   <=0;
    num_in<=0;
end
else
    case(cur_state)
        S1:begin//
            sel   <=6'b011_111;//
            num_in<=num_sl;//个
        end

        S2:begin
            sel   <=6'b101_111;
            num_in<=num_sh;//十
        end
        
        S3:begin
            sel   <=6'b110_111;
            num_in<=num_fl;//百
        end

        S4:begin
            sel   <=6'b111_011;
            num_in<=num_fh;
        end

        S5:begin
            sel   <=6'b111_101;
            num_in<=num_hl;
        end

        S6:begin
            sel   <=6'b111_110;
            num_in<=num_hh;
        end
        default:begin//全亮为0
            sel   <=0;
            num_in<=0;
        end
    endcase


endmodule