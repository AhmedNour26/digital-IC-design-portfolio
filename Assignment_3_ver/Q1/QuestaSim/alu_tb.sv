import pkg::*;
module alu_tb;
    alu_seq_cc tr = new();
    logic signed [7:0] operand1, operand2, out;
    opcode_e opcode;
    bit clk, rst;

    logic [7:0] expected_out;
    int corrects = 0, errors = 0;

    initial begin
        clk = 0;
        forever begin
            #5 clk = ~clk;
            tr.clk = clk;
        end
    end

    alu_seq dut(
            .operand1(operand1), 
            .operand2(operand2), 
            .clk(clk), 
            .rst(rst), 
            .opcode(opcode), 
            .out(out)
    );

    initial begin
        assert_rst();
        repeat (1000) begin
            assert(tr.randomize());
            operand1 = tr.operand1;
            operand2 = tr.operand2;
            opcode = tr.opcode;
            @(negedge clk);
            golden_model();
            check();
        end
        $display("Correct Count: %d, errors: %d", corrects, errors);
        $stop;
    end

    task assert_rst();
        rst = 0;
        @(negedge clk);
        rst = 1;
        @(negedge clk);
        rst = 0;
    endtask

    task golden_model();
        case (opcode)
            ADD:  expected_out = operand1 + operand2;
            SUB:  expected_out = operand1 - operand2;
            MULT: expected_out = operand1 * operand2;
            DIV:  expected_out = operand1 / operand2;
            default: expected_out = 0;
        endcase
    endtask

    task check();
        if (out == expected_out) begin
            $display("found = %h,and Expected out = %h", out, expected_out);
            corrects = corrects + 1;
        end else begin
            $display("found out = %h,and Expected out = %h", out, expected_out);
            errors = errors + 1;
        end
    endtask
endmodule