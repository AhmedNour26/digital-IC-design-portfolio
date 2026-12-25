module FSM_010_GM (y, count, x, clk, rst);
	parameter IDLE  = 0;
	parameter ZERO  = 1;
	parameter ONE   = 2;
	parameter STORE = 3; 

	input clk, rst, x;
	output y;
	output reg [9:0] count;

	reg [1:0] cs, ns;

    assign y = (cs == STORE)? 1: 0;

    //State Memory 
    always @(posedge clk or posedge rst) begin
		if(rst) begin
			cs <= IDLE;
		end
		else begin
			cs <= ns;
		end
	end

    //Next State logic
	always @(*) begin
		case (cs)
			IDLE:begin
                    if (x)
                        ns = IDLE;
                    else 
                        ns = ZERO;
                end

			ZERO:begin
                    if (x)
                        ns = ONE;
                    else 
                        ns = ZERO;
                end

			ONE:begin
                    if (x)
                        ns = IDLE;
                    else 
                        ns = STORE;
                end
                
			STORE:begin
                    if (x)
                        ns = IDLE;
                    else 
                        ns = ZERO;
                end
                
			default: ns = IDLE;
		endcase
	end

    //output logic
	always @(posedge clk or posedge rst) begin
		if(rst) begin
			count <= 0;
		end
		else begin
			if (cs == STORE)begin
                count <= count + 1;
            end
		end
	end

endmodule