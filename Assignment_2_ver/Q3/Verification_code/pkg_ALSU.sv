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

    function new(
        logic signed [2:0] A = 0, B = 0,
        logic cin = 0, rst = 0,
        logic red_op_A = 0, red_op_B = 0,
        logic bypass_A = 0, bypass_B = 0,
        logic direction = 0, serial_in = 0,
        OPCODE_t opcode = ADD
    );
        this.A          = A;
        this.B          = B;
        this.cin        = cin;
        this.rst        = rst;
        this.red_op_A   = red_op_A;
        this.red_op_B   = red_op_B;
        this.bypass_A   = bypass_A;
        this.bypass_B   = bypass_B;
        this.direction  = direction;
        this.serial_in  = serial_in;
        this.opcode     = opcode;
    endfunction

    constraint c {
        //ALSU_3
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

    endclass
    endpackage
