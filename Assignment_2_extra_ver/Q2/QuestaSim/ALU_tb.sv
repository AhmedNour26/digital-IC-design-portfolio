module ALU_tb;
    import pkg::*;
    ALU_cc pkg1;

    logic clk, rst;
    ALU_cc::OPCODE_t opc;

    logic signed [3:0] A;
    logic signed [3:0] B;

    logic signed [4:0] C_DUT;
    logic signed [4:0] C_exp;

    integer errors, corrects;

    ALU_4_bit DUT (
        .clk(clk),
        .reset(rst),
        .Opcode(opc),	
        .A(A),	
        .B(B),
        .C(C_DUT) 
    );
    initial begin
        clk = 0;
        forever begin
            #10 clk = ~clk;
        end
    end

    initial begin
        //check_1
        errors = 0; corrects= 0;
        pkg1 = new();
        opc = pkg1.opc;
        //check_5
        repeat(20)begin
            void'(pkg1.randomize());
            A = pkg1.A;
            B = pkg1.B;
            rst = pkg1.rst;
            expected(A, B, rst, C_exp);
            check(C_exp, C_DUT);
        end

        //check_6
        opc = opc.next;
        repeat(20)begin
            void'(pkg1.randomize());
            A = pkg1.A;
            B = pkg1.B;
            rst = pkg1.rst;
            expected(A, B, rst, C_exp);
            check(C_exp, C_DUT);
        end

        //check_7
        opc = opc.next;
        repeat(20)begin
            void'(pkg1.randomize());
            A = pkg1.A;
            B = pkg1.B;
            rst = pkg1.rst;
            expected(A, B, rst, C_exp);
            check(C_exp, C_DUT);
        end

        //check_8
        opc = opc.next;
        repeat(20)begin
            void'(pkg1.randomize());
            A = pkg1.A;
            B = pkg1.B;
            rst = pkg1.rst;
            expected(A, B, rst, C_exp);
            check(C_exp, C_DUT);
        end
        
        repeat(100)begin
            void'(pkg1.randomize());
            A = pkg1.A;
            B = pkg1.B;
            rst = pkg1.rst;
            opc = pkg1.opc;
            expected(A, B, rst, C_exp);
            check(C_exp, C_DUT);
        end

        $display("test is done errors found = %d, correct found = %d", errors, corrects);
        $stop;
    end


    //check_3
    task expected (input logic signed [3:0] x, y, input logic rst, output logic signed [4:0] z);
        if (rst) begin
           z = 0; 
        end
        else begin
            if(opc == pkg::ALU_cc::ADD)begin
                z = x + y;
            end
            else if (opc == pkg::ALU_cc::SUB) begin
                z = x - y;
            end
            else if (opc == pkg::ALU_cc::NOT_A) begin
                z = ~x;
            end
            else if (opc == pkg::ALU_cc::REDUCTIONOR_B) begin
                z = |y;
            end
            else begin
                z = 0;
            end
        end
        @(negedge clk);
    endtask

    //check_4
    task check (input logic signed [4:0] x, y);
        if(x !== y)begin
            $display("Error in opcode = %s, expected = %d, found = %d", opc, x, y);
            errors = errors + 1;
        end
        else begin
            corrects = corrects + 1;
        end
    endtask
endmodule