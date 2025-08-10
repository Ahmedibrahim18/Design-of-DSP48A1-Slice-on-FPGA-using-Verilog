vlib work
vlog Adder_Sub2.v Adder_Sub3.v DffAndMux.v DffAsync.v DffSync.v DSP.v DSP_tb.v  multiplier.v MUX2.v Mux4.v
vsim -voptargs=+acc work.DSP_tb	
add wave *
run -all
#quit -sim