package pkg_alsu_agent;
    import uvm_pkg::*;
    `include "uvm_macros.svh"
    
    import pkg_config::*;
    import pkg_driver::*;
    import pkg_monitor::*;
    import pkg_sequencer::*;
    import pkg_seq_item::*;
    import pkg_shared::*;

    class alsu_agent extends uvm_agent;
        `uvm_component_utils(alsu_agent)

        alsu_driver driver;
        alsu_monitor mon;
        alsu_sequencer sqr;
        alsu_config_obj alsu_config_obj_driver;
        uvm_analysis_port #(alsu_seq_item) agt_ap;

        function new(string name = "alsu_agent", uvm_component parent = null);
            super.new(name, parent);
        endfunction
 
        function void build_phase(uvm_phase phase);
            super.build_phase(phase);

            if(!uvm_config_db #(alsu_config_obj)::get(this, "", "CFG", alsu_config_obj_driver))
                `uvm_fatal("build_phase", "Unable to get configuration object")

            if (alsu_config_obj_driver.is_active == UVM_ACTIVE) begin
                driver = alsu_driver::type_id::create("driver", this);
                sqr = alsu_sequencer::type_id::create("sqr", this);
            end
            mon = alsu_monitor::type_id::create("mon", this);
            agt_ap = new("agt_ap", this);
        endfunction : build_phase

        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            if (alsu_config_obj_driver.is_active == UVM_ACTIVE) begin
                driver.alsu_driver_vif = alsu_config_obj_driver.alsu_config_vif;
                driver.seq_item_port.connect(sqr.seq_item_export);
            end
            mon.alsu_monitor_vif = alsu_config_obj_driver.alsu_config_vif;
            mon.mon_ap.connect(agt_ap);
        endfunction : connect_phase

    endclass
    
endpackage