vlib work
vlog dyn_array_tb.sv +cover -covercells
vsim -voptargs=+acc work.dyn_array_tb -cover
coverage save q1_tb.ucdb -onexit -du ALSU
run -all
