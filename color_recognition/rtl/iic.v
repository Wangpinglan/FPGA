module iic (
input   wire            clk         ,
input   wire            rst_n       ,
input   wire            start       ,//开始信号
input   wire            worr        ,//读写方向：1.只有写（0） 2.只有读（1）  3. 写读（0）
input   wire    [7:0]   sendnum     ,//写的数据个数
input   wire    [7:0]   recvnum     ,//读的数据个数
input   wire    [7:0]   data_in     ,//写数据
output  wire            done_send   ,//写数据的完成信号
output  reg     [7:0]   data_out    ,//读数据
output  wire            done_recv   ,//读数据的完成信号
output  wire            done_iic    ,//iic工作结束
inout   wire            sda         ,//数据线
inout   wire            scl          //时钟线
);
//---------------------------------信号定义----------------------------------//

//------------------参数定义---------------------------------//
parameter   sysclk = 50_000_000     ;//系统时钟
parameter   iicclk = 100_000        ;//iic的工作频率
parameter   delay  = sysclk/iicclk  ;//iic工作周期
parameter   MID    = delay/2        ;//  1/2
parameter   Q_MID  = delay/4        ;//  1/4
parameter   TQ_MID = MID + Q_MID    ;//  3/4
parameter   IDW    = 8'hA6          ;//器件的设备ID
parameter   IDR    = 8'hA7          ;//器件的设备ID

reg [8:0] cnt;//iic工作周期的计数
reg [3:0] cnt_bit;//数据bit个数的计数
reg       ack_falg;//应答信号的寄存器
reg       worr_reg;//方向的寄存器
reg [7:0] data_i_reg;//写数据寄存器
reg [7:0] sendcnt;//写的数据个数计数
reg [7:0] recvcnt;//读的数据个数计数




//------------------------------------开始信号的寄存----------------------------------//
//上升沿01，下降沿10，电平11，00
reg [1:0] start_reg;//开始信号的寄存器
always@(posedge clk)
if(!rst_n)
    start_reg<=0;
else 
    start_reg<={start_reg[0],start};




//----------------------------三态门----------------------------------//
reg sda_en;//使能，开关
reg sda_out;//输出
wire sda_in;//输入

assign sda_in =sda;
assign sda = (sda_en) ? sda_out : 1'bz;

reg scl_en;
reg scl_out;
wire scl_in;

assign scl_in =scl;
assign scl = (scl_en) ? scl_out : 1'bz;



//----------------------------------状态机----------------------------//

localparam  IDLE     =1,
            START    =2,//产生开始信号
            ID       =3,//worr
            ACK1     =4,//从机对id的应答（分支）
            SENDDATA =5,//写数据
            ACK2     =6,//写数据的应答(次数判断)(分支)
            STOP     =7,//产生停止信号
            RECVDATA =8,//读数据
            ACK3     =9,//读数据的应答(次数判断)
            START1   =10,//重新开始
            ID1      =11,//读id
            ACK4     =12;//应答

reg [3:0] cur_state ,next_state;//状态寄存器


//----------------------第一段----------------------//
always@(posedge clk)
if(!rst_n)
    cur_state<=IDLE;
else
    cur_state<=next_state;


//----------------------第二段-------------------------//

always@(*)
case(cur_state)
    IDLE    :begin
        if(start_reg == 2'b11)
            next_state = START;
        else
            next_state = cur_state;
    end

    START   :begin
        if(cnt == delay -1)
            next_state = ID;
        else
            next_state = cur_state;
    end

    ID      :begin
        if(cnt == delay -1 && cnt_bit == 7)
            next_state = ACK1;
        else
            next_state = cur_state;
    end

    ACK1    :begin
        if(ack_falg == 1)//应答无效
            next_state = IDLE;
        else if(cnt == delay -1 && ack_falg == 0 && worr_reg == 0)//应答有效，写方向，iic周期
            next_state = SENDDATA;
        else if(cnt == delay -1 && ack_falg == 0 && worr_reg == 1)//应答有效，读方向，iic周期
            next_state = RECVDATA;   
        else
            next_state = cur_state;
    end

    SENDDATA:begin
        if(cnt == delay -1 && cnt_bit == 7)
            next_state = ACK2;
        else
            next_state = cur_state;
    end

    ACK2    :begin
        if(ack_falg == 1)//应答无效
            next_state = IDLE;
        else if(cnt == delay -1 && ack_falg == 0 && sendcnt == sendnum  && recvnum == 0 )//应答有效，写完，没有读，iic周期
            next_state = STOP;
        else if(cnt == delay -1 && ack_falg == 0 && sendcnt == sendnum  && recvnum != 0 )//应答有效，写完，有读，iic周期
            next_state = START1;    
        else if(cnt == delay -1 && ack_falg == 0 && sendcnt < sendnum)//应答有效，没写完，iic周期
            next_state = SENDDATA;   
        else
            next_state = cur_state;
    end

    STOP    :begin
        if(cnt == delay -1)
            next_state = IDLE;
        else
            next_state = cur_state;
    end

    RECVDATA:begin
        if(cnt == delay -1 && cnt_bit == 7)
            next_state = ACK3;
        else
            next_state = cur_state;
    end

    ACK3    :begin

        if(cnt == delay -1  && recvcnt == recvnum  )//读完 , iic周期
            next_state = STOP;
        else if(cnt == delay -1  && recvcnt < recvnum )//没读完 , iic周期
            next_state = RECVDATA;    
        else
            next_state = cur_state;

    end

    START1  :begin
        if(cnt == delay -1)
            next_state = ID1;
        else
            next_state = cur_state;
    end

    ID1     :begin
        if(cnt == delay -1 && cnt_bit == 7)
            next_state = ACK4;
        else
            next_state = cur_state;
    end

    ACK4    :begin
        if(ack_falg == 1)//应答无效
            next_state = IDLE;
        else if(cnt == delay -1 && ack_falg == 0 )//应答有效，iic周期
            next_state = RECVDATA;   
        else
            next_state = cur_state;
    end

    default :next_state = IDLE;   
endcase


//------------------------------------------------------------------------//
always@(posedge clk)
if(!rst_n)begin
    data_out   <= 0;//读的数据
    cnt        <= 0;//iic工作周期的计数
    cnt_bit    <= 0;//数据bit个数的计数
    ack_falg   <= 0;//应答信号的寄存器
    worr_reg   <= 0;//方向的寄存器
    data_i_reg <= 0;//写数据的寄存器
    sendcnt    <= 0;//写的数据个数计数
    recvcnt    <= 0;//读的数据个数计数
    sda_en     <= 0;//使能，开关
    sda_out    <= 0;//输出
    scl_en     <= 0;//使能，开关
    scl_out    <= 0;//输出
end
else
    case(cur_state)
        IDLE    :begin
            data_out   <= 0;//读的数据
            cnt        <= 0;//iic工作周期的计数
            cnt_bit    <= 0;//数据bit个数的计数
            ack_falg   <= 0;//应答信号的寄存器
            worr_reg   <= worr;//方向的寄存器-------------寄存
            data_i_reg <= data_in;//写数据的寄存器--------寄存
            sendcnt    <= 0;//写的数据个数计数
            recvcnt    <= 0;//读的数据个数计数
            sda_en     <= 0;//使能，开关
            sda_out    <= 1;//输出----------------上拉电阻，空闲为高电平
            scl_en     <= 0;//使能，开关
            scl_out    <= 1;//输出----------------上拉电阻，空闲为高电平
        end


        START   :begin
            data_out   <= 0;//读的数据
            
            if(cnt == delay-1)
                cnt        <= 0;//iic工作周期的计数
            else
                cnt        <= cnt+1;

            cnt_bit    <= 0;//数据bit个数的计数
            ack_falg   <= 0;//应答信号的寄存器
            // worr_reg   <= worr_reg;//方向的寄存器-------------保持
            // data_i_reg <= data_i_reg;//写数据的寄存器--------保持
            sendcnt    <= 0;//写的数据个数计数
            recvcnt    <= 0;//读的数据个数计数

            sda_en     <= 1;//使能，开关
            if(cnt <= Q_MID)
                sda_out    <= 1;//输出----------------先拉低
            else
                sda_out    <= 0;

            scl_en     <= 1;//使能，开关
            
            if(cnt <= TQ_MID)
                scl_out    <= 1;//输出----------------上拉电阻，空闲为高电平
            else
                scl_out    <= 0;
        end

        ID      :begin
            data_out   <= 0;//读的数据

            if(cnt == delay-1)
                cnt        <= 0;//iic工作周期的计数
            else
                cnt        <= cnt+1;

            if(cnt == delay-1)
                cnt_bit    <= cnt_bit + 1;//数据bit个数的计数

            ack_falg   <= 0;//应答信号的寄存器
            // worr_reg   <= worr_reg;//方向的寄存器-------------保持
            // data_i_reg <= data_i_reg;//写数据的寄存器--------保持
            sendcnt    <= 0;//写的数据个数计数
            recvcnt    <= 0;//读的数据个数计数

            sda_en     <= 1;//使能，开关
            if(cnt==1 && worr_reg == 0)
                sda_out    <= IDW[7-cnt_bit];//输出----------------选择ID输出
            else if(cnt==1 && worr_reg == 1)
                sda_out    <= IDR[7-cnt_bit];
            else
                sda_out    <= sda_out;

            scl_en     <= 1;//使能，开关
            if(cnt >= Q_MID && cnt <= TQ_MID )
                scl_out    <= 1;//输出----------------iic时钟周期
            else
                scl_out    <= 0;

        end


        ACK1    :begin
            data_out   <= 0;//读的数据

            if(cnt == delay-1)
                cnt        <= 0;//iic工作周期的计数
            else
                cnt        <= cnt+1;

            cnt_bit    <= 0;//数据bit个数的计数

            if(cnt == MID)
                ack_falg   <= sda_in;//应答信号的寄存器

            // worr_reg   <= worr_reg;//方向的寄存器-------------保持
            // data_i_reg <= data_i_reg;//写数据的寄存器--------保持
            sendcnt    <= 0;//写的数据个数计数
            recvcnt    <= 0;//读的数据个数计数

            sda_en     <= 0;//使能，开关
            sda_out    <= 1;//输出----------------上拉电阻，空闲为高电平

            scl_en     <= 1;//使能，开关
            if(cnt >= Q_MID && cnt <= TQ_MID )
                scl_out    <= 1;//输出----------------iic时钟周期
            else
                scl_out    <= 0;

            
        end


        SENDDATA:begin
            data_out   <= 0;//读的数据

            if(cnt == delay-1)
                cnt        <= 0;//iic工作周期的计数
            else
                cnt        <= cnt+1;

            if(cnt == delay-1)
                cnt_bit    <= cnt_bit + 1;//数据bit个数的计数

            ack_falg   <= 0;//应答信号的寄存器
            // worr_reg   <= worr_reg;//方向的寄存器-------------保持
            // data_i_reg <= data_i_reg;//写数据的寄存器--------保持
            // sendcnt    <= sendcnt;//写的数据个数计数--------保持
            recvcnt    <= 0;//读的数据个数计数

            sda_en     <= 1;//使能，开关
            if(cnt==1 )
                sda_out    <= data_i_reg[7-cnt_bit];//输出----------------数据输出
            else
                sda_out    <= sda_out;

            scl_en     <= 1;//使能，开关
            if(cnt >= Q_MID && cnt <= TQ_MID )
                scl_out    <= 1;//输出----------------iic时钟周期
            else
                scl_out    <= 0;

        end

        ACK2    :begin
            data_out   <= 0;//读的数据

            if(cnt == delay-1)
                cnt        <= 0;//iic工作周期的计数
            else
                cnt        <= cnt+1;

            cnt_bit    <= 0;//数据bit个数的计数

            if(cnt == MID)
                ack_falg   <= sda_in;//应答信号的寄存器

            // worr_reg   <= worr_reg;//方向的寄存器-------------保持
            data_i_reg <= data_in;//写数据的寄存器--------接收新数据

            if(cnt == MID)
                sendcnt    <= sendcnt + 1;//写的数据个数计数---------加一

            recvcnt    <= 0;//读的数据个数计数

            sda_en     <= 0;//使能，开关
            sda_out    <= 1;//输出----------------上拉电阻，空闲为高电平

            scl_en     <= 1;//使能，开关
            if(cnt >= Q_MID && cnt <= TQ_MID )
                scl_out    <= 1;//输出----------------iic时钟周期
            else
                scl_out    <= 0;

            
        end

        STOP    :begin
            data_out   <= 0;//读的数据
            
            if(cnt == delay-1)
                cnt        <= 0;//iic工作周期的计数
            else
                cnt        <= cnt+1;

            cnt_bit    <= 0;//数据bit个数的计数
            ack_falg   <= 0;//应答信号的寄存器
            worr_reg   <= 0;//方向的寄存器-------------保持
            data_i_reg <= 0;//写数据的寄存器--------保持
            sendcnt    <= 0;//写的数据个数计数
            recvcnt    <= 0;//读的数据个数计数

            sda_en     <= 1;//使能，开关
            if(cnt <= TQ_MID)
                sda_out    <= 0;//输出----------------先拉低
            else
                sda_out    <= 1;

            scl_en     <= 1;//使能，开关
            
            if(cnt <= Q_MID)
                scl_out    <= 0;//输出----------------上拉电阻，空闲为高电平
            else
                scl_out    <= 1;
        end

        RECVDATA:begin
            if(cnt == MID)
                data_out[7-cnt_bit]   <= sda_in;//读的数据

            if(cnt == delay-1)
                cnt        <= 0;//iic工作周期的计数
            else
                cnt        <= cnt+1;

            if(cnt == delay-1)
                cnt_bit    <= cnt_bit + 1;//数据bit个数的计数

            ack_falg   <= 0;//应答信号的寄存器
            // worr_reg   <= worr_reg;//方向的寄存器-------------保持
            // data_i_reg <= data_i_reg;//写数据的寄存器--------保持
            // sendcnt    <= sendcnt;//写的数据个数计数--------保持
            // recvcnt    <= recvcnt;//读的数据个数计数--------保持

            sda_en     <= 0;//使能，开关
            sda_out    <= 1;

            scl_en     <= 1;//使能，开关
            if(cnt >= Q_MID && cnt <= TQ_MID )
                scl_out    <= 1;//输出----------------iic时钟周期
            else
                scl_out    <= 0;

        end

        ACK3    :begin
            // data_out   <= data_out;//读的数据----------------保持

            if(cnt == delay-1)
                cnt        <= 0;//iic工作周期的计数
            else
                cnt        <= cnt+1;

            cnt_bit    <= 0;//数据bit个数的计数

            
            ack_falg   <= 0;//应答信号的寄存器
            // worr_reg   <= worr_reg;//方向的寄存器-------------保持
            // data_i_reg <= data_i_reg;//写数据的寄存器--------保持
            // sendcnt    <= sendcnt;//写的数据个数计数--------保持
            if(cnt == MID)
                recvcnt    <= recvcnt + 1;//读的数据个数计数-------加一

            sda_en     <= 1;//使能，开关
            sda_out    <= 0;//输出----------------应答

            scl_en     <= 1;//使能，开关
            if(cnt >= Q_MID && cnt <= TQ_MID )
                scl_out    <= 1;//输出----------------iic时钟周期
            else
                scl_out    <= 0;

            
        end

        START1  :begin
            data_out   <= 0;//读的数据
            
            if(cnt == delay-1)
                cnt        <= 0;//iic工作周期的计数
            else
                cnt        <= cnt+1;

            cnt_bit    <= 0;//数据bit个数的计数
            ack_falg   <= 0;//应答信号的寄存器
            // worr_reg   <= worr_reg;//方向的寄存器-------------保持
            // data_i_reg <= data_i_reg;//写数据的寄存器--------保持
            sendcnt    <= 0;//写的数据个数计数
            recvcnt    <= 0;//读的数据个数计数

            sda_en     <= 1;//使能，开关
            if(cnt <= Q_MID)
                sda_out    <= 1;//输出----------------先拉低
            else
                sda_out    <= 0;

            scl_en     <= 1;//使能，开关
            
            if(cnt <= TQ_MID)
                scl_out    <= 1;//输出----------------上拉电阻，空闲为高电平
            else
                scl_out    <= 0;
        end

        ID1     :begin
            data_out   <= 0;//读的数据

            if(cnt == delay-1)
                cnt        <= 0;//iic工作周期的计数
            else
                cnt        <= cnt+1;

            if(cnt == delay-1)
                cnt_bit    <= cnt_bit + 1;//数据bit个数的计数

            ack_falg   <= 0;//应答信号的寄存器
            // worr_reg   <= worr_reg;//方向的寄存器-------------保持
            // data_i_reg <= data_i_reg;//写数据的寄存器--------保持
            sendcnt    <= 0;//写的数据个数计数
            recvcnt    <= 0;//读的数据个数计数

            sda_en     <= 1;//使能，开关
            if(cnt==1 )
                sda_out    <= IDR[7-cnt_bit];
            else
                sda_out    <= sda_out;

            scl_en     <= 1;//使能，开关
            if(cnt >= Q_MID && cnt <= TQ_MID )
                scl_out    <= 1;//输出----------------iic时钟周期
            else
                scl_out    <= 0;

        end

        ACK4    :begin
            data_out   <= 0;//读的数据

            if(cnt == delay-1)
                cnt        <= 0;//iic工作周期的计数
            else
                cnt        <= cnt+1;

            cnt_bit    <= 0;//数据bit个数的计数

            if(cnt == MID)
                ack_falg   <= sda_in;//应答信号的寄存器

            // worr_reg   <= worr_reg;//方向的寄存器-------------保持
            // data_i_reg <= data_i_reg;//写数据的寄存器--------保持
            sendcnt    <= 0;//写的数据个数计数
            recvcnt    <= 0;//读的数据个数计数

            sda_en     <= 0;//使能，开关
            sda_out    <= 1;//输出----------------上拉电阻，空闲为高电平

            scl_en     <= 1;//使能，开关
            if(cnt >= Q_MID && cnt <= TQ_MID )
                scl_out    <= 1;//输出----------------iic时钟周期
            else
                scl_out    <= 0;

            
        end

        default :begin
            data_out   <= 0;//读的数据
            cnt        <= 0;//iic工作周期的计数
            cnt_bit    <= 0;//数据bit个数的计数
            ack_falg   <= 0;//应答信号的寄存器
            worr_reg   <= 0;//方向的寄存器-------------寄存
            data_i_reg <= 0;//写数据的寄存器--------寄存
            sendcnt    <= 0;//写的数据个数计数
            recvcnt    <= 0;//读的数据个数计数
            sda_en     <= 0;//使能，开关
            sda_out    <= 1;//输出----------------上拉电阻，空闲为高电平
            scl_en     <= 0;//使能，开关
            scl_out    <= 1;//输出----------------上拉电阻，空闲为高电平
        end
    endcase


assign done_send = (cur_state ==ACK2 && cnt == MID) ? 1:0;//写数据的完成信号
assign done_recv = (cur_state ==ACK3 && cnt == MID) ? 1:0;//读数据的完成信号
assign done_iic  = (cur_state ==STOP && cnt == MID) ? 1:0;//iic工作结束








endmodule