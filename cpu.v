`include "controlunit.v"
`include "alucontrol.v"
`include "immgen.v"
`include "multiplexer.v"
`include "programcounter.v"
`include "instructionmemory.v"
`include "registerfile.v"
`include "alu.v"
`include "datamemory.v"
`include "adderincrement.v"
`include "adderbranch.v"
`include "and.v"

module CPU(clk, reset);

input wire clk, reset;

// Program Counter
wire [31:0] pc_out;

// Instruction Memory
wire [31:0] instruction;

// Register File
wire [31:0] rd1, rd2;

// ALU
wire [31:0] c;
wire z;

// ALU Control
wire [3:0] ALUControl;

// Control Unit
wire branch, memRead, memToReg, memWrite, ALUSrc, regWrite;
wire [1:0] ALUOp;

// Data Memory
wire [31:0] rd;

// Imm Gen
wire [31:0] immediate;

// Multiplexer
wire [31:0] out_1, out_2, out_3;

// Adders
wire [31:0] adderbranch_out, adderincrement_out;

// And Gate
wire and_out;



/* Output of Previous Module Used to Connect to Input of Next Module */

// Control Unit Instantiation
ControlUnit controlunit(instruction[6:0], branch, memRead, memToReg, ALUOp, memWrite, ALUSrc, regWrite);

// ALU Control Unit Instantiation
ALUControl alucontrol(instruction[31:25], instruction[14:12], ALUOp, ALUControl);

// Imm Gen Instantiation
ImmGen immgen(instruction, immediate);

// Multiplexer 1: Register File to ALU
Multiplexer multiplexer1(immediate, rd2, ALUSrc, out_1);

// Multiplexer 2: Data Memory to Register File
Multiplexer multiplexer2(rd, c, memToReg, out_2);

// Multiplexer 3: Adder to PC
Multiplexer multiplexer3(adderbranch_out, adderincrement_out, and_out, out_3);

// Program Counter Instantiation
ProgramCounter programcounter(clk, reset, out_3, pc_out);

// Instruction Memory Instantiation
InstructionMemory instructionmemory(pc_out, instruction);

// Register File Instantiation
RegisterFile registerfile(clk, regWrite, instruction[19:15], instruction[24:20], instruction[11:7], out_2, rd1, rd2);

// ALU Instantiation
ALU alu(ALUControl, rd1, out_1, c, z);

// Data Memory Instantiation
DataMemory datamemory(clk, memWrite, memRead, c, rd2, rd);

// Adder Increment Instantiation
AdderIncrement adderincrement(pc_out, adderincrement_out);

// Adder Branch Instantiation
AdderBranch adderbranch(pc_out, immediate, adderbranch_out);

And and_gate(branch, z, and_out);


endmodule