package FSM_pkg;

class FSM_cc;
    rand logic rst;
    rand logic x;
    logic y_exp;
    logic [9:0] count_exp;

    typedef enum {IDLE, ZERO, ONE, STORE} state_e;

    covergroup cvr_grp;
        coverpoint x {
            bins x_trans = (0 => 1 => 0);
        }

    endgroup

    function new(
        logic rst = 0,
        logic x = 0
    );
        cvr_grp = new();
        this.x          = x;
        this.rst        = rst;

    endfunction

    constraint c {
        //FSM_4
        rst dist { 1 := 5, 0 := 95  };
        x   dist { 0 := 67, 1 := 33 };
    }
endclass
endpackage