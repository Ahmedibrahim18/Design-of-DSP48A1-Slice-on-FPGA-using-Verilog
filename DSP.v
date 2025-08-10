module DSP(A,B,C,D,BCIN,clk,opmode,CARRYIN,BCOUT,M,CARRYOUT,CARRYOUTF,P,PCOUT,PCIN,CEA,CEB,CEC,CEM,CECARRYIN,CEOPMODE,CEP,CED,
RSTA,RSTB,RSTC,RSTCARRYIN,RSTD,RSTM,RSTOPMODE,RSTP);
parameter A0REG = 0, A1REG = 1, B0REG = 0, B1REG = 1;
parameter CREG = 1, DREG = 1, MREG = 1, PREG = 1,CARRYINREG = 1, CARRYOUTREG = 1, OPMODEREG = 1;
parameter CARRYINSEL="OPMODE5";
parameter B_INPUT="DIRECTED";
parameter RSTTYPE="SYNC";
parameter INPUTWIDTH=18;
parameter  OUTPUTWIDTH=48;
parameter MULTWIDTH=36;
parameter OPMODEWIDTH=8;
input CEA,CEB,CEC,CEM,CECARRYIN,CEOPMODE,CEP,CED;
input RSTA,RSTB,RSTC,RSTCARRYIN,RSTD,RSTM,RSTOPMODE,RSTP;
input [INPUTWIDTH-1:0] A,B,D,BCIN;
input [OPMODEWIDTH-1:0] opmode;
input [OUTPUTWIDTH-1:0]C ,PCIN;
input CARRYIN,clk;
output[INPUTWIDTH-1:0]BCOUT;
output  [OUTPUTWIDTH-1:0] P,PCOUT;
output  [MULTWIDTH-1:0] M;
output   CARRYOUT,CARRYOUTF ;
//***************************
//internal wire
//********************
wire[INPUTWIDTH-1:0] A0_r,D_r,A1_r,B1_r,MUX_D,MUX_A,MUX_B,Out_Pre_Adder,OutMuxAfterAdder;
wire [OUTPUTWIDTH-1:0]MUX_C;
wire [MULTWIDTH-1:0]Mult_Out;
reg [INPUTWIDTH-1:0] B_outFirstMux;
wire [OPMODEWIDTH-1:0] MUX_Opmode;
wire [OUTPUTWIDTH-1:0]OutX,PostAdder,OutZ;
reg OutCarryCascade;
wire Cin_r;
wire Carryout;
reg CarryInCascadet;
//*******************************
DffAndMux #(.WIDTH(INPUTWIDTH),.RSTTYPE(RSTTYPE),.REG(DREG))  D_DFF (D,MUX_D,clk,RSTD,CED); //out first stage D  out Dmux
DffAndMux #(.WIDTH(INPUTWIDTH),.RSTTYPE(RSTTYPE),.REG(A0REG))  A0_DFF (A,A0_r,clk,RSTA,CEA);  // out first stage of A //out A0_r
DffAndMux #(.WIDTH(OUTPUTWIDTH),.RSTTYPE(RSTTYPE),.REG(CREG))  C_DFF (C,MUX_C,clk,RSTC,CEC);  // out first stage of C // out MUX_C
DffAndMux #(.WIDTH(OPMODEWIDTH),.RSTTYPE(OPMODEREG))  Opmode_DFF (opmode,MUX_Opmode,clk,RSTOPMODE,CEOPMODE);  // MUX_Opmode is the output
always @(*) begin
     if(B_INPUT=="DIRECTED")
    B_outFirstMux= B;
    else if(B_INPUT=="CASCADE")
    B_outFirstMux=BCIN;
    if(CARRYINSEL=="OPMODE5")
    CarryInCascadet=MUX_Opmode[5];
    else if(CARRYINSEL=="CARRYIN")
    CarryInCascadet=CARRYIN; 
end
DffAndMux #(.WIDTH(INPUTWIDTH),.RSTTYPE(RSTTYPE),.REG(B0REG))  B0_DFF (B_outFirstMux,MUX_B,clk,RSTB,CEB);  // out B first Stage 
Adder_Sub2 #(.INPUTWIDTH(INPUTWIDTH))  pre_adder(MUX_B,MUX_D,MUX_Opmode[6],Out_Pre_Adder);  // Out Pre Adder 
Mux2  #(.WIDTH(INPUTWIDTH))    OutAdder (B_outFirstMux,Out_Pre_Adder,MUX_Opmode[4],OutMuxAfterAdder); //out OutMuxAfterAdder
DffAndMux #(.WIDTH(INPUTWIDTH),.RSTTYPE(RSTTYPE),.REG(B1REG))  B1_DFF (OutMuxAfterAdder,B1_r,clk,RSTB,CEB);  // out B first Stage
DffAndMux #(.WIDTH(INPUTWIDTH),.RSTTYPE(RSTTYPE),.REG(A1REG))  A1_DFF (A0_r,A1_r,clk,RSTA,CEA);  // out first stage of A //out A1_r
assign BCOUT =B1_r ; //output BCOUT
Multiplier #(.INPUTWIDTH(INPUTWIDTH),.OUTPUTWIDTH(MULTWIDTH)) Out_Mult (B1_r,A1_r,Mult_Out); //out multiplier
//********************************************************************************************************************
DffAndMux #(.WIDTH(MULTWIDTH),.RSTTYPE(RSTTYPE),.REG(MREG))  M_DFF (Mult_Out,M,clk,RSTM,CEM);  // out M first Stage 
 /// output M
DffAndMux #(.WIDTH(1),.RSTTYPE(RSTTYPE),.REG(CARRYINREG))  Carryin ( CarryInCascadet,Cin_r,clk,RSTCARRYIN,CECARRYIN);   //cin_r is output 
Mux4 #(.WIDTH(OUTPUTWIDTH)) Muxx (48'b0,{12'd0,M},P,{MUX_D[11:0],A1_r,B1_r},MUX_Opmode[1:0],OutX); // mux X
Mux4 #(.WIDTH(OUTPUTWIDTH)) MuxZ (48'b0,PCIN,P,MUX_C,MUX_Opmode[3:2],OutZ); 
Adder_Sub3 #(.INPUTWIDTH(OUTPUTWIDTH)) PostAdderr (OutX,OutZ,MUX_Opmode[7],PostAdder,Cin_r,Carryout); // carryout  and PostAdder
DffAndMux #(.WIDTH(1),.RSTTYPE(RSTTYPE),.REG(CARRYOUTREG))  CarryOut ( Carryout,CARRYOUT,clk,RSTCARRYIN,CECARRYIN);//
assign CARRYOUTF = CARRYOUT ;
///****************************************************************************************************
DffAndMux #(.WIDTH(OUTPUTWIDTH),.RSTTYPE(RSTTYPE),.REG(PREG))  P_DFF (PostAdder,P,clk,RSTP,CEP);
assign PCOUT = P;

endmodule 