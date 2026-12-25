vlib work
vlog *v +cover -covercells
vsim -voptargs=+acc work.q1 -cover
add wave *
coverage save q1.ucdb -onexit -du q1
run -all
vcover report q1.ucdb -details -annotate -all -output coverage.txt