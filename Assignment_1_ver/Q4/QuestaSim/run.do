vlib work
vlog DSP.v DSP_tb.sv  +cover -covercells
vsim -voptargs=+acc work.DSP_tb -cover
add wave *
coverage save DSP_tb.ucdb -onexit -du DSP
run -all
vcover report DSP_tb.ucdb -details -annotate -all -output coverage.txt