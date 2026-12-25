package pkg_sequence;
    import uvm_pkg::*;
    `include "uvm_macros.svh"
    import pkg_seq_item::*;
    import pkg_shared::*;

    class alsu_reset_sequence extends uvm_sequence #(alsu_seq_item);
        `uvm_object_utils(alsu_reset_sequence)
        alsu_seq_item seq_item;

        function new(string name = "alsu_reset_sequence");
            super.new(name);
        endfunction

        task body;
            seq_item = alsu_seq_item::type_id::create("seq_item");
            start_item(seq_item);
            seq_item.rst = 1;
            seq_item.A = 0;
            seq_item.B = 0;
            seq_item.cin = 0;
            seq_item.red_op_A = 0;
            seq_item.red_op_B = 0;
            seq_item.bypass_A = 0;
            seq_item.bypass_B = 0;
            seq_item.direction = 0;
            seq_item.serial_in = 0;
            seq_item.opcode = alsu_seq_item::opcode_e'(0);
            finish_item(seq_item);
        endtask
    endclass

    class alsu_main_sequence extends uvm_sequence #(alsu_seq_item);
        `uvm_object_utils(alsu_main_sequence)
        alsu_seq_item seq_item;

        function new(string name = "alsu_main_sequence");
            super.new(name);
        endfunction

        task body;
            repeat(10000)begin
                seq_item = alsu_seq_item::type_id::create("seq_item");
                start_item(seq_item);
                assert(seq_item.randomize());
                finish_item(seq_item);
            end
        endtask
    endclass
endpackage