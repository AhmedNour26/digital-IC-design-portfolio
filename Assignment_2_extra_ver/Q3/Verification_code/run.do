vlib work
vlog FSM_GM.v FSM_010.v pkg.sv FSM_010_tb.sv +cover -covercells
vsim -voptargs=+acc work.FSM_010_tb -cover
add wave *
coverage save FSM_010.ucdb -onexit -du FSM_010
run -all
coverage exclude -src FSM_010.v -line 42 -code s
coverage exclude -src FSM_010.v -line 42 -code b
vcover report FSM_010.ucdb -details -annotate -all -output coverage.txt