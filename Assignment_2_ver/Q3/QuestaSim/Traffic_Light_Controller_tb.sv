module Traffic_Light_Controller_tb;
    parameter timeU = 100_000;

    // DUT signals
    logic clk;
    logic rst;
    logic pedestrain;
    logic [11:0] leds;

    // Instantiate DUT
    Traffic_Light_Controller DUT (
    .clk(clk),
    .rst(rst),
    .pedestrain(pedestrain),
    .leds(leds)
    );

    // Clock generator 
    initial begin
        clk = 0;
        forever begin
            #5 clk = ~clk;
        end
    end

    // Monitor task
    task monitor_leds;
        $display("[%0t] LEDs : N=%b S=%b E=%b W=%b", $time, leds, leds[2:0], leds[5:3], leds[8:6], leds[11:9]);
    endtask

    // Stimulus
    initial begin
    // Initialize
    rst = 1;
    pedestrain = 0;
    #10;
    rst = 0;

    repeat (100*timeU) begin
        @(negedge clk);
        monitor_leds();
    end

    // Test pedestrian button
    pedestrain = 1;
    repeat (20*timeU) begin
        @(negedge clk);
        monitor_leds();
    end
    pedestrain = 0;

    repeat (20*timeU) begin
        @(negedge clk);
        monitor_leds();
    end

    $stop;
    end

endmodule
