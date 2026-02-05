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
`include "mux3to1.v"
`include "forwardunit.v"
module CPU_Pipeline_Forward(clk, reset);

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

wire [31:0] pc_branch_MEM;
wire and_out;

/* Modules */
ProgramCounter programcounter(1'b1, clk, reset, pc_address, pc_IF);
InstructionMemory instructionmemory(pc_IF, instruction);
Adder adder_pc(pc_IF, 4, pc_next_out);
Multiplexer multiplexer_if(pc_branch_MEM, pc_next_out, and_out, pc_address);

/* Pipeline Registers */
Register #(32) programcounter_IFID(1'b1, clk, pc_IF, pc_ID);
Register #(5)  rs1_IFID         (1'b1, clk, instruction[19:15], rs1_ID);
Register #(5)  rs2_IFID         (1'b1, clk, instruction[24:20], rs2_ID);
Register #(32) instruction_IFID (1'b1, clk, instruction[31:0], instruction_ID);
Register #(3)  function3_IFID   (1'b1, clk, instruction[14:12], function3_ID);
Register #(7)  function7_IFID   (1'b1, clk, instruction[31:25], function7_ID);
Register #(5)  writeRegister_IFID(1'b1, clk, instruction[11:7], writeRegister_ID);
Register #(7)  opcode_IFID      (1'b1, clk, instruction[6:0], opcode_ID);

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

/* Pipeline Registers */
Register #(32) programcounter_IDEX(1'b1, clk, pc_ID, pc_EX);
Register #(32) rd1_IDEX          (1'b1, clk, rd1_ID, rd1_EX);
Register #(32) rd2_IDEX          (1'b1, clk, rd2_ID, rd2_EX);
Register #(32) immediate_IDEX    (1'b1, clk, immediate_ID, immediate_EX);
Register #(3)  function3_IDEX    (1'b1, clk, function3_ID, function3_EX);
Register #(7)  function7_IDEX    (1'b1, clk, function7_ID, function7_EX);
Register #(5)  writeRegister_IDEX(1'b1, clk, writeRegister_ID, writeRegister_EX);
Register #(5)  rs1num_IDEX(1'b1, clk, rs1_ID, rs1_EX);
Register #(5)  rs2num_IDEX(1'b1, clk, rs2_ID, rs2_EX);

Register #(1) branch_IDEX(1'b1, clk, branch_ID, branch_EX);
Register #(1) memRead_IDEX(1'b1, clk, memRead_ID, memRead_EX);
Register #(1) memToReg_IDEX(1'b1, clk, memToReg_ID, memToReg_EX);
Register #(1) memWrite_IDEX(1'b1, clk, memWrite_ID, memWrite_EX);
Register #(1) ALUSrc_IDEX(1'b1, clk, ALUSrc_ID, ALUSrc_EX);
Register #(1) regWrite_IDEX(1'b1, clk, regWrite_ID, regWrite_EX);
Register #(2) ALUOp_IDEX(1'b1, clk, ALUOp_ID, ALUOp_EX);

// ----- EX Stage ----- //

/* Wires */
wire [3:0] ALUControl_EX;
wire [31:0] ALUResult_EX, ALUInput_EX, srcA_fwd, srcB_fwd;
wire zero_EX;
wire [31:0] pc_branch_EX;

wire [31:0] ALUResult_MEM, rd2_MEM;
wire zero_MEM;
wire [4:0] writeRegister_MEM;

wire branch_MEM, memRead_MEM, memWrite_MEM, memToReg_MEM, regWrite_MEM;

wire [1:0] forwardA, forwardB;

/* Forward Unit */
forwardunit ForwardU(
  .rs1_addr     (rs1_EX),
  .rs2_addr     (rs2_EX),
  .rd_addr_ex   (writeRegister_MEM), 
  .rd_addr_mem  (writeRegister_WB),  
  .reg_write_ex (regWrite_MEM), 
  .reg_write_mem(regWrite_WB), 
  .forwardA     (forwardA),
  .forwardB     (forwardB)
);

// Forwarding data sources
wire [31:0] exmem_fwd_data = ALUResult_MEM;                    
wire [31:0] memwb_wb_data  = memToReg_WB ? readData_WB : ALUResult_WB;       

// 3:1 muxes for ALU sources
mux3to1 muxA(rd1_EX, memwb_wb_data, exmem_fwd_data, forwardA, srcA_fwd);
mux3to1 muxB(rd2_EX, memwb_wb_data, exmem_fwd_data, forwardB, srcB_fwd);

// ALU input selection
wire [31:0] ALUInput_EX_final = ALUSrc_EX ? immediate_EX : srcB_fwd;

ALU alu(ALUControl_EX, srcA_fwd, ALUInput_EX_final, ALUResult_EX, zero_EX);
ALUControl alucontrol(function7_EX, function3_EX, ALUOp_EX, ALUControl_EX);
Adder adder_branch(pc_EX, immediate_EX, pc_branch_EX);

/* Pipeline Registers */
Register #(32) pc_branch_EXMEM(1'b1, clk, pc_branch_EX, pc_branch_MEM);
Register #(1) zero_EXMEM(1'b1, clk, zero_EX, zero_MEM);
Register #(32) ALUResult_EXMEM(1'b1, clk, ALUResult_EX, ALUResult_MEM);
Register #(32) rd2_EXMEM(1'b1, clk, srcB_fwd, rd2_MEM);  // forwarded store data
Register #(5) writeRegister_EXMEM(1'b1, clk, writeRegister_EX, writeRegister_MEM);

Register #(1) branch_EXMEM(1'b1, clk, branch_EX, branch_MEM);
Register #(1) memRead_EXMEM(1'b1, clk, memRead_EX, memRead_MEM);
Register #(1) memWrite_EXMEM(1'b1, clk, memWrite_EX, memWrite_MEM);
Register #(1) memToReg_EXMEM(1'b1, clk, memToReg_EX, memToReg_MEM);
Register #(1) regWrite_EXMEM(1'b1, clk, regWrite_EX, regWrite_MEM);

// ----- MEM Stage ----- //

/* Wires */
wire [31:0] readData_MEM;
wire [31:0] readData_WB, ALUResult_WB;
wire [4:0] writeRegister_WB;
wire memToReg_WB, regWrite_WB;

/* Modules */
DataMemory datamemory(clk, memWrite_MEM, memRead_MEM, ALUResult_MEM, rd2_MEM, readData_MEM);
And and_branch(zero_MEM, branch_MEM, and_out);

/* Pipeline Registers */
Register #(32) readData_MEMWB(1'b1, clk, readData_MEM, readData_WB);
Register #(32) ALUResult_MEMWB(1'b1, clk, ALUResult_MEM, ALUResult_WB);
Register #(5) writeRegister_MEMWB(1'b1, clk, writeRegister_MEM, writeRegister_WB);
Register #(1) memToReg_MEMWB(1'b1, clk, memToReg_MEM, memToReg_WB);
Register #(1) regWrite_MEMWB(1'b1, clk, regWrite_MEM, regWrite_WB);

// ----- WB Stage ----- //

wire [31:0] writeData;
Multiplexer multiplexer_wb(readData_WB, ALUResult_WB, memToReg_WB, writeData);

endmodule
