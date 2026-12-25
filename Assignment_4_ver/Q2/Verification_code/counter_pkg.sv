package counter_pkg;
  parameter WIDTH = 4;

  class COUNTER_cc;
    rand bit rst_n, load_n, up_down, ce;
    rand bit [WIDTH-1:0] data_load, count_out;

    constraint c {
        //counter_3
        rst_n    dist { 0 := 5, 1 := 95 };
        load_n dist { 0 := 70, 1 := 30 };
        ce     dist { 0 := 30, 1 := 70 };
    }


    covergroup cvr_gp;
      cp_loadn: coverpoint load_n {
        option.weight = 0;
      }
      
      cp_dataload: coverpoint data_load {
        option.weight = 0;
      }

      cp_up_bins: coverpoint count_out iff (rst_n && ce && up_down);

      cp_trans_up_down: coverpoint count_out iff (rst_n && ce && up_down) {
        bins max_zero_trans = ((WIDTH{1}) => 0);
      }

      cp_down_bins: coverpoint count_out iff (rst_n && ce && !up_down);

      cp_trans_down_up: coverpoint count_out iff (rst_n && ce && !up_down) {
        bins zero_max_trans = (0 => {WIDTH{1}});
      }

      cross_loadn_dataload: cross cp_loadn, cp_dataload {
        ignore_bins bins_load_n_high = binsof(cp_loadn) intersect {1};
      }
    endgroup

    function new();
      cvr_gp = new();
    endfunction

  endclass

endpackage