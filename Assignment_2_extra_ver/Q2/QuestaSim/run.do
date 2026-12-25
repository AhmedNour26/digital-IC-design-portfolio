vlib work
vlog ALU.v ALU_tb.sv pkg.sv +cover -covercells
vsim -voptargs=+acc work.ALU_tb -cover
add wave *
coverage save ALU_tb.ucdb -onexit -du ALU_4_bit
run -all
coverage exclude -src ALU.v -line 26 -code b
vcover report ALU_tb.ucdb -details -annotate -all -output coverage.txt