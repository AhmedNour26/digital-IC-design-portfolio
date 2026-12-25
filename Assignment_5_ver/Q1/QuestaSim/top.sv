import uvm_pkg::*;
`include "uvm_macros.svh"
import pkg_test::*;

module top();
    bit clk;

    initial begin
        clk = 0;
        forever begin
            #1 clk = ~clk;
        end
    end

    ALSU_if ALSU_int (clk);
    ALSU DUT (
        ALSU_int.A, ALSU_int.B, ALSU_int.cin, ALSU_int.serial_in, ALSU_int.red_op_A, ALSU_int.red_op_B, ALSU_int.opcode, ALSU_int.bypass_A, ALSU_int.bypass_B, clk, ALSU_int.rst, ALSU_int.direction, ALSU_int.leds, ALSU_int.out
    );

    initial begin
        uvm_config_db#(virtual ALSU_if)::set(null, "uvm_test_top", "ALSU_if", ALSU_int);
        run_test("alsu_test");
    end
endmodule