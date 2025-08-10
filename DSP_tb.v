module DSP_tb();
parameter A0REG = 0, A1REG = 1, B0REG = 0, B1REG = 1;
parameter CREG = 1, DREG = 1, MREG = 1, PREG = 1,CARRYINREG = 1, CARRYOUTREG = 1, OPMODEREG = 1;
parameter CARRYINSEL="OPMODE5";
parameter B_INPUT="DIRECTED";
parameter RSTTYPE="SYNC";
parameter INPUTWIDTH=18;
parameter  OUTPUTWIDTH=48;
parameter MULTWIDTH=36;
parameter OPMODEWIDTH=8;
//****************************************
//**inputs**//
reg CEA,CEB,CEC,CEM,CECARRYIN,CEOPMODE,CEP,CED;
reg RSTA,RSTB,RSTC,RSTCARRYIN,RSTD,RSTM,RSTOPMODE,RSTP;
reg [INPUTWIDTH-1:0] A,B,D,BCIN;
reg [OPMODEWIDTH-1:0] opmode;
reg [OUTPUTWIDTH-1:0]C ,PCIN;
reg CARRYIN,clk;
//****************************************
//**outputs**//
wire [INPUTWIDTH-1:0]BCOUT;
wire [OUTPUTWIDTH-1:0] P,PCOUT;
wire  [MULTWIDTH-1:0] M;
wire  CARRYOUT,CARRYOUTF ; 
//****************************************
//**SelfChecking**// REg

//****************************************
//**inistantiation DSP module**//
DSP #(.A0REG(A0REG), .A1REG(A1REG), .B0REG(B0REG), .B1REG(B1REG), .CREG(CREG), .DREG(DREG), 
      .MREG(MREG), .PREG(PREG), .CARRYINREG(CARRYINREG), .OPMODEREG(OPMODEREG), 
      .CARRYINSEL(CARRYINSEL), .B_INPUT(B_INPUT), .RSTTYPE(RSTTYPE), .INPUTWIDTH(INPUTWIDTH), 
      .OUTPUTWIDTH(OUTPUTWIDTH), .MULTWIDTH(MULTWIDTH), .OPMODEWIDTH(OPMODEWIDTH)) 
dspmodule (
    .A(A), .B(B), .C(C), .D(D), .BCIN(BCIN), .clk(clk), .opmode(opmode), .CARRYIN(CARRYIN),
    .BCOUT(BCOUT), .M(M), .CARRYOUT(CARRYOUT), .CARRYOUTF(CARRYOUTF), .P(P), .PCOUT(PCOUT),
    .PCIN(PCIN), .CEA(CEA), .CEB(CEB), .CEC(CEC), .CEM(CEM), .CECARRYIN(CECARRYIN),
    .CEOPMODE(CEOPMODE), .CEP(CEP), .CED(CED), .RSTA(RSTA), .RSTB(RSTB), .RSTC(RSTC),
    .RSTCARRYIN(RSTCARRYIN), .RSTD(RSTD), .RSTM(RSTM), .RSTOPMODE(RSTOPMODE), .RSTP(RSTP)
);
//**************************************
initial begin
    clk=0;
    forever begin
        #1 clk=~clk;
    end
  end

initial begin
    /*
    2.1. Verify Reset Operation
• Assert all active-high reset signals by setting them to 1.
• Drive remaining inputs with arbitrary (random) values.
• Wait for the negative edge of the clock.
• Add a condition for self-checking to verify that all outputs are
zero.
• Deassert all reset signals and assert all clock enable signals to
validate the functionality of the subsequent DSP paths.
*/
RSTA=1;RSTB=1;RSTC=1;RSTCARRYIN=1;RSTD=1;RSTM=1;RSTOPMODE=1;RSTP=1;
CEA=$random;CEB=$random;CEC=$random;CEM=$random;CECARRYIN=$random;CEOPMODE=$random;CEP=$random;CED=$random;
A=$random;B=$random;D=$random;BCIN=$random;opmode=$random;C=$random;PCIN=$random;
CARRYIN=$random;

@(negedge clk)
if(BCOUT!=0 || P!=0 || PCOUT!=0 || M!=0 || CARRYOUT!=0 || CARRYOUTF!=0 ) begin
  $display("Error in reset operation");
  $stop;
end
RSTA=0; RSTB=0; RSTC=0; RSTD=0; RSTM=0; RSTOPMODE=0; RSTP=0; RSTCARRYIN=0;
CEA=1; CEB=1; CEC=1; CEM=1; CECARRYIN=1; CEOPMODE=1; CEP=1; CED=1;
//*************************************************************************
/*
2.2. Verify DSP Path 1
• This test path as shown in figure 1 evaluates the pre-subtractor,
allowing it to propagate and post-subtractor stages by enabling
the multiplier output to route through Mux X and the C-port
through Mux Z, corresponding to OPMODE = 8'b11011101.
• Apply the following input values:
A = 20, B = 10, C = 350, and D = 25.
• Drive BCIN, PCIN, and CARRYIN with arbitrary (random) values.
• Wait for four negative clock edges, as the data propagates
through four flip-flops (DREG, B1REG, MREG, and PREG), as
illustrated in Figure (1).
• The expected outputs are: BCOUT = 'hf, M = 'h12c,
P = PCOUT = 'h32, and CARRYOUT = CARRYOUTF = 0.
• Add a condition for self-checking to verify that the design
outputs with the expected outputs.
*/
opmode= 8'b11011101;
A =20; B = 10; C= 350; D=25;
BCIN=$random;PCIN=$random;
CARRYIN=$random;
 repeat(4)@(negedge clk);
if (BCOUT!='hF  || P!='h32 || PCOUT!='h32 || M!='h12C || CARRYOUT!=0 || CARRYOUTF!=0 ) 
begin
      $display("Error in first path");
  $stop;
end
/*
2.3. Verify DSP Path 2
• This test path evaluates the pre-addition allowing it to
propagate and post-addition stages by enabling the zeros to route
through Mux X and Mux Z, corresponding to OPMODE = 8'b00010000.
• Apply the following input values:
A = 20, B = 10, C = 350, and D = 25.
• Drive BCIN, PCIN, and CARRYIN with arbitrary (random) values.
• Wait for three negative edges, as the data propagates through
three flip-flops (DREG, B1REG, MREG) as longest path and also
pass to PREG in parallel, as illustrated in Figure (2).
• The expected outputs are: BCOUT = 'h23, M = 'h2bc, P = PCOUT = 0,
and CARRYOUT = CARRYOUTF = 0.
• Add a condition for self-checking to verify that the design
outputs with the expected outputs.
*/
opmode= 8'b00010000;
A =20; B = 10; C= 350; D=25;
BCIN=$random;PCIN=$random;
CARRYIN=$random;
repeat(3)@(negedge clk);
if (BCOUT!='h23  || P!=0 || PCOUT!=0 || M!='h2BC || CARRYOUT!=0 || CARRYOUTF!=0 ) begin
      $display("Error in Second path");
  $stop;
end
/*
2.4. Verify DSP Path 3
• This test path has no pre-addition/subtractor (doesn’t allow it
to propagate) and allows post-addition stages by enabling the P
feedback to route through Mux X and Mux Z, corresponding to
OPMODE = 8'b00001010.
• Apply the following input values:
A = 20, B = 10, C = 350, and D = 25.
• Drive BCIN, PCIN, and CARRYIN with arbitrary (random) values.
• Wait for three negative edges, as the data propagates through
three flip-flops (B1REG, MREG, PREG) as longest path and also
pass to PREG in parallel, as illustrated in Figure (3).
• The expected outputs are: BCOUT = 'ha, M = 'hc8, P = PCOUT which
is the past Value of P, and CARRYOUT = CARRYOUTF which is the pat
value of CARRYOUT.
• Add a condition for self-checking to verify that the design
outputs with the expected outputs.
*/
opmode = 8'b00001010; A =20; B = 10; C= 350; D=25;
BCIN=$random;PCIN=$random;
CARRYIN=$random;
repeat(3)@(negedge clk);
if (BCOUT!='hA  || P!=PCOUT || M!='hC8 || CARRYOUT!=CARRYOUTF) begin
      $display("Error in Third path");
  $stop;
end
/*
• This test path has no pre-addition/subtractor (doesn’t allow it
to propagate) and allows post-subtractor stages by enabling D:A:B
Concatenated to route through Mux X and PCIN to Mux Z,
corresponding to OPMODE = 8'b10100111.
• Apply the following input values:
A = 5, B = 6, C = 350, D = 25 and PCIN = 3000
• Drive BCIN, and CARRYIN with arbitrary (random) values.
• Wait for three negative edges, as the data propagates through
three flip-flops (B1REG, MREG, PREG) as longest path as
illustrated in Figure (4).
• The expected outputs are: BCOUT = 'h6, M = 'h1e,
P = PCOUT = 'hfe6fffec0bb1, and CARRYOUT = CARRYOUTF = 1.
Add a condition for self-checking to verify that the design
outputs with the expected outputs.
*/
opmode= 8'b10100111; A =5; B = 6; C= 350; D=25; PCIN = 3000;
CARRYIN=$random;BCIN=$random;
repeat(3)@(negedge clk);
if (BCOUT!='h6  || P!='hFe6FFFEC0BB1 ||  PCOUT!='hFe6FFFEC0BB1 || M !='h1E || CARRYOUT!=1 || CARRYOUTF!=1 ) begin
      $display("Error in Fourth path");
  $stop;
end
$stop;
end
endmodule