package pkg_shift_scoreboard;

  import uvm_pkg::*;
  `include "uvm_macros.svh"
  import pkg_shift_seq_item::*;
  import pkg_config::*;
  import shared_pkg::*;

  class shift_reg_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(shift_reg_scoreboard) 

    uvm_analysis_export #(shift_reg_seq_item) sb_export;
    uvm_tlm_analysis_fifo #(shift_reg_seq_item) sb_fifo;

    shift_reg_seq_item seq_item_sb;
    logic [5:0] shift_reg_out_ref;

    bit reset_reg, serial_in_reg;  
    direction_e direction_reg;  
    mode_e mode_reg;  
    bit [5:0] datain_reg;   

    int error_count   = 0;
    int correct_count = 0;

    function new(string name = "shift_reg_scoreboard", uvm_component parent = null);
      super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      sb_export = new("sb_export", this);
      sb_fifo   = new("sb_fifo", this);
    endfunction

    function void connect_phase(uvm_phase phase);
      super.connect_phase(phase);
      sb_export.connect(sb_fifo.analysis_export);
    endfunction

    task run_phase(uvm_phase phase);
      super.run_phase(phase);
      forever begin
        sb_fifo.get(seq_item_sb);
        ref_model(seq_item_sb);
        if (seq_item_sb.dataout !== shift_reg_out_ref) begin
          `uvm_error("RUN_PHASE", $sformatf("Comparison failed! DUT output: %b | Expected: %b",
                                            seq_item_sb.dataout, shift_reg_out_ref))
          error_count++;
        end
        else begin
          `uvm_info("RUN_PHASE", $sformatf("Correct output: %s",
                                           seq_item_sb.convert2string()), UVM_HIGH)
          correct_count++;
        end
      end
    endtask

    task ref_model(shift_reg_seq_item seq_item);

      begin
        case (mode_reg)
          SHIFT: begin
            if (direction_reg == LEFT)
              shift_reg_out_ref = {datain_reg[4:0], serial_in_reg};
            else if (direction_reg == RIGHT)
              shift_reg_out_ref = {serial_in_reg, datain_reg[5:1]};
          end
          ROTATE: begin
            if (direction_reg == LEFT)
              shift_reg_out_ref = {datain_reg[4:0], datain_reg[5]};
            else if (direction_reg == RIGHT)
              shift_reg_out_ref = {datain_reg[0], datain_reg[5:1]};
          end
        endcase
      end

      reset_reg = seq_item.reset;
      serial_in_reg = seq_item.serial_in;
      direction_reg = seq_item.direction;
      mode_reg = seq_item.mode;
      datain_reg = seq_item.datain;
      
      if (reset_reg) begin
        shift_reg_out_ref = 6'b0;
      end
    endtask

    function void report_phase(uvm_phase phase);
      super.report_phase(phase);
      `uvm_info("REPORT_PHASE",
                $sformatf("Total successful transactions: %0d", correct_count),
                UVM_LOW)
      `uvm_info("REPORT_PHASE",
                $sformatf("Total failed transactions: %0d", error_count),
                UVM_LOW)
    endfunction

  endclass

endpackage
