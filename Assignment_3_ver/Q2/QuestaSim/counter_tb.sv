import pkg::*;
module counter_tb();
  counter_cc pkg1 = new();
  logic clk;
  logic rst_n;
  logic load_n;
  logic up_down;
  logic ce;
  logic [WIDTH-1:0] data_load;
  logic [WIDTH-1:0] count_out;
  logic max_count;
  logic zero;

  logic [WIDTH-1:0] expected_count;
  logic expected_max, expected_zero;

  int corrects = 0;
  int errors = 0;

  
  counter #(.WIDTH(WIDTH)) DUT (
    .clk(clk),
    .rst_n(rst_n),
    .load_n(load_n),
    .up_down(up_down),
    .ce(ce),
    .data_load(data_load),
    .count_out(count_out),
    .max_count(max_count),
    .zero(zero)
  );
  
  always @(posedge clk) begin
    if(!rst_n) begin
      expected_count <= 0;
    end
    else if(!load_n) begin
      expected_count <= data_load;
    end
    else if(ce) begin
      if(up_down) begin
        expected_count <= expected_count + 1;
      end
      else begin
        expected_count <= expected_count - 1;
      end
    end
  end

  assign expected_max = (expected_count == {WIDTH{1'b1}});
  assign expected_zero = (expected_count == 0);

  initial begin
    clk = 0;
    forever begin
      #5 clk = ~clk;
      pkg1.clk = clk;
    end
  end

  initial begin
    // counter_1
    assert_rst_n();

    // counter_2
    for(int i = 0; i < 1000; i++) begin
      if(pkg1.randomize()) begin
        rst_n = pkg1.rst_n;
        load_n = pkg1.load_n;
        ce = pkg1.ce;
        up_down = pkg1.up_down;
        data_load = pkg1.data_load;
        pkg1.count_out = count_out;
        $display("Up Counter - RST: %b, LOAD: %b, CE: %b, DATA: %0d", 
                 rst_n, load_n, ce, data_load);
        @(negedge clk);
        check_result();
      end
      else begin
        $display("failed");
      end
    end

    $display("found correct: %0d,and errorrs: %0d", corrects, errors);
    $stop;
  end

  task assert_rst_n();
    rst_n = 1;
    @(negedge clk);
    rst_n = 0;
    @(negedge clk);
    check_result();
    rst_n = 1;
  endtask

  task check_result();
    if((count_out !== expected_count) || (max_count !== expected_max) || (zero !== expected_zero)) begin
      $display("Mismatch: count_out = %0d, max_count = %b, zero = %b | Expected: count_out = %0d, max_count = %b, zero = %b", 
               count_out, max_count, zero, expected_count, expected_max, expected_zero);
      errors = errors + 1;
    end
    else begin
      corrects = corrects + 1;
    end
  endtask

endmodule