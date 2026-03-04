module show(
    input   wire   [3:0]   num_in,//0--9
    output  reg    [7:0]   num_out //abcdefg



);

always @(*)
case (num_in)
    0:num_out = 8'b0000_0011;
    1:num_out = 8'b1001_1111;
    2:num_out = 8'b0010_0101;
    3:num_out = 8'b0000_1101;
    4:num_out = 8'b1001_1001;
    5:num_out = 8'b0100_1001;
    6:num_out = 8'b0100_0001;
    7:num_out = 8'b0001_1111;
    8:num_out = 8'b0000_0001;
    9:num_out = 8'b0000_1001;

    default: num_out = 8'b0000_0011;
endcase

endmodule