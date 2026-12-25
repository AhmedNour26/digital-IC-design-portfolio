module ALSU_tb;
    import pkg::*;

    // Declare all variables before procedural blocks
    parameter INPUT_PRIORITY = "A";
    parameter FULL_ADDER = "ON";
    logic clk, cin, rst, red_op_A, red_op_B, bypass_A, bypass_B, direction, serial_in;
    logic signed [2:0] A, B;
    logic [15:0] leds_exp, leds_DUT;
    logic signed [5:0] out_exp, out_DUT;

    pkg::ALSU_cc pkg1;
    pkg::ALSU_cc::OPCODE_t opcode; 

    integer errors, corrects;

    // Instantiate DUT and Golden Model
    ALSU #(.INPUT_PRIORITY(INPUT_PRIORITY), .FULL_ADDER(FULL_ADDER)) DUT (
        .A(A), .B(B), .cin(cin), .serial_in(serial_in), .red_op_A(red_op_A), 
        .red_op_B(red_op_B), .opcode(opcode), .bypass_A(bypass_A), .bypass_B(bypass_B), 
        .clk(clk), .rst(rst), .direction(direction), .leds(leds_DUT), .out(out_DUT)
    );

    ALSU_GM #(.INPUT_PRIORITY(INPUT_PRIORITY), .FULL_ADDER(FULL_ADDER)) Golden_model (
        .out(out_exp), .leds(leds_exp), .A(A), .B(B), .opcode(opcode), .clk(clk), 
        .rst(rst), .cin(cin), .serial_in(serial_in), .red_op_A(red_op_A), 
        .red_op_B(red_op_B), .bypass_A(bypass_A), .bypass_B(bypass_B), .direction(direction)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Test stimulus
    initial begin
        errors = 0; 
        corrects = 0;
        pkg1 = new();
        
        rst = 1; 
        #10 rst = 0;

        pkg1.C127 = 1; 
        pkg1.C8 = 0;

        repeat (300) begin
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
            sample_cvr_gp(); 
            check(leds_exp, leds_DUT, out_exp, out_DUT);
        end
        
        pkg1.C127 = 0; 
        pkg1.C8 = 1; 
        rst = 0;
        bypass_A = 0; 
        bypass_B = 0;
        red_op_A = 0; 
        red_op_B = 0;

        void'(pkg1.randomize());

        for (int i = 0; i < 6; i++) begin
            opcode = pkg1.opcode_f[i]; // Use opcode_f for unique opcodes
            void'(pkg1.randomize()); // Randomize other fields
            A = pkg1.A;
            B = pkg1.B;
            cin = pkg1.cin;
            serial_in = pkg1.serial_in;
            direction = pkg1.direction;
            sample_cvr_gp(); 
            check(leds_exp, leds_DUT, out_exp, out_DUT);
        end

        $display("Test is done: errors found = %d, correct found = %d", errors, corrects);
        $stop;
    end

    // Check task
    task check(input logic [15:0] leds_exp, leds_DUT, input logic signed [5:0] out_exp, out_DUT);
        @(negedge clk);
        if (leds_exp !== leds_DUT || out_exp !== out_DUT) begin
            $display("Error: expected leds=%h, found=%h ; expected out=%0d, found=%0d", 
                     leds_exp, leds_DUT, out_exp, out_DUT);
            errors = errors + 1;
        end else begin
            corrects = corrects + 1;
        end
    endtask
    
    task sample_cvr_gp();
        pkg1.cvr_gp.start();
        if (!rst && !bypass_A && !bypass_B) begin
            pkg1.cvr_gp.sample();
        end
        pkg1.cvr_gp.stop();
    endtask

endmodule