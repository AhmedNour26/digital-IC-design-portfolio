module config_tb;
    bit clk;
    bit reset;
    bit write;
    bit [15:0] data_in;
    bit [2:0] address;
    logic [15:0] data_out;

    typedef enum {adc0_reg, adc1_reg, temp_sensor0_reg, temp_sensor1_reg, analog_test, digital_test, amp_gain, digital_config} reg_t;

    bit [15:0] reset_assoc[string];
    int errors = 0, corrects = 0;
    reg_t reg1;

    config_reg DUT (
        .clk(clk),
        .reset(reset),
        .write(write),
        .data_in(data_in),
        .address(address),
        .data_out(data_out)
    );

    initial begin
        clk = 0;
        forever begin
            #1 clk = ~clk;
        end
    end

    initial begin
    reset_assoc["ADC0_REG"] = 16'hFFFF;
    reset_assoc["ADC1_REG"] = 16'h0;
    reset_assoc["TEMP_SENSOR0_REG"] = 16'h0;
    reset_assoc["TEMP_SENSOR1_REG"] = 16'h0;
    reset_assoc["ANALOG_TEST"] = 16'hABCD;
    reset_assoc["DIGITAL_TEST"] = 16'h0;
    reset_assoc["AMP_GAIN"] = 16'h0;
    reset_assoc["DIGITAL_CONFIG"] = 16'h1;

    //CONFIG_1
    assert_reset();

    //CONFIG_2
    write = 1;
    
    for (int i=0;i<8;i++) begin
        address = reg1;
        data_in = 16'hFFFF;
        @(negedge clk);
        reg1 = reg1.next;
    end

    write = 0;

    for (int i=0;i<8;i++) begin
        address = reg1;
        check(reg1.name, 16'hFFFF, data_out);
        reg1 = reg1.next;
    end

    //CONFIG_1
    assert_reset();

    //CONFIG_3

    for (int i=0;i<8;i++) begin
        for (int j=0;j<16;j++) begin
            address = reg1;
            data_in = 0;
            data_in[j]=1;
            write = 1;
            @(negedge clk);
            write = 0;
            check(reg1.name, data_in, data_out);
            reg1 = reg1.next;
        end 
    end 

    $display("test done and found error = %d and correct = %d", errors, corrects);
    $stop;
end 

task check(input string reg_now, input bit [15:0] te, td);
    @(negedge clk);
    if (te != td) begin
        $display("%s: ",reg_now);
        $display("ii. Expected Behavior: Read %h",te);
        $display("iii. Observed Behavior: Read %h",td);
        errors++;
    end
    else
        corrects++;
endtask 

task assert_reset;
    reset = 0; 
    #3;
    reset = 1;
    for (int i=0;i<reg1.last+1;i++) begin
        address = reg1;
        check(reg1.name, reset_assoc[reg1.name], data_out);
        reg1 = reg1.next;
    end
    reset = 0;
endtask
endmodule