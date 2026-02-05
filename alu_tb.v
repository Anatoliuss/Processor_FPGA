`include "alu.v"
`timescale 1ns/1ns

module alu_tb();

reg [3:0] op;
reg [31:0] a;
reg [31:0] b;

wire [31:0] c;
wire z;

//Instantiation
ALU alu(op, a, b, c, z);

initial begin
    $dumpfile("alu.vcd");
    $dumpvars(0, alu_tb);

    #10;
    a = 5;
    b = 5;
    op = 0;

    #10;
    op = 1;

    #10;
    op = 2;

    #10;
    op = 3;

    #10;
    op = 6;

    #10;
    $finish;
end

endmodule
