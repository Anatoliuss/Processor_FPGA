`include "programcounter.v"
`timescale 1ns/1ns

module programcounter_tb();

reg clk;
reg reset;
reg [31:0] pc_in;

wire [31:0] pc_out;

ProgramCounter programcounter(clk, reset, pc_in, pc_out);

always @* begin
    #5 clk <= !clk;
end

initial begin
    $dumpfile("programcounter.vcd");
    $dumpvars(0, programcounter_tb);

    clk = 0;
    reset = 1;
    pc_in = 32'h0;

    #10;
    reset = 0;        // Release reset
    pc_in = 32'h4;    // Set next PC to 4

    #10;
    pc_in = 32'h8;    // Set next PC to 8

    #10;
    pc_in = 32'hC;    // Set next PC to 12

    #10;
    pc_in = 32'h100;  // Jump to 0x100

    #10;
    pc_in = 32'h104;  // Set next PC to 0x104

    #10;
    reset = 1;        // Testing reset
    pc_in = 32'h200;  // should be ignored due to reset

    #10;
    reset = 0;        // Release reset
    pc_in = 32'h4;    // Back to normal operation

    #10;
    pc_in = 32'h8;    // Continue incrementing PC

    #10;
    $finish;
end

endmodule