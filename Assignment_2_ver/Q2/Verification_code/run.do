vlib work
vlog counter.v counter_pkg.sv counter_tb.sv +cover -covercells
vsim -voptargs=+acc work.counter_tb -cover
add wave *
coverage save counter_tb.ucdb -onexit -du counter
run -all
vcover report counter_tb.ucdb -details -annotate -all -output coverage.txt