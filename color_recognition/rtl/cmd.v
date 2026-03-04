module cmd(
input   wire            clk         ,
input   wire            rst_n       ,
input   wire            key_out     ,
input   wire            done_send   ,//写数据的完成信号
input   wire     [7:0]  data_iic    ,//读数据
input   wire            done_recv   ,//读数据的完成信号
input   wire            done_iic    ,//iic工作结束
output  reg             start_iic   ,//开始信号
output  reg             worr        ,//读写方向：1.只有写（0） 2.只有读（1）  3. 写读（0）
output  reg     [7:0]   sendnum     ,//写的数据个数
output  reg     [7:0]   recvnum     ,//读的数据个数
output  reg     [7:0]   data_cmd    ,//写数据
output  reg     [23:0]  data_RGB    ,//颜色数据
output  reg     [15:0]  data_seg    ,//数码管的数据 
output  reg             cmd_vaild    //cmd数据有效   
);
//1.配置颜色识别模块 2.读取颜色数据 3.截取有效数据rgb 4.取出颜色分量最大值

localparam  IDLE  =1,  
            START =2,//00主控寄存器配置  06
            DELAY =3,//04   40    
            BANK  =4,//05   04  
            GL    =5,//0d  
            GM    =6,//0e  
            GH    =7,//0f  
            RL    =8,//10  
            RM    =9,//11
            RH    =10,//12  
            BL    =11,//13  
            BM    =12,//14  
            BH    =13,//15  
            CNT   =14,//25MS
            STOP  =15;    

reg [3:0] cur_state,next_state;
parameter delay = 50_0;//00*25;
reg [31:0] cnt;
reg [7:0] sendcnt;
reg [7:0] recvcnt;
reg     [23:0]  data_R      ;
reg     [23:0]  data_G      ;
reg     [23:0]  data_B      ;


//--------------------第一段--------------------//
always@(posedge clk)
if(!rst_n)
    cur_state<=IDLE;
else
    cur_state<=next_state;



always@(*)
case(cur_state)
    IDLE :begin
        if(key_out)
            next_state = START;
        else
            next_state =cur_state;
    end

    START:begin
        if(done_iic)
            next_state = DELAY;
        else
            next_state =cur_state;
    end

    DELAY:begin
        if(done_iic)
            next_state = BANK;
        else
            next_state =cur_state;
    end

    BANK :begin
        if(done_iic)
            next_state = GL;
        else
            next_state =cur_state;
    end

    GL   :begin
        if(done_iic)
            next_state = GM;
        else
            next_state =cur_state;
    end

    GM   :begin
        if(done_iic)
            next_state = GH;
        else
            next_state =cur_state;
    end

    GH   :begin
        if(done_iic)
            next_state = RL;
        else
            next_state =cur_state;
    end

    RL   :begin
        if(done_iic)
            next_state = RM;
        else
            next_state =cur_state;
    end

    RM   :begin
        if(done_iic)
            next_state = RH;
        else
            next_state =cur_state;
    end

    RH   :begin
        if(done_iic)
            next_state = BL;
        else
            next_state =cur_state;
    end

    BL   :begin
        if(done_iic)
            next_state = BM;
        else
            next_state =cur_state;
    end

    BM   :begin
        if(done_iic)
            next_state = BH;
        else
            next_state =cur_state;
    end

    BH   :begin
        if(done_iic)
            next_state = CNT;
        else
            next_state =cur_state;
    end

    CNT  :begin
        if(cnt == delay -1)
            next_state = STOP;
        else
            next_state =cur_state;
    end

    STOP :next_state = GL;
    
    default:next_state = IDLE;
endcase




always@(posedge clk)
if(!rst_n)begin
    start_iic   <=0;
    worr        <=0;
    sendnum     <=0;
    recvnum     <=0;
    sendcnt     <=0;
    recvcnt     <=0;
    data_cmd    <=0;
    data_R      <=0;
    data_G      <=0;
    data_B      <=0;
    cnt         <=0; 


end
else
    case(cur_state)
        IDLE :begin
            start_iic   <=0;
            worr        <=0;
            sendnum     <=0;
            recvnum     <=0;
            sendcnt     <=0;
            recvcnt     <=0;
            data_cmd    <=0;
            data_R      <=0;
            data_G      <=0;
            data_B      <=0;
            cnt         <=0; 
        end

        START:begin
            start_iic   <=1;
            worr        <=0;
            sendnum     <=2;
            recvnum     <=0;

            if(done_send)begin
                if(sendcnt == 1)
                    sendcnt     <=0;
                else
                    sendcnt     <=sendcnt+1;
            end

            recvcnt     <=0;

            if(sendcnt == 0)
                data_cmd    <=8'h00;
            else if(sendcnt == 1)
                data_cmd    <=8'h06;

            data_R      <=0;
            data_G      <=0;
            data_B      <=0;
            cnt         <=0; 
        end


        DELAY:begin
            start_iic   <=1;
            worr        <=0;
            sendnum     <=2;
            recvnum     <=0;

            if(done_send)begin
                if(sendcnt == 1)
                    sendcnt     <=0;
                else
                    sendcnt     <=sendcnt+1;
            end

            recvcnt     <=0;

            if(sendcnt == 0)
                data_cmd    <=8'h04;
            else if(sendcnt == 1)
                data_cmd    <=8'h40;

            data_R      <=0;
            data_G      <=0;
            data_B      <=0;
            cnt         <=0; 
        end

        BANK :begin
            start_iic   <=1;
            worr        <=0;
            sendnum     <=2;
            recvnum     <=0;

            if(done_send)begin
                if(sendcnt == 1)
                    sendcnt     <=0;
                else
                    sendcnt     <=sendcnt+1;
            end

            recvcnt     <=0;

            if(sendcnt == 0)
                data_cmd    <=8'h05;
            else if(sendcnt == 1)
                data_cmd    <=8'h04;

            data_R      <=0;
            data_G      <=0;
            data_B      <=0;
            cnt         <=0; 
        end

        GL   :begin
            start_iic   <=1;
            worr        <=0;
            sendnum     <=1;
            recvnum     <=1;
            sendcnt     <=0;
            recvcnt     <=0;
            data_cmd    <=8'h0d;
//            data_R      <=0;
            if(done_recv)
                data_G[7:0] <=data_iic;
//            data_B      <=0;
            cnt         <=0; 
        end

        GM   :begin
            start_iic   <=1;
            worr        <=0;
            sendnum     <=1;
            recvnum     <=1;
            sendcnt     <=0;
            recvcnt     <=0;
            data_cmd    <=8'h0e;
//            data_R      <=0;
            if(done_recv)
                data_G[15:8] <=data_iic;
//            data_B      <=0;
            cnt         <=0; 
        end

        GH   :begin
            start_iic   <=1;
            worr        <=0;
            sendnum     <=1;
            recvnum     <=1;
            sendcnt     <=0;
            recvcnt     <=0;
            data_cmd    <=8'h0f;
//            data_R      <=0;
            if(done_recv)
                data_G[23:16] <=data_iic;
//            data_B      <=0;
            cnt         <=0; 
        end

        RL   :begin
            start_iic   <=1;
            worr        <=0;
            sendnum     <=1;
            recvnum     <=1;
            sendcnt     <=0;
            recvcnt     <=0;
            data_cmd    <=8'h10;
            if(done_recv)
                data_R[7:0] <=data_iic;
            // data_G      <=0;
//            data_B      <=0;
            cnt         <=0; 
        end

        RM   :begin
            start_iic   <=1;
            worr        <=0;
            sendnum     <=1;
            recvnum     <=1;
            sendcnt     <=0;
            recvcnt     <=0;
            data_cmd    <=8'h11;
            if(done_recv)
                data_R[15:8] <=data_iic;
            // data_G      <=0;
//            data_B      <=0;
            cnt         <=0; 
        end

        RH   :begin
            start_iic   <=1;
            worr        <=0;
            sendnum     <=1;
            recvnum     <=1;
            sendcnt     <=0;
            recvcnt     <=0;
            data_cmd    <=8'h12;
            if(done_recv)
                data_R[23:16] <=data_iic;
            // data_G      <=0;
//            data_B      <=0;
            cnt         <=0; 
        end

        BL   :begin
            start_iic   <=1;
            worr        <=0;
            sendnum     <=1;
            recvnum     <=1;
            sendcnt     <=0;
            recvcnt     <=0;
            data_cmd    <=8'h13;
            // data_R      <=0;
            // data_G      <=0;
            if(done_recv)
                data_B[7:0] <=data_iic;
            cnt         <=0; 
        end

        BM   :begin
            start_iic   <=1;
            worr        <=0;
            sendnum     <=1;
            recvnum     <=1;
            sendcnt     <=0;
            recvcnt     <=0;
            data_cmd    <=8'h14;
            // data_R      <=0;
            // data_G      <=0;
            if(done_recv)
                data_B[15:8] <=data_iic;
            cnt         <=0; 
        end

        BH   :begin
            start_iic   <=1;
            worr        <=0;
            sendnum     <=1;
            recvnum     <=1;
            sendcnt     <=0;
            recvcnt     <=0;
            data_cmd    <=8'h15;
            // data_R      <=0;
            // data_G      <=0;
            if(done_recv)
                data_B[23:16] <=data_iic;
            cnt         <=0; 
        end

        CNT  :begin
            start_iic   <=0;
            worr        <=0;
            sendnum     <=0;
            recvnum     <=0;
            sendcnt     <=0;
            recvcnt     <=0;
            data_cmd    <=0;
            // data_R      <=data_R;
            // data_G      <=data_G;
            // data_B      <=data_B;
            if(cnt ==delay -1)
                cnt         <=0; 
            else
                cnt         <=cnt+1;
        end

        STOP :begin
            start_iic   <=0;
            worr        <=0;
            sendnum     <=0;
            recvnum     <=0;
            sendcnt     <=0;
            recvcnt     <=0;
            data_cmd    <=0;
            // data_R      <=data_R;
            // data_G      <=data_G;
            // data_B      <=data_B;
            cnt         <=0; 
        end

        default:begin
            start_iic   <=0;
            worr        <=0;
            sendnum     <=0;
            recvnum     <=0;
            sendcnt     <=0;
            recvcnt     <=0;
            data_cmd    <=0;
            data_R      <=0;
            data_G      <=0;
            data_B      <=0;
            cnt         <=0; 
        end
    endcase



//data_RGB 
//cmd_vaild
reg [15:0] data0;
reg [15:0] data1;
reg [15:0] data2;

always@(posedge clk)
if(!rst_n)
    cmd_vaild<=0;
else if(cur_state ==STOP)
    cmd_vaild<=1;
else
    cmd_vaild<=0;


always@(posedge clk)
if(!rst_n)
    data_RGB<=0;
else if(cur_state == CNT && cnt ==40)begin
    case(data0)
        data_R:data_RGB<={8'b0,data0[7:0],8'b0};
        data_G:data_RGB<={data0[7:0],16'b0};
        data_B:data_RGB<={16'b0,data0[7:0]};
			default:data_RGB<=0;
    endcase
    




    // if(data0 == data_R)
    //     data_RGB={8'b0,data0[7:0],8'b0};
    // else if(data0 == )
    //     data_RGB={data0[7:0],16'b0};
    // else if(data0 == data_B)
    //     data_RGB={16'b0,data0[7:0]};
end



always@(posedge clk)
if(!rst_n)begin
    data0<=0;
    data1<=0;
    data2<=0;
end
else if(cur_state == CNT )begin
    case(cnt)
        5:begin
            data0<=data_R;
            data1<=data_G;
            data2<=data_B;
        end

        10:begin
            if(data0 > data1)begin
                data0<=data0;
                data1<=data1;    
            end
            else  begin
                data0<=data1;
                data1<=data0;
            end
        end

        15:begin
            if(data0 > data2)begin
                data0<=data0;
                data2<=data2;    
            end
            else  begin
                data0<=data2;
                data2<=data0;
            end
        end

        20:begin
            if(data1 > data2)begin
                data1<=data1;
                data2<=data2;    
            end
            else  begin
                data1<=data2;
                data2<=data1;
            end
        end
        default:begin
            data0<=data0;
            data1<=data1;
            data2<=data2;
        end

    endcase

end


always@(posedge clk)
if(!rst_n)
    data_seg<=0;
else if(cur_state == CNT  && cnt ==40)
    data_seg<=data0;

endmodule