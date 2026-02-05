module InstructionMemory(address, instruction);

input wire [31:0] address;

output wire [31:0] instruction;

// Internal memory
reg [31:0] memory [0:32]; // memory to store instructions
integer i;

initial begin
    // Initialize memory with random instructions
    memory[0] = 32'h00A00093; // addi x1, x0, 10
    memory[1] = 32'h01400113; // addi x2, x0, 20
    memory[2] = 32'h002081B3; // add  x3, x1, x2
    memory[3] = 32'h01C1F213; // andi x4, x3, 28
    memory[4] = 32'h01020213; // addi x4, x4, 16
    memory[5] = 32'h00322023; // sw x3, 0(x4)
    memory[6] = 32'h00000013; // addi x0, x0, 0

    for(i = 7; i < 32; i++) begin
        memory[i] = 0;
    end
end

// Reading from memory
assign instruction = memory[address[6:2]];

endmodule