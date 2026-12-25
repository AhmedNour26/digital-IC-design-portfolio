module counter_tb;
    import counter_pkg::*;
    COUNTER_cc pkg1;

    logic                    rst_n, load_n;
    logic                    up_down, ce;
    logic                    clk;
    logic        [WIDTH1-1:0] data_load;

    logic        [WIDTH1-1:0] count_out_exp, count_out_DUT;
    logic                    max_count_exp, max_count_DUT;
    logic                    zero_exp, zero_DUT;
    
    integer errors, corrects;
    
    counter #(.WIDTH(WIDTH1)) DUT (clk ,rst_n, load_n, up_down, ce, data_load, count_out_DUT, max_count_DUT, zero_DUT);


    initial begin
        clk = 0;
        forever begin
            #5 clk = ~clk;
        end
    end

    initial begin
        errors = 0; corrects= 0;
        pkg1 = new();

        //counter_1
        assert_reset(rst_n);

        //counter_2
        repeat(100)begin
            void'(pkg1.randomize());
            ce = pkg1.ce;
            rst_n = pkg1.rst_n;
            load_n = pkg1.load_n;
            up_down = pkg1.up_down;
            data_load = pkg1.data_load;
            Golden_model(rst_n, load_n, up_down, ce, data_load, count_out_exp, max_count_exp, zero_exp);
            check(count_out_exp, count_out_DUT, max_count_exp, max_count_DUT, zero_exp, zero_DUT);
        end
        
        $display("test is done errors found = %d, correct found = %d", errors, corrects);
        $stop;
    end

    task assert_reset (output logic rst);
        rst = 1;
        #5 rst = 0;
        #5 rst = 1;
    endtask

    task Golden_model (input logic rstn, loadn, inc_dec, enable, input logic [WIDTH1-1:0] Dload, output logic [WIDTH1-1:0] out, output logic maxx, zeroo);
        @(negedge clk);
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
    
    task check (input logic [WIDTH1-1:0] t1e, t1d, input logic t2e, t2d, t3e, t3d);
        if(t1e !== t1d || t2e !== t2d || t3e !== t3d)begin
            $display("Error as was expected counter= %h, and found it= %h , as also the max_count was expected to be= %b, and found it=%b, and the zero was expected to be= %b, and found it=%b", t1e, t1d, t2e, t2d, t3e, t3d);
            errors = errors + 1;
        end
        else begin
            corrects =corrects + 1;
        end
        
    endtask
endmodule