interface ALSU_if(clk);
    import pkg_shared::*;
    parameter INPUT_PRIORITY = "A";
    parameter FULL_ADDER = "ON"; 
    
    input clk;
    logic cin, rst, red_op_A, red_op_B, bypass_A, bypass_B, direction, serial_in;
    logic [2:0] opcode;
    logic signed [2:0] A, B;
    logic [15:0] leds;
    logic signed [5:0] out;

    modport DUT (
    input A, B, cin, rst, red_op_A, red_op_B, bypass_A, bypass_B, direction, serial_in, opcode, clk,
    output out, leds
    );
endinterface