package pkg;
    class ALU_cc;
        rand logic rst;
        rand logic signed [3:0] A;
        rand logic signed [3:0] B;   
        typedef enum {ADD, SUB, NOT_A, REDUCTIONOR_B} OPCODE_t;
        rand OPCODE_t opc;

        function neww(logic signed [3:0] A = 0, B = 0, logic rst = 0, OPCODE_t opc = ADD);
            this.rst = rst; 
            this.A = A; 
            this.B = B; 
            this.opc = opc;
        endfunction

        constraint c {
            rst dist{0:=80, 1:=20};
        }

    endclass
endpackage

