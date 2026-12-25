vlib work
vlog adder.v adder_tb.sv  +cover -covercells
vsim -voptargs=+acc work.adder_tb -cover
add wave *
coverage save adder_tb.ucdb -onexit -du adder
run -all
vcover report adder_tb.ucdb -details -annotate -all -output coverage.txt
coverage exclude -du adder_tb -togglenode correct_counter
coverage exclude -du adder_tb -togglenode error_counter