package pkg;

class ALSU_cc;
typedef enum bit [2:0] {OR, XOR, ADD, MULT, SHIFT, ROTATE, INVALID_6, INVALID_7} opcode_e;
typedef enum bit [2:0] {MAXPOS=3'b011, ZERO = 3'b000, MAXNEG=3'b100} reg_e;
parameter VALID_OP = 6;
rand logic rst, cin, red_op_A, red_op_B, bypass_A, bypass_B, direction, serial_in;
rand logic [2:0] A, B;
rand opcode_e opcode;
rand opcode_e opcode_valid [VALID_OP];
rand reg_e enum_ext_A, enum_ext_B;
rand logic [3:0] A_rem_values, B_rem_values;
bit [2:0] walking_ones[] = '{3'b001, 3'b010, 3'b100};
rand bit [2:0] walking_ones_t, walking_ones_f;

// ALSU_1
constraint rst_con {
    rst dist {1:= 2, 0:= 98};
}

constraint A_B_con {
    A_rem_values != MAXPOS || 0 || MAXNEG;
    B_rem_values != MAXPOS || 0 || MAXNEG;
    walking_ones_t inside {walking_ones};
    !(walking_ones_f inside {walking_ones});

    if (opcode == OR || opcode == XOR) {
    // ALSU_5, ALSU_7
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

// ALSU_10
constraint opcode_con {
    opcode dist {[OR:ROTATE]:= 80, [INVALID_6:INVALID_7]:= 20};
}

// ALSU_11
constraint bypass_con {
    bypass_A dist {1:= 2, 0:= 98};
    bypass_B dist {1:= 2, 0:= 98};
}

// ALSU_12
constraint opcode_seq_con {
    foreach (opcode_valid[i])
    foreach (opcode_valid[j]) {
    if (i != j) {
    opcode_valid[i] != opcode_valid[j];
    opcode_valid[i] inside {[OR:ROTATE]};
    }
    }
}

covergroup cvr_gp;
    A_cp : coverpoint A {
        bins A_data_0      = { ZERO };
        bins A_data_max    = { MAXPOS };
        bins A_data_min    = { MAXNEG };
        bins A_data_default= default;
    }
    A_data_walkingones_cp : coverpoint A {
        bins A_data_walkingones[] = { 3'b001, 3'b010, 3'b100 } iff (red_op_A && !red_op_B);
    }
    B_cp : coverpoint B {
        bins B_data_0       = { ZERO };
        bins B_data_max     = { MAXPOS };
        bins B_data_min     = { MAXNEG };
        bins B_data_default = default;
    }
    B_data_walkingones_cp : coverpoint B {
        bins B_data_walkingones[] = { 3'b001, 3'b010, 3'b100 } iff (red_op_B && !red_op_A);
    }
    ALU_cp : coverpoint opcode {
        bins Bins_shift[]   = { SHIFT, ROTATE };
        bins Bins_arith[]   = { ADD, MULT };
        bins Bins_bitwise[] = { OR, XOR };
        bins Bins_invalid[] = { INVALID_6, INVALID_7 };
    }
    ALU_Bins_bitwise : coverpoint opcode {
        bins Bins_bitwise[] = { OR, XOR };
    }
    cin_cp : coverpoint cin {
        bins cin_0 = { 0 };
        bins cin_1 = { 1 };
    }
    direction_cp : coverpoint direction {
        bins dir_0 = { 0 };
        bins dir_1 = { 1 };
    }
    serial_in_cp : coverpoint serial_in {
        bins sin_0 = { 0 };
        bins sin_1 = { 1 };
    }
    red_op_A_cp : coverpoint red_op_A {
        bins red_op_A_0 = { 0 };
        bins red_op_A_1 = { 1 };
    }
    red_op_B_cp : coverpoint red_op_B {
        bins red_op_B_0 = { 0 };
        bins red_op_B_1 = { 1 };
    }
    opcode_trans: coverpoint opcode {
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
    
    cross_or_xor_red_op_A: cross B_cp, A_data_walkingones_cp, ALU_Bins_bitwise iff (red_op_A){
        ignore_bins B_max = binsof(B_cp.B_data_max);
        ignore_bins B_min = binsof(B_cp.B_data_min);
    }
    cross_or_xor_red_op_B: cross A_cp, B_data_walkingones_cp, ALU_Bins_bitwise iff (red_op_B) {
        ignore_bins A_max = binsof(A_cp.A_data_max);
        ignore_bins A_min = binsof(A_cp.A_data_min);
    }
endgroup

function new();
    cvr_gp = new();
endfunction

endclass
endpackage