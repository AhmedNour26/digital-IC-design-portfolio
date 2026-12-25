module q4;

bit [23:0] mem[int];

initial begin
    mem[0]      = 24'hA50400; 
    mem[32'h400] = 24'h123456; 
    mem[32'h401] = 24'h789ABC; 
    mem[32'hF_FFFF] = 24'h0F1E2D; 

    $display("the number of elements is %d", mem.num());
    
    foreach (mem[i]) begin
        $display("memory address at %h = %h", i, mem[i]);
    end
end

endmodule