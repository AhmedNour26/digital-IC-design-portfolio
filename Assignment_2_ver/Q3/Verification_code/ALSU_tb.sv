module ALSU_tb;
    import pkg::*;
    ALSU_cc pkg1;

    parameter INPUT_PRIORITY = "A";
    parameter FULL_ADDER = "ON";
    logic clk, cin, rst, red_op_A, red_op_B, bypass_A, bypass_B, direction, serial_in;
    logic signed [2:0] A, B;
    logic [15:0] leds_exp, leds_DUT;
    logic signed [5:0] out_exp, out_DUT;
    ALSU_cc::OPCODE_t opcode;
    
    integer errors, corrects;
    

    ALSU #(.INPUT_PRIORITY(INPUT_PRIORITY), .FULL_ADDER(FULL_ADDER)) DUT (A, B, cin, serial_in, red_op_A, red_op_B, opcode, bypass_A, bypass_B, clk, rst, direction, leds_DUT, out_DUT);

    ALSU_GM #(.INPUT_PRIORITY(INPUT_PRIORITY), .FULL_ADDER(FULL_ADDER)) Golden_model (out_exp, leds_exp, A, B, opcode, clk, rst, cin, serial_in, red_op_A, red_op_B, bypass_A, bypass_B, direction);

    initial begin
        clk = 0;
        forever begin
            #5 clk = ~clk;
        end
    end

    initial begin
        errors = 0; corrects= 0;
        pkg1 = new();
        //ALSU_1
        rst = 1;
        #10 rst = 0;

        //ALSU_2
        repeat(300)begin
            void'(pkg1.randomize());
            opcode = pkg1.opcode;
            rst = pkg1.rst; 
            cin = pkg1.cin; 
            red_op_A = pkg1.red_op_A; 
            red_op_B = pkg1.red_op_B; 
            bypass_A = pkg1.bypass_A; 
            bypass_B = pkg1.bypass_B; 
            direction = pkg1.direction; 
            serial_in = pkg1.serial_in; 
            A = pkg1.A; 
            B = pkg1.B; 
            check(leds_exp, leds_DUT, out_exp, out_DUT);
        end
        
        $display("test is done errors found = %d, correct found = %d", errors, corrects);
        $stop;
    end
    
    task check (input logic [15:0] t1e, t1d, input logic signed [5:0] t2e, t2d);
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