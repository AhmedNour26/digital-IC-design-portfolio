import pkg::*;
module alu_seq(operand1, operand2, clk, rst, opcode, out);
  input logic signed [7:0] operand1, operand2;
  input clk, rst;
  input opcode_e opcode;
  output logic signed [7:0] out;

  always @(posedge clk) begin
    if (rst)
      out <= 0;
    else
      case (opcode)
        ADD:  out <= operand1 + operand2;
        SUB:  out <= operand1 - operand2;
        MULT: out <= operand1 * operand2;
        DIV:  out <= operand1 / operand2;
        default: out <= 0;
      endcase
  end
endmodule