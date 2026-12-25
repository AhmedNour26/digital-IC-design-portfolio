vlib work
vlog config_reg_buggy_questa.svp config_tb.sv +cover -covercells
vsim -voptargs=+acc work.config_tb -cover
add wave *
coverage save config_tb.ucdb -onexit
run -all
vcover report config_tb.ucdb -details -annotate -all -output coverage.txt