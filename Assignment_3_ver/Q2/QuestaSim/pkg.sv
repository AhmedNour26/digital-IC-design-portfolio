package pkg;
  parameter int WIDTH = 4;

  class counter_cc;
    rand logic rst_n;
    rand logic load_n;
    rand logic ce;
    rand logic up_down;
    rand logic [WIDTH-1:0] data_load;
    logic [WIDTH-1:0] count_out;
    logic clk;

    covergroup cg @(posedge clk);
      cp1: coverpoint data_load iff(!load_n && rst_n);
      cp2: coverpoint count_out iff(rst_n && ce && up_down);
      cp3: coverpoint count_out iff(rst_n && ce && !up_down) {
        bins count_out_overflow = ({WIDTH{1'b1}} => 0);
      }
      cp4: coverpoint count_out iff(rst_n && ce && !up_down);
      cp5: coverpoint count_out iff(rst_n && ce && !up_down) {
        bins count_out_underflow = (0 => {WIDTH{1'b1}});
      }
    endgroup

    function new();
      cg = new();
    endfunction

    constraint c1 { rst_n dist {1 := 95, 0 := 5}; }
    constraint c2 { load_n dist {1 := 70, 0 := 30}; }
    constraint c3 { ce dist {1 := 70, 0 := 30}; }
  endclass

endpackage