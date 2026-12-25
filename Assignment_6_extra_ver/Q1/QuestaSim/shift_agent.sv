package pkg_shift_agent;
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    import pkg_config::*;
    import shared_pkg::*;
    import pkg_shift_monitor::*;
    import pkg_shift_driver::*;
    import pkg_shift_sequencer::*;
    import pkg_shift_seq_item::*;
    
    class shift_reg_agent extends uvm_agent;
        `uvm_component_utils(shift_reg_agent)
        shift_reg_sequencer sqr;
        shift_reg_driver drv;
        shift_reg_monitor mon;
        alsu_config_obj shift_reg_cfg;
        uvm_analysis_port #(shift_reg_seq_item) agt_ap;

    function new (string name = "shift_reg_agent", uvm_component parent = null);
        super.new(name,parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db #(alsu_config_obj)::get(this, "", "CFG2", shift_reg_cfg))begin
            `uvm_fatal("build_phase", "Unable to get configuration object")
        end

        if (shift_reg_cfg.is_active == UVM_ACTIVE) begin
            sqr = shift_reg_sequencer::type_id::create("sqr",this);
            drv = shift_reg_driver::type_id::create("drv",this); 
        end

        mon = shift_reg_monitor::type_id::create("mon",this);
        agt_ap = new("agt_ap", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        if (shift_reg_cfg.is_active == UVM_ACTIVE) begin 
            drv.shift_reg_vif = shift_reg_cfg.shift_reg_config_vif;
            drv.seq_item_port.connect(sqr.seq_item_export);
        end
        mon.shift_reg_vif = shift_reg_cfg.shift_reg_config_vif;
        mon.mon_ap.connect(agt_ap);
    endfunction
    endclass
endpackage