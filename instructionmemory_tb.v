`include "instructionmemory.v"
`timescale 1ns/1ns

module instructionmemory_tb();

reg [31:0] address;

wire [31:0] instruction;

InstructionMemory instructionmemory(address, instruction);

initial begin
    $dumpfile("instructionmemory.vcd");
    $dumpvars(0, instructionmemory_tb);

    address = 0; // memory[0]

    #10;
    address = 4; // memory[1]

    #10;
    address = 8; // memory[2]

    #10;
    address = 20; // memory[5]

    #10;
    address = 0; // memory[0]

    #10;
    $finish;
end

endmodule