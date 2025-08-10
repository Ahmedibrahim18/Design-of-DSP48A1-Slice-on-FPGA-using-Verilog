module DffAndMux(in,out,clk,rst,enable);
parameter WIDTH=18;
parameter RSTTYPE="SYNC";
parameter REG=0;
input [WIDTH-1:0] in;
output [WIDTH-1:0] out;
input clk,rst,enable; 
generate 
if(!REG)begin
assign out=in;
end
else begin
    if (RSTTYPE=="SYNC") begin
       SyncDff  #(.INPUTWIDTH(WIDTH)) DFF_Sync(in,out,clk,rst,enable);
    end
    else begin
        AsyncDff  #(.INPUTWIDTH(WIDTH)) DFF_Async(in,out,clk,rst,enable);
    end
end
    endgenerate
endmodule




// DffAndMux #(.width).(RSTTYPE).(REG(1)) (B,MuxB,cEB,RstB)