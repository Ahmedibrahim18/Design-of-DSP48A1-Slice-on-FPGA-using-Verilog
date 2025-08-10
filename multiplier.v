module Multiplier(in0,in1,out);
parameter INPUTWIDTH = 18;
parameter OUTPUTWIDTH = 36;
input [INPUTWIDTH-1:0]in0,in1;
output [OUTPUTWIDTH-1:0] out;
assign out = in0*in1;
endmodule