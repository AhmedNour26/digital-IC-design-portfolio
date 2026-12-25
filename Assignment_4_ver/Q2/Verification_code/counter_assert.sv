module counter_sva (counter_int.DUT counter_if);

  always_comb begin
    if (!counter_if.rst_n)
      assert_reset: assert final (counter_if.count_out == 0);
  end

  property assert_count_out;
    @(posedge counter_if.clk) disable iff (!counter_if.rst_n) 
    (counter_if.load_n && !counter_if.ce) |-> (counter_if.count_out == $past(counter_if.count_out));
  endproperty

  property assert_loading;
    @(posedge counter_if.clk) disable iff (!counter_if.rst_n) 
    (!counter_if.load_n) |-> (counter_if.count_out == $past(counter_if.data_load));
  endproperty

  property assert_inc;
    @(posedge counter_if.clk) disable iff (!counter_if.rst_n) 
    (counter_if.load_n && counter_if.ce && counter_if.up_down) |-> (counter_if.count_out == ($past(counter_if.count_out) + 1));
  endproperty

  property assert_dec;
    @(posedge counter_if.clk) disable iff (!counter_if.rst_n) 
    (counter_if.load_n && counter_if.ce && !counter_if.up_down) |-> (counter_if.count_out == ($past(counter_if.count_out) - 1));
  endproperty

  property assert_zero;
    @(posedge counter_if.clk) disable iff (!counter_if.rst_n) 
    (counter_if.count_out == {counter_if.WIDTH{0}}) |-> (counter_if.zero == 1);
  endproperty

  property assert_max;
    @(posedge counter_if.clk) disable iff (!counter_if.rst_n) 
    (counter_if.count_out == {counter_if.WIDTH{1}}) |-> (counter_if.max_count == 1);
  endproperty

  assert property (assert_count_out);
  assert property (assert_loading);
  assert property (assert_inc);
  assert property (assert_dec);
  assert property (assert_zero);
  assert property (assert_max);

  cover property (assert_count_out);
  cover property (assert_loading);
  cover property (assert_inc);
  cover property (assert_dec);
  cover property (assert_zero);
  cover property (assert_max);

endmodule