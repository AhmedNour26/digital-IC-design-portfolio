package pkg_shift_seq_item
    import uvm_pkg::*;
    `include "uvm_macros.svh"
    import shared_pkg::*;

    class shift_reg_seq_item extends uvm_sequence_item;  
        `uvm_object_utils(shift_reg_seq_item)

        rand bit reset, serial_in;  
        rand direction_e direction;  
        rand mode_e mode;  
        rand bit [5:0] datain;  
        logic [5:0] dataout;

        function new(string name = "shift_reg_seq_item");  
        super.new(name); 
        endfunction

        function string convert2string();  
        return $sformatf("%s reset = 0b%b, serial_in = 0b%b, direction = %s,mode = %s, datain = 0b%b, dataout = 0b%b ", super.convert2string(),reset, serial_in, direction, mode, datain, dataout);
        endfunction

        function string convert2string_stimulus();  
        return $sformatf("reset = 0b%b, serial_in = 0b%b, direction = %s,mode = %s, datain = 0b%b, dataout = 0b%b ", reset, serial_in, direction, mode, datain);
        endfunction

        constraint rst_con {  
        reset dist {1:= 2, 0:= 98}; 
        }

    endclass
endpackage