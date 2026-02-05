`include "immgen.v"
`timescale 1ns/1ns

module immgen_tb();

reg [31:0] instruction;

wire [31:0] immediate;

ImmGen immgen(instruction, immediate);

initial begin
    $dumpfile("immgen.vcd");
    $dumpvars(0, immgen_tb);

    #10; // addi x1, x0, 5
    instruction = 32'b00000000010100000000000010010011; 

    #10;// addi x1, x0, -1
    instruction = 32'b11111111111100000000000010010011; 

    #10; // sw x5, 2(x0)
    instruction = 32'b00000000010100000010000000100011; 

    #10; // sw x5, -2(x0)
    instruction = 32'b11111110010100000010111110100011;

    #10; // add (should give default 0)
    instruction = 32'b00000000000000000000000000110011; 

    #10; // invalid opcode
    instruction = 32'b10101010101010101010101010101010; // Invalid opcode (should give default 0)

    #10;
    $finish;
end

endmodule
