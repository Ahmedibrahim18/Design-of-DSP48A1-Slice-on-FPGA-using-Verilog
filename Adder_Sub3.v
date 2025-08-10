module Adder_Sub3(in0,in1,opmode,out,Cin,Cout);
parameter INPUTWIDTH=48;
input [INPUTWIDTH-1:0] in0,in1;
output [INPUTWIDTH-1:0] out;
input opmode,Cin;
output Cout;
assign {Cout, out} = opmode ? (in1 - (in0 + Cin)) : (in0 + in1 + Cin);
endmodule