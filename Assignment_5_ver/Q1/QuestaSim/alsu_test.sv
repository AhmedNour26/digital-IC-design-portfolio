package pkg_test;
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    import pkg_env::*;
    import pkg_config::*;

    class alsu_test extends uvm_test;
        `uvm_component_utils(alsu_test)
        alsu_env env;
        alsu_config_obj alsu_config_obj_test; 

        function new(string name = "alsu_test", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            env = alsu_env::type_id::create("env", this);
            alsu_config_obj_test = alsu_config_obj::type_id::create("alsu_config_obj_test");

            if (!uvm_config_db #(virtual ALSU_if)::get(this, "", "ALSU_if", alsu_config_obj_test.alsu_config_vif))
                `uvm_fatal("build_phase", "test - Unable to get the virtual interface");

            uvm_config_db #(alsu_config_obj)::set(this, "*", "CFG", alsu_config_obj_test);
        endfunction

        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            phase.raise_objection(this);
            #100;
            `uvm_info("run_phase", "welcome to UVM env", UVM_MEDIUM)
            phase.drop_objection(this);
        endtask : run_phase
    endclass : alsu_test
endpackage