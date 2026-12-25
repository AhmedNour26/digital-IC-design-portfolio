package pkg_scoreboard;
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    import pkg_seq_item::*; 
    import pkg_config::*;
    import pkg_shared::*;

    class alsu_scoreboard extends uvm_scoreboard;
        `uvm_component_utils(alsu_scoreboard)

        uvm_analysis_export #(alsu_seq_item) sb_export;
        uvm_tlm_analysis_fifo #(alsu_seq_item) sb_fifo;

        alsu_config_obj alsu_config_obj_sb;
        virtual ALSU_if alsu_sb_vif;
        alsu_seq_item sb_seq_item;
        logic [15:0] leds_ref;
        logic signed [5:0] out_ref;

        int error_count = 0;
        int correct_count = 0;

        bit signed [2:0] A_reg, B_reg;
        bit [2:0]        opcode_reg;
        bit              serial_in_reg, red_op_A_reg, red_op_B_reg;
        bit              bypass_A_reg, bypass_B_reg, direction_reg;
        bit signed [1:0] cin_reg;
        bit signed [2:0] priority_var;

        function new(string name = "alsu_scoreboard", uvm_component parent = null);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);

            if(!uvm_config_db #(alsu_config_obj)::get(this, "", "CFG", alsu_config_obj_sb))
                `uvm_fatal("build_phase", "Unable to get configuration object")

            sb_export = new("sb_export", this);
            sb_fifo = new("sb_fifo", this);
        endfunction


        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            sb_export.connect(sb_fifo.analysis_export);
            alsu_sb_vif = alsu_config_obj_sb.alsu_config_vif;
        endfunction

        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            forever begin
                sb_fifo.get(sb_seq_item);
                ref_model(sb_seq_item);
                if (sb_seq_item.out !== out_ref || sb_seq_item.leds !== leds_ref) begin
                    `uvm_error("run_phase", $sformatf("comparison failed, Transaction received by DUT:%s, while the reference out: 0b%b and the reference leds: 0b%b", sb_seq_item.convert2string(), out_ref, leds_ref));
                    error_count++;
                end
                else begin
                    `uvm_info("run_phase", $sformatf("correct ALSU out: $s", sb_seq_item.convert2string()), UVM_HIGH);
                    correct_count++;
                end
            end
        endtask

        function bit is_invalid();
            if(opcode_reg == 3'b110 || opcode_reg == 3'b111)begin
                return 1;
            end
            else if (opcode_reg >= 3'b010 && (red_op_A_reg || red_op_B_reg)) begin
                return 1;
            end
            else begin
                return 0;
            end
        endfunction

        task ref_model (alsu_seq_item seq_item_chk);
            
            priority_var = (INPUT_PRIORITY == "A") ? A_reg :
                        (INPUT_PRIORITY == "B") ? B_reg : 0;

            if (seq_item_chk.rst) begin
                leds_ref = 0;
            end
            else begin
                if(opcode_reg == 3'b110 || opcode_reg == 3'b111)begin
                    leds_ref = ~leds_ref;
                end
                else if (opcode_reg >= 3'b010 && (red_op_A_reg || red_op_B_reg)) begin
                    leds_ref = ~leds_ref;
                end
                else begin
                    leds_ref = 0; 
                end
            end
            
            

             begin
                if (bypass_A_reg || bypass_B_reg) begin
                    case ({bypass_A_reg, bypass_B_reg})
                        2'b01: out_ref = B_reg;
                        2'b10: out_ref = A_reg;
                        2'b11: out_ref = priority_var;
                        default: out_ref = 0;
                    endcase
                end 
                else begin
                    case ({opcode_reg, red_op_A_reg, red_op_B_reg})
                        5'b000_0_0: out_ref = A_reg | B_reg;
                        5'b000_0_1: out_ref = |B_reg;
                        5'b000_1_0: out_ref = |A_reg;
                        5'b000_1_1: out_ref = |priority_var;
                        5'b001_0_0: out_ref = A_reg ^ B_reg;
                        5'b001_0_1: out_ref = ^B_reg;
                        5'b001_1_0: out_ref = ^A_reg;
                        5'b001_1_1: out_ref = ^priority_var;
                        5'b010_0_0: out_ref = (FULL_ADDER == "ON") ? (A_reg + B_reg + cin_reg) : (A_reg + B_reg);
                        5'b011_0_0: out_ref = A_reg * B_reg;
                        5'b100_0_0: out_ref = direction_reg ? {out_ref[4:0], serial_in_reg} : {serial_in_reg, out_ref[5:1]};
                        5'b101_0_0: out_ref = direction_reg ? {out_ref[4:0], out_ref[5]} : {out_ref[0], out_ref[5:1]};
                        default   : out_ref = 0;
                    endcase
                end
            end

            

            cin_reg       = seq_item_chk.cin;
            red_op_B_reg  = seq_item_chk.red_op_B;
            red_op_A_reg  = seq_item_chk.red_op_A;
            bypass_B_reg  = seq_item_chk.bypass_B;
            bypass_A_reg  = seq_item_chk.bypass_A;
            direction_reg = seq_item_chk.direction;
            serial_in_reg = seq_item_chk.serial_in;
            opcode_reg    = seq_item_chk.opcode;
            A_reg         = seq_item_chk.A;
            B_reg         = seq_item_chk.B;

            if (seq_item_chk.rst) begin
                out_ref = 0;
                cin_reg = 0;
                red_op_B_reg = 0;
                red_op_A_reg = 0;
                bypass_B_reg = 0;
                bypass_A_reg = 0;
                direction_reg = 0;
                serial_in_reg = 0;
                opcode_reg = 0;
                A_reg = 0;
                B_reg = 0;
            end
        endtask

        function void report_phase(uvm_phase phase);
            super.report_phase(phase);
            `uvm_info("report_phase", $sformatf("Total succesful transaction: %0d", correct_count), UVM_MEDIUM)
            `uvm_info("report_phase", $sformatf("Total failed transaction: %0d", error_count), UVM_MEDIUM)
        endfunction
    endclass
    
endpackage