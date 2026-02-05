`include "controlunit.v"
`timescale 1ns/1ns

module controlunit_tb();

reg [6:0] opcode;

wire branch;
wire memRead;
wire memToReg;
wire [1:0] ALUOp;
wire memWrite;
wire ALUSrc;
wire regWrite;

ControlUnit controlunit(opcode, branch, memRead, memToReg, ALUOp, memWrite, ALUSrc, regWrite);

initial begin
    $dumpfile("controlunit.vcd");
    $dumpvars(0, controlunit_tb);

    #10;
    opcode = 7'b0000011; // load word case

    #10;
    opcode = 7'b0010011; // add immediate case

    #10;
    opcode = 7'b0100011; // store word case

    #10;
    opcode = 7'b0110011; // R-type case

    #10;
    opcode = 7'b1111111; // random case (outputs should default to all 0s)

    #10;
    $finish;
end

endmodule
