package pkg;

parameter MAXNEG = 3'sb100;
parameter ZERO   = 3'sb000;
parameter MAXPOS = 3'sb011;

class ALSU_cc;
    rand logic                    cin, rst;
    rand logic                    red_op_A, red_op_B;
    rand logic                    bypass_A, bypass_B;
    rand logic                    direction, serial_in;
    rand logic signed [2:0]       A, B;

    typedef enum {OR, XOR, ADD, MULT, SHIFT, ROTATE, INVALID_6, INVALID_7} OPCODE_t;
    rand OPCODE_t opcode;
    rand OPCODE_t opcode_f[6];

    bit C127 = 1;
    bit C8   = 0;

    covergroup cvr_gp;
        A_cp : coverpoint A {
            bins A_data_0      = { ZERO };
            bins A_data_max    = { MAXPOS };
            bins A_data_min    = { MAXNEG };
            bins A_data_default= default;
            bins A_data_walkingones[] = { 3'b001, 3'b010, 3'b100 } iff (red_op_A && !red_op_B);
        }
        B_cp : coverpoint B {
            bins B_data_0       = { ZERO };
            bins B_data_max     = { MAXPOS };
            bins B_data_min     = { MAXNEG };
            bins B_data_default = default;
            bins B_data_walkingones[] = { 3'b001, 3'b010, 3'b100 } iff (red_op_B && !red_op_A);
        }
        ALU_cp : coverpoint opcode {
            bins Bins_shift[]   = { SHIFT, ROTATE };
            bins Bins_arith[]   = { ADD, MULT };
            bins Bins_bitwise[] = { OR, XOR };
            bins Bins_invalid[] = { INVALID_6, INVALID_7 };
        }
        opcode_trans: coverpoint opcode {
            bins trans_OR_XOR = (OR => XOR);
            bins trans_XOR_ADD = (XOR => ADD);
            bins trans_ADD_MULT = (ADD => MULT);
            bins trans_MULT_SHIFT = (MULT => SHIFT);
            bins trans_SHIFT_ROTATE = (SHIFT => ROTATE);
        }
    endgroup

    function new(
        logic signed [2:0] A_t= 0, B_t= 0,
        logic cin_t= 0, rst_t= 0,
        logic red_op_A_t= 0, red_op_B_t= 0,
        logic bypass_A_t= 0, bypass_B_t= 0,
        logic direction_t= 0, serial_in_t= 0,
        OPCODE_t opcode_t= ADD
    );
        cvr_gp = new();
        this.A          = A_t;
        this.B          = B_t;
        this.cin        = cin_t;
        this.rst        = rst_t;
        this.red_op_A   = red_op_A_t;
        this.red_op_B   = red_op_B_t;
        this.bypass_A   = bypass_A_t;
        this.bypass_B   = bypass_B_t;
        this.direction  = direction_t;
        this.serial_in  = serial_in_t;
        this.opcode     = opcode_t;
        
    endfunction

    constraint c {
        if (C127){
            rst dist { 1 := 5, 0 := 95 };
            opcode dist {
                OR := 10, XOR := 10, ADD := 10, MULT := 10, SHIFT := 10, ROTATE := 10,
                INVALID_6 := 1, INVALID_7 := 1
            };
            bypass_A dist { 0 := 90, 1 := 10 };
            bypass_B dist { 0 := 90, 1 := 10 };
            if (opcode inside {ADD, MULT}) {
                A dist { MAXPOS := 8, ZERO := 8, MAXNEG := 8, [-3:-1] := 1, [1:2] := 1 };
                B dist { MAXPOS := 8, ZERO := 8, MAXNEG := 8, [-3:-1] := 1, [1:2] := 1 };
            }
            else if (opcode inside {OR, XOR} && red_op_A) {
                A dist { 3'sb001 := 10, 3'sb010 := 10, 3'sb100 := 10, [-3:-1] := 1, 0 := 1, [2:3] := 1 };
                B == ZERO;
            }
            else if (opcode inside {OR, XOR} && red_op_B) {
                B dist { 3'sb001 := 10, 3'sb010 := 10, 3'sb100 := 10, [-3:-1] := 1, 0 := 1, [2:3] := 1 };
                A == ZERO;
            }
        }
    }

    constraint unique_opcode_f {
        if (C8) {
            foreach (opcode_f[i]) {
                opcode_f[i] inside { OR, XOR, ADD, MULT, SHIFT, ROTATE };
            }
            foreach (opcode_f[i]) {
                foreach (opcode_f[j]) {
                    if (i < j) 
                        opcode_f[i] != opcode_f[j];
                }                  
            }
        }
    }

endclass
endpackage