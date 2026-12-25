module DSP_tb;
    parameter OPERATION_tb = "ADD";
    logic  [17:0] A_tb, B_tb, D_tb;
    logic   [47:0] C_tb;
    logic clk_tb, rst_n_tb;
    logic  [47:0] P_DUT;
    logic  [47:0] P_EXP;

    integer errorsC, correctsC;

    DSP #(.OPERATION(OPERATION_tb)) DUT (.A(A_tb), .B(B_tb), .C(C_tb), .D(D_tb), .clk(clk_tb), .rst_n(rst_n_tb), .P(P_DUT));

    initial begin
        clk_tb = 0;
        forever begin
            #10 clk_tb = ~clk_tb;
        end
    end

    initial begin
        errorsC = 0; correctsC = 0; 
        //check_1
        rst_n_tb = 1; A_tb = $random; B_tb = $random; C_tb = $random; D_tb = $random;

        @(negedge clk_tb); @(negedge clk_tb); @(negedge clk_tb); @(negedge clk_tb);
        rst_n_tb = 0;
        GoldenModel(A_tb, B_tb, D_tb, C_tb, rst_n_tb, P_EXP);
        #1 check_result(P_EXP, P_DUT);

        @(negedge clk_tb); @(negedge clk_tb); @(negedge clk_tb); @(negedge clk_tb);
        rst_n_tb = 1;

        //check_2;
        repeat(100)begin
            A_tb = $random; B_tb = $random; C_tb = $random; D_tb = $random;
            GoldenModel(A_tb, B_tb, D_tb, C_tb, rst_n_tb, P_EXP);
            @(negedge clk_tb); @(negedge clk_tb); @(negedge clk_tb); @(negedge clk_tb); 
            check_result(P_EXP, P_DUT);
        end
        $display("test is done, found: %d errors, and %d correct solutions",errorsC, correctsC);
        $stop;
    end
    
    task GoldenModel(input logic [17:0] a, b, d, input logic [47:0] c, input logic rstn, output logic [47:0] f);
        if(rstn == 0)begin
            f = 0;
        end
        else begin
            if (OPERATION_tb == "ADD") begin
                f = (a * (d + b)) + c;
            end
            else if (OPERATION_tb == "SUBTRACT") begin
                f = (a * (d - b)) - c;
            end
        end
    endtask

    task check_result (input logic  [47:0] te, td);
        if (te !== td) begin
            $display("error as expected = %h, and found = %h", te, td);
            errorsC = errorsC + 1;
        end
        else if(te === td)begin
            correctsC = correctsC + 1;
        end
    endtask
endmodule