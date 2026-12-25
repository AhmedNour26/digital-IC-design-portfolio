package pkg_test;
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    import pkg_env::*;
    import pkg_config::*;
    import pkg_sequence::*;
    import pkg_shared::*;

    class alsu_test extends uvm_test;
        `uvm_component_utils(alsu_test)
        alsu_env env;
        alsu_env env_shift_reg;

        alsu_config_obj alsu_config_obj_test; 
        alsu_config_obj shift_reg_cfg;

        alsu_main_sequence main_sequence;
        alsu_reset_sequence reset_sequence;

        function new(string name = "alsu_test", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            env = alsu_env::type_id::create("env", this);
            env_shift_reg = alsu_env::type_id::create("env_shift_reg", this);

            alsu_config_obj_test = alsu_config_obj::type_id::create("alsu_config_obj_test");
            shift_reg_cfg = alsu_config_obj::type_id::create("shift_reg_cfg");

            main_sequence = alsu_main_sequence::type_id::create("main_sequence");
            reset_sequence = alsu_reset_sequence::type_id::create("reset_sequence");

            if (!uvm_config_db #(virtual ALSU_if)::get(this, "", "ALSU_if", alsu_config_obj_test.alsu_config_vif))
                `uvm_fatal("build_phase", "test - Unable to get the virtual interface from uvm_config_db of ALSU");

            if (!uvm_config_db #(virtual shift_reg_if)::get(this, "", "shift_reg_if", shift_reg_cfg.shift_reg_config_vif))
                `uvm_fatal("build_phase", "test - Unable to get the virtual interface from uvm_config_db of Shift Reg");

            alsu_config_obj_test.is_active = UVM_ACTIVE;
            shift_reg_cfg.is_active = UVM_PASSIVE;

            uvm_config_db #(alsu_config_obj)::set(this, "*", "CFG", alsu_config_obj_test);
            uvm_config_db #(alsu_config_obj)::set(this, "*", "CFG2", shift_reg_cfg);
        endfunction

        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            phase.raise_objection(this);
            //reset sequence
            `uvm_info("run_phase", "Reset asserted", UVM_LOW)
            reset_sequence.start(env.agt.sqr);
            `uvm_info("run_phase", "Reset deasserted", UVM_LOW)

            //main sequence
            `uvm_info("run_phase", "Stimulus Generation started", UVM_LOW)
            main_sequence.start(env.agt.sqr);
            `uvm_info("run_phase", "Stimulus Generation ended", UVM_LOW)

            phase.drop_objection(this);
        endtask : run_phase
    endclass : alsu_test
endpackage