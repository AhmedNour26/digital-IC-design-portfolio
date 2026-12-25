module ALSU_GM (out, leds, A, B, opcode, clk, rst, cin, serial_in, 
            red_op_A, red_op_B, bypass_A, bypass_B, direction);

    parameter INPUT_PRIORITY = "A";
    parameter FULL_ADDER = "ON";

    input signed [2:0] A, B;
    input [2:0] opcode;
    input clk, rst, cin, serial_in, red_op_A, red_op_B, bypass_A, bypass_B, direction;

    output reg signed [5:0] out;
    output reg [15:0] leds;

    wire invalid_red_op, invalid_opcode, invalid;
    reg signed [2:0] A_reg, B_reg;
    reg [2:0] opcode_reg;

    reg signed [1:0] cin_reg; 
    reg serial_in_reg, red_op_A_reg, red_op_B_reg, bypass_A_reg, bypass_B_reg, direction_reg;

    wire signed [2:0] priority_var = (INPUT_PRIORITY == "A") ? A_reg : (INPUT_PRIORITY == "B") ?  B_reg : 0;

    assign invalid_red_op = (red_op_A_reg | red_op_B_reg) & (opcode_reg[1] | opcode_reg[2]);
    assign invalid_opcode = opcode_reg[1] & opcode_reg[2];
    assign invalid = invalid_red_op | invalid_opcode;
        
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            out <= 0;
            leds <= 0;
            cin_reg <= 0;
            red_op_B_reg <= 0;
            red_op_A_reg <= 0;
            bypass_B_reg <= 0;
            bypass_A_reg <= 0;
            direction_reg <= 0;
            serial_in_reg <= 0;
            opcode_reg <= 0;
            A_reg <= 0;
            B_reg <= 0;
        end

        else begin
            cin_reg       <= cin;
            red_op_B_reg  <= red_op_B;
            red_op_A_reg  <= red_op_A;
            bypass_B_reg  <= bypass_B;
            bypass_A_reg  <= bypass_A;
            direction_reg <= direction;
            serial_in_reg <= serial_in;
            opcode_reg    <= opcode;
            A_reg         <= A;
            B_reg         <= B;
            

            if (bypass_A_reg || bypass_B_reg) begin
                case ({bypass_A_reg, bypass_B_reg})
                    1: out <= B_reg;
                    2: out <= A_reg;
                    3: out <= priority_var;
                endcase
            end 
            
            else begin
                case ({opcode_reg, red_op_A_reg, red_op_B_reg})
                    6'b000_0_0: out <= A_reg | B_reg;
                    6'b000_0_1: out <= |B_reg;
                    6'b000_1_0: out <= |A_reg;
                    6'b000_1_1: out <= |priority_var;
                    6'b001_0_0: out <= A_reg ^ B_reg;
                    6'b001_0_1: out <= ^B_reg;
                    6'b001_1_0: out <= ^A_reg;
                    6'b001_1_1: out <= ^priority_var;
                    6'b010_0_0: out <= (FULL_ADDER == "ON") ? (A_reg + B_reg + cin_reg) : (A_reg + B_reg);
                    6'b011_0_0: out <= A_reg * B_reg;
                    6'b100_0_0: out <= direction_reg ? {out[4:0], serial_in_reg} : {serial_in_reg, out[5:1]};
                    6'b101_0_0: out <= direction_reg ? {out[4:0], out[5]} : {out[0], out[5:1]};
                    default   : out <= 0;         
                endcase
            end
        end        
    end 

    always @(posedge clk or posedge rst) begin
        if(rst) begin
            leds <= 0;
        end else begin
            if (invalid)
                leds <= ~leds;
            else
                leds <= 0;
        end
    end

endmodule