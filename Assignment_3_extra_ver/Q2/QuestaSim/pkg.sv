package adder_pkg;
    typedef enum {MAXNEG_VAL = -8, ZERO_VAL = 0, MAXPOS_VAL = 7} limits_t;
    parameter MAXPOS = 4'b0111; 
    parameter MAXNEG = 4'b1000; 
    parameter ZERO   = 0;
    class adder_cc;
        rand bit rst;
        rand bit signed [3:0] A;
        rand bit signed [3:0] B;
        rand bit signed [3:0] A_trans;
        rand bit signed [3:0] B_trans;
        
        covergroup Covgrp_A;
            coverpoint A {
                bins data_0        = {ZERO};
                bins data_max      = {MAXPOS};
                bins data_min      = {MAXNEG};
                bins data_default  = default;
            }
            coverpoint A_trans {
                bins data_0max     = (ZERO => MAXPOS);
                bins data_maxmin   = (MAXPOS => MAXNEG);
                bins data_minmax   = (MAXNEG => MAXPOS);
            }
        endgroup
        
        covergroup Covgrp_B;
            coverpoint B {
                bins data_0        = {ZERO};
                bins data_max      = {MAXPOS};
                bins data_min      = {MAXNEG};
                bins data_default  = default;
            }
            coverpoint B_trans {
                bins data_0max     = (ZERO => MAXPOS);
                bins data_maxmin   = (MAXPOS => MAXNEG);
                bins data_minmax   = (MAXNEG => MAXPOS);
            }
        endgroup
        

        function new();
            Covgrp_A = new();
            Covgrp_B = new();
        endfunction
        //adder_3
        constraint c1 {
            rst dist {0 := 95, 1 := 5}; 
        }
        
        constraint c2 {
            A dist {
                ZERO   := 20,
                MAXPOS := 25,
                MAXNEG := 25,
                [4'b0001:4'b0110] :/ 15, 
                [4'b1001:4'b1111] :/ 15 
            };
            
            B dist {
                ZERO   := 20,
                MAXPOS := 25,
                MAXNEG := 25,
                [4'b0001:4'b0110] :/ 15,
                [4'b1001:4'b1111] :/ 15
            };
        }
           
    endclass
endpackage