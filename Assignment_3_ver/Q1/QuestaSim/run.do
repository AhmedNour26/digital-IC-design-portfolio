vlib work
vlog pkg.sv alu_seq.sv alu_tb.sv +cover -covercells
vsim -voptargs=+acc work.alu_tb -cover
add wave *
coverage save alu_tb.ucdb -onexit 
run -all
coverage exclude -src alu_seq.sv -line 17 -code s
coverage exclude -src alu_seq.sv -line 17 -code b
vcover report alu_tb.ucdb -details -annotate -all -output coverage.txt