vlib work
vlog ALSU_GM.v ALSU.v pkg_ALSU.sv ALSU_tb.sv +cover -covercells
vsim -voptargs=+acc work.ALSU_tb -cover
add wave *
coverage save ALSU_tb.ucdb -onexit -du ALSU
run -all
coverage exclude -du ALSU -togglenode {cin_reg[1]}
coverage exclude -src ALSU.v -line 111 -code b
coverage exclude -src ALSU.v -line 111 -code s
vcover report ALSU_tb.ucdb -details -annotate -all -output coverage.txt