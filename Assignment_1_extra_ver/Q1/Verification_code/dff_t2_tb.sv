module dff_t2_tb;
parameter USE_EN_tb = 0;
logic clk_tb, rst_tb, d_tb, en_tb, q_DUT, q_exp;

integer errorsC, correctC;
integer i, j;

dff #(.USE_EN(USE_EN_tb)) DUT (.clk(clk_tb), .rst(rst_tb), .d(d_tb), .q(q_DUT), .en(en_tb));


initial begin
    clk_tb = 0;
    forever begin
        #5 clk_tb = ~clk_tb;
    end
end

initial begin
    errorsC = 0; correctC = 0;
    #0 rst_tb = 0; d_tb = 0; en_tb = 0; 
    rst_tb = 1;
    
    check(q_exp, q_DUT);

    #10;
    //check_4
    rst_tb = 0;
    for (i = 0; i<2; i=i+1) begin
        en_tb = i;
        for (j = 0; j<2; j=j+1) begin
            d_tb = j;        
            check(q_exp, q_DUT);
        end 
    end
    //check_3
    #10 rst_tb = 1; 
    for (i = 0; i<2; i=i+1) begin
        en_tb = i;
        for (j = 0; j<2; j=j+1) begin
            d_tb = j;        
            check(q_exp, q_DUT);
        end 
    end

    rst_tb = 0;
    
    #10;

    $display("test is done and found %d errors and %d correct", errorsC, correctC);
    $stop;
end


always @(posedge clk_tb) begin
    if(rst_tb)
        q_exp<=0;
    else if (USE_EN_tb == 0) begin
        q_exp<=d_tb;
    end
end

task check (input logic te, td);
    @(negedge clk_tb);
    if(te !== td)begin
        $display("Error as was expected: %b, and found: %b (rst = %b, d = %b, en = %b)", te, td, rst_tb, d_tb, en_tb);
        errorsC = errorsC + 1;
    end
    else begin
        correctC =correctC + 1;
    end
    
endtask
endmodule