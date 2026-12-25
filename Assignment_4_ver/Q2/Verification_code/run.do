vlib work
vlog counter_int.sv \
counter_assert.sva \
counter_pkg.sv \
counter_tb.sv \
counter.sv \
counter_top.sv +cover -covercells
vsim -voptargs=+acc work.counter_tb -cover
add wave *
coverage save counter_tb.ucdb -onexit 
run -all
vcover report counter_tb.ucdb -details -annotate -all -output coverage.txt