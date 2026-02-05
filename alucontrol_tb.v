`include "alucontrol.v"
`timescale 1ns/1ns

module alucontrol_tb();

reg [6:0] function7;
reg [2:0] function3; 
reg [1:0] ALUOp;

wire [3:0] ALUControl;

ALUControl alucontrol(function7, function3, ALUOp, ALUControl);

initial begin
    $dumpfile("alucontrol.vcd");
    $dumpvars(0, alucontrol_tb);

    #10; // load/store word
    function7 = 7'b0000000; // don't care
    function3 = 3'b000; // don't care
    ALUOp = 2'b00;

    #10; // ADD
    function7 = 7'b0000000;
    function3 = 3'b000;
    ALUOp = 2'b10;

    #10; // SUB
    function7 = 7'b0100000;
    function3 = 3'b000;
    ALUOp = 2'b10;

    #10; // AND
    function7 = 7'b0000000;
    function3 = 3'b111;
    ALUOp = 2'b10;

    #10; // OR
    function7 = 7'b0000000;
    function3 = 3'b110;
    ALUOp = 2'b10;

    #10; // XOR
    function7 = 7'b0000000;
    function3 = 3'b100;
    ALUOp = 2'b10;

    #10; // ADDI
    function7 = 7'b0000000; // don't care
    function3 = 3'b000; 
    ALUOp = 2'b11;
    
    #10; // ANDI
    function7 = 7'b0000000; // don't care
    function3 = 3'b111;
    ALUOp = 2'b11;

    #10; // NOP
    function7 = 7'b1111111;
    function3 = 3'b111;
    ALUOp = 2'b11;

    #10;
    $finish;
end

endmodule
