module SyncDff(in,out,clk,rst,enable);
parameter INPUTWIDTH=18 ;// inital value 
input [INPUTWIDTH-1:0]in;
 input clk,rst,enable;
output reg[INPUTWIDTH-1:0]out;
always @(posedge clk) begin
    if (rst) begin
      out<=0;
    end
    else begin
        if(enable)
    out<=in;

    end
end 
endmodule