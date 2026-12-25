module counter_top;
    bir clk;

    initial begin
        clk = 0;
        forever begin
            #5 clk = ~clk;
        end
    end

    counter_int counter_if (clk);
    coutner counter1 (counter_if);
    counter_tb counter_tb1 (counter_if);
    bind counter counter_sva counter_sva1 (counter_if);

endmodule