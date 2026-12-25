module adder_tb ();
    localparam MAXPOS = 7;
    localparam ZERO = 0;
    localparam MAXNEG = -8;

    logic signed [3:0] A_tb, B_tb;
    logic signed [4:0] c_exp;
    logic clk_tb, reset_tb;
    logic signed [4:0] c_DUT;
    integer correct_counter, error_counter;

    integer i;
    integer j;

    adder DUT (clk_tb, reset_tb, A_tb, B_tb, c_DUT);

    initial begin
        clk_tb = 0;
        forever begin
            #10 clk_tb = ~clk_tb;
        end
    end

    initial begin
        error_counter = 0; correct_counter= 0;

        #0 A_tb = 0; B_tb = 0; reset_tb = 0; c_exp = 0;

        //Drive_3
        @(negedge clk_tb);
        for (i=0; i<4; i=i+1) begin
            input_data(i, A_tb);
            for (j=0; j<4; j=j+1) begin
                input_data(j, B_tb);
                adder_func(A_tb, B_tb, c_exp);
                #1 check(1, c_exp, c_DUT);
            end 
            
        end

        repeat(100)begin
            //Drive_1
            reset_tb = $random;

            //Drive_2
            #10 A_tb = $random; B_tb = $random; 

            if (reset_tb) begin
                //Check_1
                reset_func(reset_tb, c_exp);
                #1 check(0, c_exp, c_DUT);
            end
            else begin
                //Check_2
                adder_func(A_tb, B_tb, c_exp);
                #1 check(1, c_exp, c_DUT);
            end        
        end

        $display("Test done number of Errors = %d and correct was = %d", error_counter, correct_counter);
        $finish;
    end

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

    task reset_func (input reset, output signed [4:0] z);
        if(reset === 1)begin
            z = 0;
        end
    endtask
    
    task adder_func (input signed [3:0] temp1, temp2, output signed [4:0] out1);
        @(negedge clk_tb);
        out1 = temp1 + temp2;
    endtask

    task check (input bit x, input signed [4:0] in1, in2);
        @(negedge clk_tb);
        if(in1 !== in2 && x)begin
            $display("incorrect result at adder functionality, c exp :%h and c DUT: %h", in1, in2);
            error_counter = error_counter + 1;
        end 
        else if (in1 !== in2 && !x) begin
            $display("incorrect result at Reset functionality, c exp :%h and c DUT: %h", in1, in2);
            error_counter = error_counter + 1;
        end
        else begin
            correct_counter = correct_counter + 1;
        end
    endtask


endmodule