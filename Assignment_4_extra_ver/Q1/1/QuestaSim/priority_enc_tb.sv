module priority_enc_tb;
    logic clk_tb, rst_tb, valid_tb;
    logic [3:0] D_tb;
    logic [1:0] Y_tb;
    int error_counter, correct_counter;

    priority_enc DUT (.clk(clk_tb), .rst(rst_tb), .D(D_tb), .Y(Y_tb), .valid(valid_tb));

    initial begin
        clk_tb = 0;
        forever begin
            #1 clk_tb = ~clk_tb;
        end
    end

    initial begin
        //Check_1
        rst_tb = 0;
        @(negedge clk_tb);
        
        rst_tb = 1;
        #3;
        rst_tb = 0;

        //Check_2
        D_tb = 1;
        check(rst_tb, D_tb, 3, 1);
        D_tb = 2;
        check(rst_tb, D_tb, 2, 1);
        D_tb = 3;
        check(rst_tb, D_tb, 3, 1);
        D_tb = 4;
        check(rst_tb, D_tb, 1, 1);
        D_tb = 5;
        check(rst_tb, D_tb, 3, 1);
        D_tb = 6;
        check(rst_tb, D_tb, 2, 1);
        D_tb = 7;
        check(rst_tb, D_tb, 3, 1);
        D_tb = 8;
        check(rst_tb, D_tb, 0, 1);
        D_tb = 9;
        check(rst_tb, D_tb, 3, 1);
        D_tb = 10;
        check(rst_tb, D_tb, 2, 1);
        D_tb = 11;
        check(rst_tb, D_tb, 3, 1);
        D_tb = 12;
        check(rst_tb, D_tb, 1, 1);
        D_tb = 13;
        check(rst_tb, D_tb, 3, 1);
        D_tb = 14;
        check(rst_tb, D_tb, 2, 1);
        D_tb = 0;
        check(rst_tb, D_tb, 0, 0);
        D_tb = 15;
        check(rst_tb, D_tb, 3, 1);
        

        $display("test is done with correct tests: %d, errors: %d out of: %d", correct_counter, error_counter, (correct_counter+error_counter));
        $stop;
    end

    task check (input logic rst, input logic [3:0] x, input [1:0] y, input logic z);
        logic [1:0] temp1;  
        @(negedge clk_tb);
        if(rst)begin
            if(Y_tb !== y || valid_tb !== z)begin
                $display("incorrect result in reset operation as expected Y = %d, Valid = %b, found Y= %d, Valid= %b", y, z, Y_tb, valid_tb);
                error_counter = error_counter + 1;
            end
        end
        else begin
            if((Y_tb !== y || valid_tb !== z) && x !== 0)begin
                $display("incorrect result in Function operation at range 1:15 as expected Y = %d, Valid = %b, found Y= %d, Valid= %b", y, z, Y_tb, valid_tb);
                error_counter = error_counter + 1;
            end
            else if (x === 0 && valid_tb !== z) begin
                $display("incorrect result in Function operation at 0 as expected Valid = %b, found Valid= %b", z, valid_tb);
                error_counter = error_counter + 1;
            end
            else begin
                correct_counter = correct_counter + 1;
            end
        end
        
    endtask

    property p_not_valid;
        @(posedge clk_tb) disable iff (rst_tb) (D_tb[3:0] == 0) |=> (valid_tb == 0);
    endproperty

    property p_valid;
        @(posedge clk_tb) disable iff (rst_tb) (D_tb[3:0] > 0) |=> (valid_tb == 1);
    endproperty

    property p_y_00;
        @(posedge clk_tb) disable iff (rst_tb) (D_tb[3] == 1 && D_tb[2:0] == 0) |=> (Y_tb == 0);
    endproperty

    property p_y_01;
        @(posedge clk_tb) disable iff (rst_tb) (D_tb[2] == 1 && D_tb[1:0] == 0) |=> (Y_tb == 1);
    endproperty

    property p_y_10;
        @(posedge clk_tb) disable iff (rst_tb) (D_tb[1] == 1 && D_tb[0] == 0) |=> (Y_tb == 2);
    endproperty

    property p_y_11;
        @(posedge clk_tb) disable iff (rst_tb) (D_tb[0] == 1) |=> (Y_tb == 3);
    endproperty

    assert property (p_not_valid);
    cover property (p_not_valid);

    assert property (p_valid);
    cover property (p_valid);

    assert property (p_y_00);
    cover property (p_y_00);

    assert property (p_y_01);
    cover property (p_y_01);

    assert property (p_y_10);
    cover property (p_y_10);

    assert property (p_y_11);
    cover property (p_y_11);
endmodule