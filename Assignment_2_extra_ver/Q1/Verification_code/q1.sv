module q1;
    typedef bit [11:0] C_t;

    C_t my_array [4]; 
    integer i;

    initial begin
        my_array[0] = 12'h012;
        my_array[1] = 12'h345;
        my_array[2] = 12'h678;
        my_array[3] = 12'h9AB;

        for (i = 0; i<=3; i=i+1) begin
            $display("for_loop: bits [5:4] in %d integer = %h", i+1, my_array [i] [5:4]);
        end

        foreach (my_array[i]) begin
            $display("foreach : bits [5:4] in %d integer = %h", i+1, my_array [i] [5:4]);
        end
    end



endmodule