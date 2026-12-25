vlib work
vlog q1.sv +cover -covercells

vsim -voptargs=+acc work.q1 -cover 
add wave * 
coverage save q1.ucdb -onexit
run -all

vcover report q1.ucdb -details -annotate -all -output coverage1.txt