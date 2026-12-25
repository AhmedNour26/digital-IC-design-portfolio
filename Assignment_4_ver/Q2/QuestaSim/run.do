vlib work
vlog -sv counter_int.sv \
counter_pkg.sv \
counter_tb.sv \
counter.sv \
counter_top.sv +cover -covercells\
counter_assert.sva 

vsim -voptargs=+acc work.counter_top -cover
add wave -position insertpoint  \
sim:/counter_top/counter_if/ce \
sim:/counter_top/counter_if/count_out \
sim:/counter_top/counter_if/data_load \
sim:/counter_top/counter_if/load_n \
sim:/counter_top/counter_if/max_count \
sim:/counter_top/counter_if/rst_n \
sim:/counter_top/counter_if/up_down \
sim:/counter_top/counter_if/zero \
sim:/counter_top/counter_tb1/corrects \
sim:/counter_top/counter_tb1/count_out_exp \
sim:/counter_top/counter_tb1/errors \
sim:/counter_top/counter_tb1/max_count_exp \
sim:/counter_top/counter_tb1/pkg1 \
sim:/counter_top/counter_tb1/zero_exp
add wave *

coverage save counter_tb.ucdb -onexit 
run -all
vcover report counter_tb.ucdb -details -annotate -all -output coverage.txt