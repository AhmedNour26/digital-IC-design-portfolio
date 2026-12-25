module adder_tb;
    import adder_pkg::*;
    logic clk;
    logic rst;
    logic signed [3:0] A;
    logic signed [3:0] B;
    logic signed [4:0] C_DUT;
    logic signed [4:0] C_exp;

    integer errors, corrects;
    adder_cc pkg1;
    
    adder dut (
        .clk(clk),
        .reset(rst),
        .A(A),
        .B(B),
        .C(C_DUT)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end
    
    initial begin
        //adder_1
        errors = 0; 
        corrects = 0;
        rst = 0;
        pkg1 = new();
        #10;

        rst = 1;
        A = 0;
        B = 0;
        
        #10 rst = 0;
        
        pkg1.Covgrp_A.start();
        pkg1.Covgrp_B.start();
        //adder_2
        repeat (1000) begin
            @(negedge clk);
            assert(pkg1.randomize());
            
            rst = pkg1.rst;
            A = pkg1.A;
            B = pkg1.B;

            GM(A, B, C_exp);
            check(C_exp, C_DUT);
            sample_cvr_gp();
        end
        pkg1.Covgrp_A.stop(); 
        pkg1.Covgrp_B.stop(); 

        $display("Test is done: errors found = %d, correct found = %d", errors, corrects);
        $stop;
    end

    task GM (input logic signed [3:0] x, y, output logic signed [4:0] z);
        @(negedge clk);
        if(rst)begin
            z = 0;
        end
        else begin
            z = x + y;
        end
    endtask

    task check(input logic signed [4:0] t1, t2);
        if (t1 !== t2) begin
            $display("Error: expected output =%h, found=%h ", t1, t2);
            errors = errors + 1;
        end else begin
            corrects = corrects + 1;
        end
    endtask

    task sample_cvr_gp();
        if (!rst) begin
            pkg1.Covgrp_A.sample();
            pkg1.Covgrp_B.sample();
        end
    endtask    
endmodule