package counter_pkg;
    parameter WIDTH1 = 4;
    class COUNTER_cc;
    rand logic                    rst_n, load_n;
    rand logic                    up_down, ce;
    rand logic        [WIDTH1-1:0] data_load;

    function new(
        logic               rst_n = 1, load_n = 1,
        logic               up_down = 0, ce = 0,
        logic   [WIDTH1-1:0] data_load = 0
    );
        this.rst_n     = rst_n;
        this.load_n    = load_n;
        this.up_down   = up_down;
        this.ce        = ce;
        this.data_load = data_load;
    endfunction

    constraint c {
        //counter_3
        rst_n    dist { 0 := 5, 1 := 95 };
        load_n dist { 0 := 70, 1 := 30 };
        ce     dist { 0 := 30, 1 := 70 };
    }
endclass
endpackage
