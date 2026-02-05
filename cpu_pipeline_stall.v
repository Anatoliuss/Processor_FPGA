`include "controlunit.v"
`include "alucontrol.v"
`include "immgen.v"
`include "multiplexer.v"
`include "programcounter.v"
`include "instructionmemory.v"
`include "registerfile.v"
`include "alu.v"
`include "datamemory.v"
`include "adder.v"
`include "and.v"
`include "register.v"
`include "hdu.v"

module CPU_Pipeline_Stall(clk, reset);

input wire clk, reset;

// ----- IF Stage ----- //

/* Wires */
wire [31:0] pc_IF;
wire [31:0] pc_next_out;
wire [31:0] instruction;
wire [31:0] pc_address;

wire [4:0] rs1_ID;
wire [4:0] rs2_ID;
wire [31:0] instruction_ID;
wire [2:0] function3_ID;
wire [6:0] function7_ID;
wire [4:0] writeRegister_ID;
wire [6:0] opcode_ID;
wire [31:0] pc_ID;
wire stall;

wire [31:0] pc_branch_MEM;
wire and_out;
wire IF_ID_Write = ~stall;
wire Ctrl_NOP    =  stall; 

/* Modules */
wire PCWrite = ~stall; 
ProgramCounter programcounter(PCWrite, clk, reset, pc_address, pc_IF);
InstructionMemory instructionmemory(pc_IF, instruction);
Adder adder_pc(pc_IF, 4, pc_next_out);
Multiplexer multiplexer_if(pc_branch_MEM, pc_next_out, and_out, pc_address);

/* Pipeline Registers */
Register #(32) programcounter_IFID(IF_ID_Write, clk, pc_IF,                pc_ID);
Register #(5)  rs1_IFID         (IF_ID_Write, clk, instruction[19:15],     rs1_ID);
Register #(5)  rs2_IFID         (IF_ID_Write, clk, instruction[24:20],     rs2_ID);
Register #(32) instruction_IFID (IF_ID_Write, clk, instruction[31:0],      instruction_ID);
Register #(3)  function3_IFID   (IF_ID_Write, clk, instruction[14:12],     function3_ID);
Register #(7)  function7_IFID   (IF_ID_Write, clk, instruction[31:25],     function7_ID);
Register #(5)  writeRegister_IFID(IF_ID_Write, clk, instruction[11:7],     writeRegister_ID);
Register #(7)  opcode_IFID      (IF_ID_Write, clk, instruction[6:0],       opcode_ID);

// ----- ID Stage ----- //

/* Wires */
wire [31:0] rd1_ID, rd2_ID;
wire [31:0] immediate_ID;
wire branch_ID, memRead_ID, memToReg_ID, memWrite_ID, ALUSrc_ID, regWrite_ID;
wire [1:0] ALUOp_ID;

wire [31:0] rd1_EX, rd2_EX;
wire [4:0] writeRegister_EX;
wire [31:0] immediate_EX;
wire [2:0] function3_EX;
wire [6:0] function7_EX;
wire [31:0] pc_EX;
wire [4:0] rs1_EX, rs2_EX;

wire branch_EX, memRead_EX, memToReg_EX, memWrite_EX, ALUSrc_EX, regWrite_EX;
wire [1:0] ALUOp_EX;

/* Modules */
RegisterFile registerfile(clk, regWrite_WB, rs1_ID, rs2_ID, writeRegister_WB, writeData, rd1_ID, rd2_ID);
ImmGen immgen(instruction_ID, immediate_ID);
ControlUnit controlunit(opcode_ID, branch_ID, memRead_ID, memToReg_ID, ALUOp_ID, memWrite_ID, ALUSrc_ID, regWrite_ID);

HDU hdu(
  .reg_write_dx    (regWrite_EX),
  .reg_write_xm    (regWrite_MEM),
  .reg_write_mw    (regWrite_WB),
  .rd_register_dx  (writeRegister_EX),
  .rd_register_xm  (writeRegister_MEM),
  .rd_register_mw  (writeRegister_WB),
  .rs1_register_fd (rs1_ID),
  .rs2_register_fd (rs2_ID),
  .stall           (stall)
);


/* Pipeline Registers */
Register #(32) programcounter_IDEX(1'b1, clk, pc_ID, pc_EX);
Register #(32) rd1_IDEX          (1'b1, clk, rd1_ID, rd1_EX);
Register #(32) rd2_IDEX          (1'b1, clk, rd2_ID, rd2_EX);
Register #(32) immediate_IDEX    (1'b1, clk, immediate_ID, immediate_EX);
Register #(3)  function3_IDEX    (1'b1, clk, function3_ID, function3_EX);
Register #(7)  function7_IDEX    (1'b1, clk, function7_ID, function7_EX);
Register #(5)  writeRegister_IDEX(1'b1, clk, writeRegister_ID, writeRegister_EX);
Register #(5)  rs1num_IDEX       (1'b1, clk, rs1_ID, rs1_EX);
Register #(5)  rs2num_IDEX       (1'b1, clk, rs2_ID, rs2_EX);

wire       branch_in   = Ctrl_NOP ? 1'b0   : branch_ID;
wire       memRead_in  = Ctrl_NOP ? 1'b0   : memRead_ID;
wire       memToReg_in = Ctrl_NOP ? 1'b0   : memToReg_ID;
wire       memWrite_in = Ctrl_NOP ? 1'b0   : memWrite_ID;
wire       ALUSrc_in   = Ctrl_NOP ? 1'b0   : ALUSrc_ID;
wire       regWrite_in = Ctrl_NOP ? 1'b0   : regWrite_ID;
wire [1:0] ALUOp_in    = Ctrl_NOP ? 2'b00  : ALUOp_ID;

Register #(1) branch_IDEX   (1'b1, clk, branch_in,   branch_EX);
Register #(1) memRead_IDEX  (1'b1, clk, memRead_in,  memRead_EX);
Register #(1) memToReg_IDEX (1'b1, clk, memToReg_in, memToReg_EX);
Register #(1) memWrite_IDEX (1'b1, clk, memWrite_in, memWrite_EX);
Register #(1) ALUSrc_IDEX   (1'b1, clk, ALUSrc_in,   ALUSrc_EX);
Register #(1) regWrite_IDEX (1'b1, clk, regWrite_in, regWrite_EX);
Register #(2) ALUOp_IDEX    (1'b1, clk, ALUOp_in,    ALUOp_EX);

// ----- EX Stage ----- //

/* Wires */
wire [3:0]  ALUControl_EX;
wire [31:0] ALUResult_EX;
wire        zero_EX;
wire [31:0] pc_branch_EX;

wire [31:0] ALUResult_MEM, rd2_MEM;
wire        zero_MEM;
wire [4:0]  writeRegister_MEM;

wire branch_MEM, memRead_MEM, memWrite_MEM, memToReg_MEM, regWrite_MEM;

/* Modules */
wire [31:0] ALUInput_EX = ALUSrc_EX ? immediate_EX : rd2_EX;

ALU       alu        (ALUControl_EX, rd1_EX, ALUInput_EX, ALUResult_EX, zero_EX);
ALUControl alucontrol(function7_EX, function3_EX, ALUOp_EX, ALUControl_EX);
Adder     adder_branch(pc_EX, immediate_EX, pc_branch_EX);

/* Pipeline Registers */
Register #(32) pc_branch_EXMEM (1'b1, clk, pc_branch_EX,  pc_branch_MEM);
Register #(1)  zero_EXMEM      (1'b1, clk, zero_EX,       zero_MEM);
Register #(32) ALUResult_EXMEM (1'b1, clk, ALUResult_EX,  ALUResult_MEM);
Register #(32) rd2_EXMEM       (1'b1, clk, rd2_EX,        rd2_MEM);
Register #(5)  writeRegister_EXMEM(1'b1, clk, writeRegister_EX, writeRegister_MEM);

Register #(1) branch_EXMEM  (1'b1, clk, branch_EX,  branch_MEM);
Register #(1) memRead_EXMEM (1'b1, clk, memRead_EX, memRead_MEM);
Register #(1) memWrite_EXMEM(1'b1, clk, memWrite_EX, memWrite_MEM);
Register #(1) memToReg_EXMEM(1'b1, clk, memToReg_EX, memToReg_MEM);
Register #(1) regWrite_EXMEM(1'b1, clk, regWrite_EX, regWrite_MEM);

// ----- MEM Stage ----- //

/* Wires */
wire [31:0] readData_MEM;

wire [31:0] readData_WB, ALUResult_WB;
wire [4:0]  writeRegister_WB;

wire memToReg_WB, regWrite_WB;

/* Modules */
DataMemory datamemory(clk, memWrite_MEM, memRead_MEM, ALUResult_MEM, rd2_MEM, readData_MEM);
And        and_branch (zero_MEM, branch_MEM, and_out);

/* Pipeline Registers */
Register #(32) readData_MEMWB    (1'b1, clk, readData_MEM,   readData_WB);
Register #(32) ALUResult_MEMWB   (1'b1, clk, ALUResult_MEM,  ALUResult_WB);
Register #(5)  writeRegister_MEMWB(1'b1, clk, writeRegister_MEM, writeRegister_WB);

Register #(1) memToReg_MEMWB (1'b1, clk, memToReg_MEM, memToReg_WB);
Register #(1) regWrite_MEMWB (1'b1, clk, regWrite_MEM, regWrite_WB);

// ----- WB Stage ----- //

/* Wires */
wire [31:0] writeData;

/* Modules */
Multiplexer multiplexer_wb(readData_WB, ALUResult_WB, memToReg_WB, writeData);

endmodule
