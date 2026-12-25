module ALU_tb;
    localparam MAXPOS = 7;
    localparam ZERO = 0;
    localparam MAXNEG = -8;

    logic clk_tb, rst_tb;
    logic [1:0] opcode_tb;
    logic signed [3:0] A_tb;
    logic signed [3:0] B_tb;

    logic signed [4:0] C_DUT;
    logic signed [4:0] C_exp;

    integer i;
    integer j;

    integer errors, corrects;

    ALU_4_bit DUT (
        .clk(clk_tb),
        .reset(rst_tb),
        .Opcode(opcode_tb),	
        .A(A_tb),	
        .B(B_tb),
        .C(C_DUT) 
    );
    initial begin
        clk_tb = 0;
        forever begin
            #10 clk_tb = ~clk_tb; 
        end
    end

    initial begin
        //check_1
        errors = 0; corrects= 0;
        rst_tb = 0; A_tb = 0; B_tb = 0; C_exp = 0;
        @(negedge clk_tb); 
        
        rst_tb = 1;
        @(negedge clk_tb);
        
        rst_tb = 0;
        @(negedge clk_tb);
        
        //check_5
        opcode_tb = 0;
        for (i=0; i<4; i=i+1) begin
            input_data(i, A_tb);
            for (j=0; j<4; j=j+1) begin
                input_data(j, B_tb);
                expected(A_tb, B_tb, opcode_tb, C_exp);
                check(C_exp, C_DUT, opcode_tb);
            end 
        end

        //check_6
        opcode_tb = 1;
        for (i=0; i<4; i=i+1) begin
            input_data(i, A_tb);
            for (j=0; j<4; j=j+1) begin
                input_data(j, B_tb);
                expected(A_tb, B_tb, opcode_tb, C_exp);
                check(C_exp, C_DUT, opcode_tb);
            end 
        end

        //check_7
        opcode_tb = 2;
        for (i=0; i<4; i=i+1) begin
            input_data(i, A_tb);
            expected(A_tb, B_tb, opcode_tb, C_exp);
            check(C_exp, C_DUT, opcode_tb); 
        end

        //check_8
        opcode_tb = 3;
        for (j=0; j<4; j=j+1) begin
            input_data(j, B_tb);
            expected(A_tb, B_tb, opcode_tb, C_exp);
            check(C_exp, C_DUT, opcode_tb);
        end 
        
        //check_9
        A_tb = 5; B_tb = 4'b1011; opcode_tb = 0;
        
        //check_10
        for (i = 0; i<4; i=i+1) begin
            expected(A_tb, B_tb, opcode_tb, C_exp);
            check(C_exp, C_DUT, opcode_tb); 
            opcode_tb = opcode_tb + 1;
        end

        $display("test is done errors found = %d, correct found = %d", errors, corrects);
        $stop;
    end

    //check_2
    task input_data (input integer t1, output logic signed [3:0] x);
        if (t1 == 0) begin
            x = MAXPOS;
        end
        else if (t1 == 1) begin
            x = ZERO;
        end
        else if (t1 == 2) begin
            x = MAXNEG;
        end
        
    endtask

    //check_3
    task expected (input logic signed [3:0] x, y,input logic [1:0] op, output logic signed [4:0] z);
        if(op == 0)begin
            z = x + y;
        end
        else if (op == 1) begin
            z = x - y;
        end
        else if (op == 2) begin
            z = ~x;
        end
        else if (op == 3) begin
            z = |y;
        end
        @(negedge clk_tb);
    endtask

    //check_4
    task check (input logic signed [4:0] x, y, input logic [1:0] op);
        if(x !== y)begin
            $display("Error in opcode = %d, expected = %d, found = %d", op, x, y);
            errors = errors + 1;
        end
        else begin
            corrects  =corrects + 1;
        end
    endtask

    property p_ADD;
        @(posedge clk_tb) disable iff (rst_tb) (opcode_tb == 0) |=> (C_DUT == $past(A_tb) + $past(B_tb));
    endproperty

    property p_SUB;
        @(posedge clk_tb) disable iff (rst_tb) (opcode_tb == 1) |=> (C_DUT == $past(A_tb) - $past(B_tb));
    endproperty

    property p_NOT_A;
        @(posedge clk_tb) disable iff (rst_tb) (opcode_tb == 2) |=> (C_DUT == ~$past(A_tb));
    endproperty

    property p_REDUCTION_B;
        @(posedge clk_tb) disable iff (rst_tb) (opcode_tb == 3) |=> (C_DUT == |$past(B_tb));
    endproperty

    assert property (p_ADD);
    cover property (p_ADD);

    assert property (p_SUB);
    cover property (p_SUB);

    assert property (p_NOT_A);
    cover property (p_NOT_A);

    assert property (p_REDUCTION_B);
    cover property (p_REDUCTION_B);

endmodule