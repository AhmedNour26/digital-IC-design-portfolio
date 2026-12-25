package pkg_coverage;
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    import pkg_seq_item::*;
    import pkg_shared::*;

    class alsu_coverage extends uvm_component;
        `uvm_component_utils(alsu_coverage)

        uvm_analysis_export #(alsu_seq_item) cov_export;
        uvm_tlm_analysis_fifo #(alsu_seq_item) cov_fifo;

        alsu_seq_item cov_seq_item;

        covergroup cvr_gp;
            A_cp : coverpoint cov_seq_item.A {
                bins A_data_0      = { ZERO };
                bins A_data_max    = { MAXPOS };
                bins A_data_min    = { MAXNEG };
                bins A_data_default= default;
            }
            A_data_walkingones_cp : coverpoint cov_seq_item.A {
                bins A_data_walkingones[] = { 3'b001, 3'b010, 3'b100 } iff (cov_seq_item.red_op_A && !cov_seq_item.red_op_B);
            }
            B_cp : coverpoint cov_seq_item.B {
                bins B_data_0       = { ZERO };
                bins B_data_max     = { MAXPOS };
                bins B_data_min     = { MAXNEG };
                bins B_data_default = default;
            }
            B_data_walkingones_cp : coverpoint cov_seq_item.B {
                bins B_data_walkingones[] = { 3'b001, 3'b010, 3'b100 } iff (cov_seq_item.red_op_B && !cov_seq_item.red_op_A);
            }
            ALU_cp : coverpoint cov_seq_item.opcode {
                bins Bins_shift[]   = { SHIFT, ROTATE };
                bins Bins_arith[]   = { ADD, MULT };
                bins Bins_bitwise[] = { OR, XOR };
                bins Bins_invalid[] = { INVALID_6, INVALID_7 };
            }
            ALU_Bins_bitwise : coverpoint cov_seq_item.opcode {
                bins Bins_bitwise[] = { OR, XOR };
            }
            cin_cp : coverpoint cov_seq_item.cin {
                bins cin_0 = { 0 };
                bins cin_1 = { 1 };
            }
            direction_cp : coverpoint cov_seq_item.direction {
                bins dir_0 = { 0 };
                bins dir_1 = { 1 };
            }
            serial_in_cp : coverpoint cov_seq_item.serial_in {
                bins sin_0 = { 0 };
                bins sin_1 = { 1 };
            }
            red_op_A_cp : coverpoint cov_seq_item.red_op_A {
                bins red_op_A_0 = { 0 };
                bins red_op_A_1 = { 1 };
            }
            red_op_B_cp : coverpoint cov_seq_item.red_op_B {
                bins red_op_B_0 = { 0 };
                bins red_op_B_1 = { 1 };
            }
            opcode_trans: coverpoint cov_seq_item.opcode {
                bins trans_OR_XOR = (OR => XOR);
                bins trans_XOR_ADD = (XOR => ADD);
                bins trans_ADD_MULT = (ADD => MULT);
                bins trans_MULT_SHIFT = (MULT => SHIFT);
                bins trans_SHIFT_ROTATE = (SHIFT => ROTATE);
            }
            cross_add_mult_AB: cross A_cp, B_cp, ALU_cp {
                ignore_bins shift_A_B = binsof (ALU_cp.Bins_shift);
            }
            cross_add_cin: cross ALU_cp, cin_cp {
                option.cross_auto_bin_max = 0;
                bins cr_shift_add_cin = binsof(ALU_cp.Bins_arith);
            }
            cross_shift_rotate_dir: cross ALU_cp, direction_cp {
                option.cross_auto_bin_max = 0;
                bins cr_shift_rotate_dir = binsof(ALU_cp.Bins_shift);
            }

            cross_shift_serial_in: cross ALU_cp, serial_in_cp;
            
            cross_or_xor_red_op_A: cross B_cp, A_data_walkingones_cp, ALU_Bins_bitwise iff (cov_seq_item.red_op_A){
                ignore_bins B_max = binsof(B_cp.B_data_max);
                ignore_bins B_min = binsof(B_cp.B_data_min);
            }
            cross_or_xor_red_op_B: cross A_cp, B_data_walkingones_cp, ALU_Bins_bitwise iff (cov_seq_item.red_op_B) {
                ignore_bins A_max = binsof(A_cp.A_data_max);
                ignore_bins A_min = binsof(A_cp.A_data_min);
            }
        endgroup
        
        function new(string name = "alsu_coverage", uvm_component parent = null);
            super.new(name, parent);
            cvr_gp = new();
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            cov_export = new("cov_export", this);
            cov_fifo = new("cov_fifo", this);
            
        endfunction

        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            cov_export.connect(cov_fifo.analysis_export);

        endfunction
        
        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            forever begin
                cov_fifo.get(cov_seq_item);
                cvr_gp.sample();
            end
        endtask
    endclass
    
endpackage