module assertions(ALSU_if.DUT ALSU_int);

always_comb begin
        if (ALSU_int.rst) begin
            ASSERT_RESET: assert final((ALSU_int.out == 0) && (ALSU_int.leds == 0));
        end
    end

property bypass_A_p;
    @(posedge ALSU_int.clk) disable iff(ALSU_int.rst)
    (ALSU_int.bypass_A && !ALSU_int.bypass_B)
    |-> ##2 (ALSU_int.out == ($past(ALSU_int.A, 2)));
endproperty
ASSERT_BYPASS_A: assert property (bypass_A_p);

property bypass_B_p;
    @(posedge ALSU_int.clk) disable iff(ALSU_int.rst)
    (!ALSU_int.bypass_A && ALSU_int.bypass_B)
    |-> ##2 (ALSU_int.out == ($past(ALSU_int.B, 2)));
endproperty
ASSERT_BYPASS_B: assert property (bypass_B_p);

property bypass_both_p;
    @(posedge ALSU_int.clk) disable iff(ALSU_int.rst)
    (ALSU_int.bypass_A && ALSU_int.bypass_B)
    |-> ##2 (ALSU_int.out == ($past(ALSU_int.A, 2)));
endproperty
ASSERT_BYPASS_BOTH: assert property (bypass_both_p);

property or_operation_p;
    @(posedge ALSU_int.clk) disable iff(ALSU_int.rst)
    (ALSU_int.opcode == 3'h0) && 
    (!ALSU_int.red_op_A && !ALSU_int.red_op_B && !ALSU_int.bypass_A && !ALSU_int.bypass_B)
    |-> ##2 (ALSU_int.out == ($past(ALSU_int.A, 2) | $past(ALSU_int.B, 2)));
endproperty
ASSERT_OR_OPERATION: assert property (or_operation_p);

property xor_operation_p;
    @(posedge ALSU_int.clk) disable iff(ALSU_int.rst)
    (ALSU_int.opcode == 3'h1) && 
    (!ALSU_int.red_op_A && !ALSU_int.red_op_B && !ALSU_int.bypass_A && !ALSU_int.bypass_B)
    |-> ##2 (ALSU_int.out == ($past(ALSU_int.A, 2) ^ $past(ALSU_int.B, 2)));
endproperty
ASSERT_XOR_OPERATION: assert property (xor_operation_p);

property add_operation_p;
    @(posedge ALSU_int.clk) disable iff(ALSU_int.rst)
    (ALSU_int.opcode == 3'h2) && 
    (!DUT.invalid && !ALSU_int.red_op_A && !ALSU_int.red_op_B && !ALSU_int.bypass_A && !ALSU_int.bypass_B)
    |-> ##2 (ALSU_int.out == ($past(ALSU_int.A, 2) + $past(ALSU_int.B, 2) + $past(DUT.cin_reg, 1)));
endproperty
ASSERT_ADD_OPERATION: assert property (add_operation_p);

property mult_operation_p;
    @(posedge ALSU_int.clk) disable iff(ALSU_int.rst)
    (ALSU_int.opcode == 3'h3) && 
    (!DUT.invalid && !ALSU_int.red_op_A && !ALSU_int.red_op_B && !ALSU_int.bypass_A && !ALSU_int.bypass_B)
    |-> ##2 (ALSU_int.out == ($past(ALSU_int.A, 2) * $past(ALSU_int.B, 2)));
endproperty
ASSERT_MULT_OPERATION: assert property (mult_operation_p);

property red_or_A_p;
    @(posedge ALSU_int.clk) disable iff(ALSU_int.rst)
    (ALSU_int.opcode == 3'h0) && 
    (ALSU_int.red_op_A && !ALSU_int.red_op_B && !ALSU_int.bypass_A && !ALSU_int.bypass_B)
    |-> ##2 (ALSU_int.out == (|$past(ALSU_int.A, 2)));
endproperty
ASSERT_RED_OR_A: assert property (red_or_A_p);

property red_or_B_p;
    @(posedge ALSU_int.clk) disable iff(ALSU_int.rst)
    (ALSU_int.opcode == 3'h0) && 
    (ALSU_int.red_op_B && !ALSU_int.red_op_A && !ALSU_int.bypass_A && !ALSU_int.bypass_B)
    |-> ##2 (ALSU_int.out == (|$past(ALSU_int.B, 2)));
endproperty
ASSERT_RED_OR_B: assert property (red_or_B_p);

property red_xor_A_p;
    @(posedge ALSU_int.clk) disable iff(ALSU_int.rst)
    (ALSU_int.opcode == 3'h1) && 
    (ALSU_int.red_op_A && !ALSU_int.red_op_B && !ALSU_int.bypass_A && !ALSU_int.bypass_B)
    |-> ##2 (ALSU_int.out == (^$past(ALSU_int.A, 2)));
endproperty
ASSERT_RED_XOR_A: assert property (red_xor_A_p);

property red_xor_B_p;
    @(posedge ALSU_int.clk) disable iff(ALSU_int.rst)
    (ALSU_int.opcode == 3'h1) && 
    (ALSU_int.red_op_B && !ALSU_int.red_op_A && !ALSU_int.bypass_A && !ALSU_int.bypass_B)
    |-> ##2 (ALSU_int.out == (^$past(ALSU_int.B, 2)));
endproperty
ASSERT_RED_XOR_B: assert property (red_xor_B_p);

property shift_left_p;
    @(posedge ALSU_int.clk) disable iff(ALSU_int.rst)
    (ALSU_int.opcode == 3'h4) && (!ALSU_int.red_op_A && !ALSU_int.red_op_B && ALSU_int.direction && !ALSU_int.bypass_A && !ALSU_int.bypass_B)
    |-> ##2 (ALSU_int.out == { $past(ALSU_int.out[4:0], 1), $past(ALSU_int.serial_in, 2) });
endproperty
ASSERT_SHIFT_LEFT: assert property (shift_left_p);

property shift_right_p;
    @(posedge ALSU_int.clk) disable iff(ALSU_int.rst)
    (ALSU_int.opcode == 3'h4) && (!ALSU_int.red_op_A && !ALSU_int.red_op_B && !ALSU_int.direction && !ALSU_int.bypass_A && !ALSU_int.bypass_B)
    |-> ##2 (ALSU_int.out == { $past(ALSU_int.serial_in, 2), $past(ALSU_int.out[5:1], 1) });
endproperty
ASSERT_SHIFT_RIGHT: assert property (shift_left_p);

property rotate_left_p;
    @(posedge ALSU_int.clk) disable iff(ALSU_int.rst)
    (ALSU_int.opcode == 3'h5) && (!ALSU_int.red_op_A && !ALSU_int.red_op_B && ALSU_int.direction && !ALSU_int.bypass_A && !ALSU_int.bypass_B)
    |-> ##2 (ALSU_int.out == { $past(ALSU_int.out[4:0], 1), $past(ALSU_int.out[5], 1) });
endproperty
ASSERT_ROTATE_LEFT: assert property (rotate_left_p);

property rotate_right_p;
    @(posedge ALSU_int.clk) disable iff(ALSU_int.rst)
    (ALSU_int.opcode == 3'h5) && (!ALSU_int.red_op_A && !ALSU_int.red_op_B && !ALSU_int.direction && !ALSU_int.bypass_A && !ALSU_int.bypass_B)
    |-> ##2 (ALSU_int.out == {$past(ALSU_int.out[0], 1), $past(ALSU_int.out[5:1]) });
endproperty
ASSERT_ROTATE_RIGHT: assert property (rotate_right_p);

// --- LEDS
property leds_invalid_p;
  @(posedge ALSU_int.clk) disable iff (ALSU_int.rst)
  ($past(DUT.invalid,1)) |-> (ALSU_int.leds == ~$past(ALSU_int.leds,1));
endproperty
ASSERT_LEDS_invalid: assert property (leds_invalid_p);

property leds_valid_p;
  @(posedge ALSU_int.clk) disable iff (ALSU_int.rst)
  (!$past(DUT.invalid,1)) |-> (ALSU_int.leds == 0);
endproperty
ASSERT_LEDS_VALID: assert property (leds_valid_p);
  
endmodule