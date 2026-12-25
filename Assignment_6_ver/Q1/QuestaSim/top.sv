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
    ALSU DUT (ALSU_int);
    bind ALSU assertions SVA_inst(ALSU_int);


    initial begin
        uvm_config_db#(virtual ALSU_if)::set(null, "uvm_test_top", "ALSU_if", ALSU_int);
        run_test("alsu_test");
    end
endmodule
