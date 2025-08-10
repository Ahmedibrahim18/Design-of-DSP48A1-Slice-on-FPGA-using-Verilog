module Mux2(in0,in1,sel,out);
parameter WIDTH=18;
input [WIDTH-1:0] in0,in1;
output reg [WIDTH-1:0] out;
input sel;
always @(*) begin
    if(sel)
    out=in1;
    else
    out=in0;
end
endmodule