import counter_pkg::*;

module counter_tb (counter_int.TEST counter_if);
    COUNTER_cc pkg1;
    logic [WIDTH-1:0] count_out_exp;
    logic max_count_exp, zero_exp;
    integer errors, corrects;
    
    initial begin
        errors = 0; corrects= 0;
        pkg1 = new();

        //counter_1
        assert_reset(counter_if.rst_n);

        //counter_2
        repeat(10000)begin
            void'(pkg1.randomize());
            counter_if.ce = pkg1.ce;
            counter_if.rst_n = pkg1.rst_n;
            counter_if.load_n = pkg1.load_n;
            counter_if.up_down = pkg1.up_down;
            counter_if.data_load = pkg1.data_load;
            Golden_model(counter_if.rst_n, counter_if.load_n, counter_if.up_down, counter_if.ce, counter_if.data_load, count_out_exp, max_count_exp, zero_exp);
            check(count_out_exp, counter_if.count_out, max_count_exp, counter_if.max_count, zero_exp, counter_if.zero);
            pkg1.cvr_gp.sample();
        end
        
        $display("test is done errors found = %d, correct found = %d", errors, corrects);
        $stop;
    end

    task assert_reset (output logic rst);
        rst = 1;
        #5 rst = 0;
        #5 rst = 1;
    endtask

    task Golden_model (input logic rstn, loadn, inc_dec, enable, input logic [WIDTH-1:0] Dload, output logic [WIDTH-1:0] out, output logic maxx, zeroo);
        @(negedge counter_if.clk);
        if (!rstn)begin
            out = 0;
            maxx = 0;
            zeroo = 1;
        end     
        else if (!loadn)begin
           out = Dload; 
        end
        else if (enable)begin
            if (inc_dec)begin
                out = out + 1;
            end
            else begin
                out = out - 1;
            end                 
        end
    
        if(out === {out | ~out})begin
            maxx = 1;
        end
        else begin
            maxx = 0;
        end

        if(out === 0)begin
            zeroo = 1;
        end
        else begin
            zeroo = 0;
        end
    endtask
    
    task check (input logic [WIDTH-1:0] t1e, t1d, input logic t2e, t2d, t3e, t3d);
        if(t1e !== t1d || t2e !== t2d || t3e !== t3d)begin
            $display("Error as was expected counter= %h, and found it= %h , as also the max_count was expected to be= %b, and found it=%b, and the zero was expected to be= %b, and found it=%b", t1e, t1d, t2e, t2d, t3e, t3d);
            errors = errors + 1;
        end
        else begin
            corrects =corrects + 1;
        end
        
    endtask
endmodule