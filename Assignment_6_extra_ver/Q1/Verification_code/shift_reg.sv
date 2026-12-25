////////////////////////////////////////////////////////////////////////////////
// Author: Kareem Waseem
// Course: Digital Verification using SV & UVM
//
// Description: Shift register Design 
//  
////////////////////////////////////////////////////////////////////////////////
module shift_reg (shift_reg_if.DUT shift_regif);
logic clk, reset, serial_in, direction, mode;
logic [5:0] datain;
logic [5:0] dataout;

assign clk = shift_regif.clk;
assign reset = shift_regif.reset;
assign serial_in = shift_regif.serial_in;
assign direction = shift_regif.direction;
assign mode = shift_regif.mode;
assign datain = shift_regif.datain;
assign shift_regif.dataout = dataout;

always @(posedge clk or posedge reset) begin
   if (reset)
      dataout <= 0;
   else
      if (mode) // rotate
         if (direction) // left
            dataout <= {datain[4:0], datain[5]};
         else
            dataout <= {datain[0], datain[5:1]};
      else // shift
         if (direction) // left
            dataout <= {datain[4:0], serial_in};
         else
            dataout <= {serial_in, datain[5:1]};
end
endmodule