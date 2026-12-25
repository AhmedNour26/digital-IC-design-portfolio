module my_mem_tb;
    localparam TESTS = 100;

    logic clk, write, read;
    logic [7:0] data_in, data_out;
    logic [15:0] address;


    int address_array[];
    byte data_to_write_array[];
    byte data_read_queue[$];                   
    byte data_read_expect_assoc[int];          

    int errors = 0, corrects = 0;

    my_mem DUT (
        .clk(clk),
        .write(write),
        .read(read),
        .data_in(data_in),
        .address(address),
        .data_out(data_out)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;  
    end

    initial begin
        //my_mem_1
        stimulus_gen();
        golden_model();

        //my_mem_2
        for (int i = 0; i < TESTS; i++) begin
            @(negedge clk);
            write   = 1; read = 0;
            address = address_array[i];
            data_in = data_to_write_array[i];
        end

        //my_mem_3
        for (int i = 0; i < TESTS; i++) begin
            read    = 1; write = 0;
            address = address_array[i];
            @(negedge clk);
            check(address, data_out);
            data_read_queue.push_back(data_out);
        end

        //my_mem_4
        $display("test done foundt Correct: %d,and Errors: %d", corrects, errors);
        $display("Data read queue contents:");
        while (data_read_queue.size() > 0) begin
            $write("%0h ", data_read_queue.pop_front());
        end

        $stop;
    end

    task stimulus_gen;
        address_array       = new[TESTS];
        data_to_write_array = new[TESTS];
        for (int i = 0; i < TESTS; i++) begin
            address_array[i]       = $urandom_range(0, 16'hFFFF);
            data_to_write_array[i] = $urandom_range(0, 255);
        end
    endtask

    task golden_model;
        for (int i = 0; i < TESTS - 1; i++) begin
            data_read_expect_assoc[address_array[i]] = data_to_write_array[i];
        end
    endtask

    task check(input int addr, input byte dut_val);
        if (dut_val !== data_read_expect_assoc[addr]) begin
            $display("ERROR: Addr=%0h, Expected=%0h, Got=%0h", addr, data_read_expect_assoc[addr], dut_val);
            errors = errors + 1;
        end else begin
            corrects= corrects + 1;
        end
    endtask
endmodule