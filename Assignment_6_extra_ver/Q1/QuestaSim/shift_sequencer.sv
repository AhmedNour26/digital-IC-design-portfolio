package pkg_shift_sequencer;
    import uvm_pkg::*;
    `include "uvm_macros.svh"
    import pkg_shift_seq_item::*;
    import shared_pkg::*;

    class shift_reg_sequencer extends uvm_sequencer#(shift_reg_seq_item); 
        `uvm_component_utils(shift_reg_sequencer);

        function new(string name = "shift_reg_sequencer", uvm_component parent = null); 
            super.new(name, parent); 
        endfunction 
    endclass
endpackage