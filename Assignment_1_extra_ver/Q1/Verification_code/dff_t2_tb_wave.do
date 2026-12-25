onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /dff_t2_tb/clk_tb
add wave -noupdate /dff_t2_tb/rst_tb
add wave -noupdate /dff_t2_tb/d_tb
add wave -noupdate /dff_t2_tb/en_tb
add wave -noupdate /dff_t2_tb/q_DUT
add wave -noupdate /dff_t2_tb/q_exp
add wave -noupdate /dff_t2_tb/errorsC
add wave -noupdate /dff_t2_tb/correctC
add wave -noupdate /dff_t2_tb/i
add wave -noupdate /dff_t2_tb/j
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {0 ns} 0}
quietly wave cursor active 0
configure wave -namecolwidth 150
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 0
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ns
update
WaveRestoreZoom {0 ns} {3969 ns}
