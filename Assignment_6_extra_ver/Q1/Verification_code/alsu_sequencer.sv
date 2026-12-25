package pkg_sequencer;
    import uvm_pkg::*;
    `include "uvm_macros.svh"
    import pkg_seq_item::*;
    import pkg_shared::*;

    class alsu_sequencer extends uvm_sequencer #(alsu_seq_item);
        `uvm_component_utils(alsu_sequencer)

        function new(string name = "alsu_sequencer", uvm_component parent = null);
            super.new(name, parent);
        endfunction
    endclass
endpackage