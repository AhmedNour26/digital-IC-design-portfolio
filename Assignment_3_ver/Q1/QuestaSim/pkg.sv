package pkg;

  typedef enum {ADD, SUB, MULT, DIV} opcode_e;

  typedef enum {MAX_pos = 127, ZERO = 0, MIN_NEG = -128} limit_e;

  class alu_seq_cc;
    rand logic signed [7:0] operand1;
    rand logic signed [7:0] operand2;
    rand opcode_e opcode;
    bit clk;  
    rand limit_e temp_limit;
    rand logic signed [7:0] temp_not_limit;
    int limits[3] = {-128, 127, 0};

    constraint not_limit_constraint {
      !(temp_not_limit inside {limits});
    }

    constraint operand1_constraint {
      operand1 dist {temp_not_limit :/ 60, temp_limit :/ 40};
    }

    covergroup CovCode @(posedge clk);
      operand1_cp : coverpoint operand1 {
        bins max_neg = {-128};
        bins zero = {0};
        bins max_pos = {127};
        bins misc = default;
      }

      opcode_cp : coverpoint opcode {
        bins add_sub = {ADD, SUB};
        bins then_sub = (ADD => SUB);
        illegal_bins no_div = {DIV};
      }

      opcode_operand1 : cross operand1_cp, opcode_cp {
        option.weight = 5;

        bins max_pos_add_or_sub = binsof(operand1_cp.max_pos) && binsof(opcode_cp.add_sub);
        bins max_neg_add_or_sub = binsof(operand1_cp.max_neg) && binsof(opcode_cp.add_sub);
      }
    endgroup

    function new();
      CovCode = new();
    endfunction
  endclass
endpackage