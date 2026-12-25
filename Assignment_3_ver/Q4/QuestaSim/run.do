vlib work
vlog my_mem.sv my_mem_tb.sv +cover -covercells
vsim -voptargs=+acc work.my_mem_tb -cover
add wave *
coverage save my_mem_tb.ucdb -onexit 
run -all
vcover report my_mem_tb.ucdb -details -annotate -all -output coverage.txt