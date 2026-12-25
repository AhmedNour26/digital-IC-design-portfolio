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
    shift_reg_if shift_regif (clk);
    
    shift_reg DUT2 (shift_regif);
    ALSU DUT (ALSU_int);
    bind ALSU assertions SVA_inst(ALSU_int);

    assign shift_regif.serial_in = DUT.serial_in_reg;
    assign shift_regif.reset = DUT.rst;
    assign shift_regif.direction = DUT.direction_reg;
    assign shift_regif.mode = DUT.opcode_reg[0];
    assign shift_regif.datain = DUT.out;


    initial begin
        uvm_config_db#(virtual ALSU_if)::set(null, "uvm_test_top", "ALSU_if", ALSU_int);
        uvm_config_db#(virtual shift_reg_if)::set(null, "uvm_test_top", "shift_reg_if", shift_regif);
        run_test("alsu_test");
    end
endmodule
