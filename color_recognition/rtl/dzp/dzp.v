module dzp (
input   wire  			clk       ,
input   wire 			rst_n     ,
input   wire  			start     ,
input	wire			vaild		,
//input   wire            flag    ,
input   wire  [23:0]	data     ,
output  reg  			MT_IN     ,
output  reg  			done_bety  ,
output  reg 			done  
);

// parameter data = 24'hff_00_00;
parameter T = 280 * 50 ;
parameter T0H = 15 ,
          T0L = 45 ,
          T1H = 30 ,
          T1L = 30 ;

reg [23:0] data_reg;
reg [13:0] cnt;
reg [7:0] cnt_bit;
reg [7:0] cnt_bety;
// reg vaild;

localparam IDLE   =  1 ,
           START  =  2 ,
           DATA0  =  3 ,
           DATA1  =  4 ,
           ACK    =  5 ,
           ACK1   =  6 ,
           STOP   =  7 ;

reg [3:0] cur_state ,next_state;

always @(posedge clk) 
if(!rst_n)
    cur_state<=IDLE;
else
    cur_state<=next_state;


always@(*)
case(cur_state)
    IDLE    :begin
        if(start  ||  vaild )
            next_state = START;
        else
            next_state = cur_state;
    end

    START   :begin
        if(data_reg[23]==0)
            next_state =DATA0;
        else if (data_reg[23]==1)
            next_state = DATA1;
        else
            next_state = cur_state;
    end

    DATA0   :begin
        if(cnt == 60)
            next_state = ACK;
        else
            next_state = cur_state;
    end
    DATA1   :begin
        if(cnt == 60)
            next_state = ACK;
        else
            next_state = cur_state;
    end
    ACK     :begin
        if(cnt_bit == 23)
            next_state =ACK1;
        else 
            next_state =START;
    end
    ACK1    :begin
        if(cnt_bit == 63)
            next_state =STOP;
        else 
            next_state =IDLE;
    end
    STOP    :begin
        if(cnt==T)
            next_state =IDLE;
        else
            next_state =cur_state;
    end
    default:next_state =IDLE;
endcase




always@(posedge clk)
if (!rst_n)begin
    MT_IN    <=0; 
    done_bety <=0;
    done     <=0;
    data_reg <=0;
    cnt      <=0;
    cnt_bit  <=0;    
    cnt_bety <=0;
    
    // vaild    <=0;
end
else
    case(cur_state)
        IDLE    :begin
            MT_IN    <=0; 
            done_bety <=0;
            done     <=0;
            if(start || vaild)
                data_reg<=data;
            // else
            //     data_reg<=data_reg;
            cnt      <=0;
            cnt_bit  <=0; 
            // cnt_bety <=cnt_bety;
            
            // vaild    <=0;
        end

        START   :begin
                MT_IN    <=0; 
                done_bety <=0;
                done     <=0;
                // data_reg <=data_reg;
                cnt      <=0;
                // cnt_bit  <=cnt_bit;
                // cnt_bety <=cnt_bety;
                // vaild    <=0;
        end
        DATA0   :begin
            if(cnt<=T0H)
                MT_IN <= 1;
            else
                MT_IN <= 0;

                done_bety <=0;
                done     <=0;

                // data_reg <=data_reg;

                if(cnt == 60)
                    cnt <= 0;
                else
                    cnt <= cnt + 1;
                // cnt_bit  <=cnt_bit;
                // cnt_bety <=cnt_bety;
                // vaild    <=0;
        end
        DATA1   :begin
            if(cnt<=T1H)
                MT_IN <= 1;
            else
                MT_IN <= 0;

                done_bety <=0;
                done     <=0;

                // data_reg <=data_reg;

                if(cnt == 60)
                    cnt <= 0;
                else
                    cnt <= cnt + 1;
                // cnt_bit  <=cnt_bit;
                // cnt_bety <=cnt_bety;
                // vaild    <=0;
        end

        ACK     :begin
            MT_IN    <=0; 
            done_bety <=0;
            done     <=0;
            
            data_reg <={data_reg[22:0],data_reg[23]};

            cnt      <=0;
            cnt_bit  <=cnt_bit+1;  
            // cnt_bety <=cnt_bety;
            // vaild    <=0;
        end


        ACK1    :begin
            MT_IN    <=0; 
            done_bety <=1;
            done     <=0;

            data_reg <={data_reg[22:0],data_reg[23]};
            cnt      <=0;
            cnt_bit  <=0;

            cnt_bety <= cnt_bety + 1;    
            // vaild    <=0;
        end

        STOP    :begin
        MT_IN    <=0; 
        done_bety <=0;
        done     <=1;

        data_reg <=0;
        
        if(cnt == T)
            cnt <=0;
        else
            cnt <= cnt+1;
        cnt_bit  <=0;    
        cnt_bety <=0;
        // vaild    <=0;
       
        end
        default:begin
        MT_IN    <=0; 
        done_bety <=0;
        done     <=0;
        data_reg <=0;
        cnt      <=0;
        cnt_bit  <=0;    
        cnt_bety <=0;
        // vaild    <=0;
        end
    endcase

endmodule