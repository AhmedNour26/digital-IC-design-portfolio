module FSM_010_tb;
    import FSM_pkg::*;
    FSM_cc pkg1;

    logic rst;
    logic x;
    logic clk;
    logic y_exp; 
    logic [9:0] count_exp;
    logic y_DUT;
    logic [9:0] count_DUT;
   
    integer errors, corrects;
    
    FSM_010_GM Golden_model (y_exp, count_exp, x, clk, rst);
    FSM_010    DUT          (clk, rst, x, y_DUT, count_DUT);

    initial begin
        clk = 0;
        forever begin
            #1 clk = ~clk;
        end
    end

    initial begin
        errors = 0; corrects= 0;
        pkg1 = new();
        //FSM_1
        rst = 1;
        #5 rst = 0;
        pkg1.cvr_grp.start();
        //FSM_2
        repeat(10000)begin
            void'(pkg1.randomize());
            rst = pkg1.rst; 
            x = pkg1.x; 
            pkg1.cvr_grp.sample();
            check(y_exp, y_DUT, count_exp, count_DUT);
        end

        //FSM_3
        rst = 0;
        repeat(6000)begin
            @(posedge clk);
            x = ~x;
            pkg1.cvr_grp.sample();
            check(y_exp, y_DUT, count_exp, count_DUT);
        end


        pkg1.cvr_grp.stop();
        $display("test is done errors found = %d, correct found = %d", errors, corrects);
        $stop;
    end
    
    task check (input logic t1e, t1d, input logic [9:0] t2e, t2d);
        @(negedge clk);
        if(t1e !== t1d || t2e !== t2d)begin
            $display("Error as was expected leds= %h, and found it= %h , as also the out was expected to be= %h, and found it=%h", t1e, t1d, t2e, t2d);
            errors = errors + 1;
        end
        else begin
            corrects =corrects + 1;
        end
        
    endtask
endmodule