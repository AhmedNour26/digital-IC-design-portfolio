package pkg_seq_item;
    import uvm_pkg::*;
    `include "uvm_macros.svh"
    import pkg_shared::*; 
    

    class alsu_seq_item extends uvm_sequence_item;
        `uvm_object_utils(alsu_seq_item)
        typedef enum bit [2:0] {OR, XOR, ADD, MULT, SHIFT, ROTATE, INVALID_6, INVALID_7} opcode_e;
        typedef enum bit [2:0] {MAXPOS=3'b011, ZERO = 3'b000, MAXNEG=3'b100} reg_e;
        parameter VALID_OP = 6;

        rand logic rst, cin, red_op_A, red_op_B, bypass_A, bypass_B, direction, serial_in;
        rand logic [2:0] A, B;
        rand opcode_e opcode;
        logic [15:0] leds;
        logic signed [5:0] out;

        rand opcode_e opcode_valid [VALID_OP];
        rand reg_e enum_ext_A, enum_ext_B;
        rand logic [3:0] A_rem_values, B_rem_values;
        bit [2:0] walking_ones[] = '{3'b001, 3'b010, 3'b100};
        rand bit [2:0] walking_ones_t, walking_ones_f;

        function new(string name = "alsu_seq_item");
            super.new(name);
        endfunction

        function string convert2string();
            return $sformatf("%s rst = 0b%b, A = 0b%b, B = 0b%b, opcode = 0b%b, cin = 0b%b, red_op_A = 0b%b, red_op_B = 0b%b, bypass_A = 0b%b, bypass_B = 0b%b, direction = 0b%b, serial_in = 0b%b, leds = 0b%b, out = 0b%b", super.convert2string(), rst, A, B, opcode, cin, red_op_A, red_op_B, bypass_A, bypass_B, direction, serial_in, leds, out);
        endfunction

        function string convert2string_stimulus();
            return $sformatf("rst = 0b%b, A = 0b%b, B = 0b%b, opcode = 0b%b, cin = 0b%b, red_op_A = 0b%b, red_op_B = 0b%b, bypass_A = 0b%b, bypass_B = 0b%b, direction = 0b%b, serial_in = 0b%b", rst, A, B, opcode, cin, red_op_A, red_op_B, bypass_A, bypass_B, direction, serial_in);
        endfunction

        constraint rst_con {
            rst dist {1:= 2, 0:= 98};
        }

        constraint A_B_con {
            A_rem_values != MAXPOS || 0 || MAXNEG;
            B_rem_values != MAXPOS || 0 || MAXNEG;
            walking_ones_t inside {walking_ones};
            !(walking_ones_f inside {walking_ones});

            if (opcode == OR || opcode == XOR) {
            if (red_op_A == 1) {
            B == 0;
            A dist {walking_ones_t:= 80, walking_ones_f:= 20};
            } else if (red_op_B == 1) {
            A == 0;
            B dist {walking_ones_t:= 80, walking_ones_f:= 20};
            }
            } 
            else {
            if (opcode == ADD || opcode == MULT) {
            A dist {enum_ext_A:= 80, A_rem_values:= 20};
            B dist {enum_ext_B:= 80, B_rem_values:= 20};
            }
            }
            
        }

        constraint opcode_con {
            opcode dist {[OR:ROTATE]:= 80, [INVALID_6:INVALID_7]:= 20};
        }

        constraint bypass_con {
            bypass_A dist {1:= 2, 0:= 98};
            bypass_B dist {1:= 2, 0:= 98};
        }

        constraint opcode_seq_con {
            foreach (opcode_valid[i])
            foreach (opcode_valid[j]) {
            if (i != j) {
            opcode_valid[i] != opcode_valid[j];
            opcode_valid[i] inside {[OR:ROTATE]};
            }
            }
        }

        constraint missing_data_in {
            opcode dist {[SHIFT:ROTATE]:= 100};
            bypass_A dist {0:= 100};
            bypass_B dist {0:= 100};
            red_op_A dist {0:= 100};
            red_op_B dist {0:= 100};
        }
    endclass

endpackage