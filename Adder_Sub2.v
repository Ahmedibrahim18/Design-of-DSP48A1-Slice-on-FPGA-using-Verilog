module Adder_Sub2(in0,in1,opmode,out);
parameter INPUTWIDTH=18;
input [INPUTWIDTH-1:0] in0,in1;
output [INPUTWIDTH-1:0] out;
input opmode;
assign out=(!opmode)? in0+in1 : in1-in0;
endmodule