vlib work
vlog *v +cover -covercells
vsim -voptargs=+acc work.q4 -cover
run -all
