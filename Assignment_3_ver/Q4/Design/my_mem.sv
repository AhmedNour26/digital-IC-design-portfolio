module my_mem(
    input  logic        clk,
    input  logic        write,
    input  logic        read,
    input  logic [7:0]  data_in,
    input  logic [15:0] address,
    output logic [8:0]  data_out //parity bit
);
    // Declare a 9-bit associative array using the logic data type & the key of int datatype 
    logic [8:0] mem_array[int];

    always_ff @(posedge clk) begin
        if (write) begin
            mem_array[address] = {(~^data_in), data_in}; 
        end
        else if (read) begin
            data_out <= mem_array[address];  //non blocking 
        end
    end

endmodule
