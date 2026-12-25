vlib work
vlog *v +cover -covercells
vsim -voptargs=+acc work.adder_tb -cover
add wave *
coverage save adder_tb.ucdb -onexit 
run -all
vcover report adder_tb.ucdb -details -annotate -all -output coverage.txt