module DataMemory(clk, memWrite, memRead, address, wd, rd);

input wire clk; // clock
input wire memWrite; // write enable
input wire memRead; // read enable
input wire [31:0] address; // write address
input wire [31:0] wd; // write data

output wire [31:0] rd; // read data

reg [31:0] memory [0:31];
integer i;

// set all memory to 0
initial begin
    for(i = 0; i < 32; i++) begin
        memory[i] = 0;
    end
end

// Writing to memory
always @(posedge clk) begin
    if(memWrite) begin
        memory[address[6:2]] <= wd; // divide by 4 and only 32 slots of memory
    end
end

// Reading from memory
assign rd = (memRead) ? memory[address[6:2]] : 32'b0;

endmodule