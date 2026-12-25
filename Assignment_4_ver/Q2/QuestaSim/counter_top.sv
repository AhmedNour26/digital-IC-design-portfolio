module counter_top();
    bit clk;

    initial begin
        clk = 0;
        forever begin
            #1 clk = ~clk;
        end
    end

    counter_int counter_if (.clk(clk));

    counter counter1 (.counter_if(counter_if)); 

    counter_tb counter_tb1 (.counter_if(counter_if));

    bind counter counter_sva counter_sva1 (.counter_if(counter_if));

endmodule