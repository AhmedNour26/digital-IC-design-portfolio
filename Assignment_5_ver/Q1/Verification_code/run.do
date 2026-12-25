vlib work
vlog -f src_files.list
vsim -voptargs=+acc work.top -classdebug -uvmcontrol=all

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
sim:/top/ALSU_int/serial_in

run -all