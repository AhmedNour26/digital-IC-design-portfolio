package pkg_env;
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    import pkg_alsu_agent::*;
    import pkg_scoreboard::*;
    import pkg_coverage::*;
    import pkg_shift_coverage::*; 
    import pkg_shift_agent::*; 
    import pkg_shift_scoreboard::*; 
    import pkg_shared::*;  

    class alsu_env extends uvm_env;
        `uvm_component_utils(alsu_env)

        alsu_agent agt;
        alsu_scoreboard sb;
        alsu_coverage cov;
        shift_reg_agent agt_sr;
        shift_reg_scoreboard sb_sr;
        shift_reg_coverage cov_sr;

        function new(string name = "alsu_env", uvm_component parent = null);
            super.new(name, parent);
        endfunction
 
        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            agt = alsu_agent::type_id::create("agt", this);
            sb = alsu_scoreboard::type_id::create("sb", this);
            cov = alsu_coverage::type_id::create("cov", this);
            agt_sr = shift_reg_agent::type_id::create("agt_sr",this);
            sb_sr = shift_reg_scoreboard::type_id::create("sb_sr",this);
            cov_sr = shift_reg_coverage::type_id::create("cov_sr",this);
        endfunction : build_phase


        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            agt.agt_ap.connect(sb.sb_export);
            agt.agt_ap.connect(cov.cov_export);
            agt_sr.agt_ap.connect(sb_sr.sb_export);
            agt_sr.agt_ap.connect(cov_sr.cov_export);
        endfunction
    endclass
endpackage