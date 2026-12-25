vlib work
vlog -f src_files.list +cover -covercells
vsim -voptargs=+acc work.top -classdebug -uvmcontrol=all -cover

add wave -position insertpoint  \
sim:/top/ALSU_int/A \
sim:/top/ALSU_int/B \
sim:/top/ALSU_int/bypass_A \
sim:/top/ALSU_int/bypass_B \
sim:/top/ALSU_int/cin \
sim:/top/ALSU_int/direction \
sim:/top/ALSU_int/FULL_ADDER \
sim:/top/ALSU_int/INPUT_PRIORITY \
sim:/top/ALSU_int/leds \
sim:/top/ALSU_int/opcode \
sim:/top/ALSU_int/out \
sim:/top/ALSU_int/red_op_A \
sim:/top/ALSU_int/red_op_B \
sim:/top/ALSU_int/rst \
sim:/top/ALSU_int/clk \
sim:/top/ALSU_int/serial_in \
sim:/top/shift_regif/clk \
sim:/top/shift_regif/datain \
sim:/top/shift_regif/dataout \
sim:/top/shift_regif/direction \
sim:/top/shift_regif/mode \
sim:/top/shift_regif/reset \
sim:/top/shift_regif/serial_in

coverage save ALSU_tb.ucdb -onexit 
run -all
coverage exclude -du ALSU -togglenode {cin_reg[1]}
coverage exclude -src ALSU.sv -line 131 -code b
coverage exclude -src ALSU.sv -line 131 -code s
vcover report ALSU_tb.ucdb -details -annotate -all -output coverage.txt