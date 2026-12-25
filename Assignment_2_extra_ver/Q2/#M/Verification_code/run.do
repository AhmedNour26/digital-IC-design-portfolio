vlib work
vlog ALU.v ALU_tb.sv  +cover -covercells
vsim -voptargs=+acc work.ALU_tb -cover
add wave *
coverage save ALU_tb.ucdb -onexit -du ALU
run -all
coverage exclude -du ALU_tb -togglenode corrects
coverage exclude -du ALU_tb -togglenode errors
coverage exclude -du ALU_tb -togglenode i
coverage exclude -du ALU_tb -togglenode j
vcover report ALU_tb.ucdb -details -annotate -all -output coverage.txt