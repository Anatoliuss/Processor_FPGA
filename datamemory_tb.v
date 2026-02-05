`include "datamemory.v"
`timescale 1ns/1ns

module datamemory_tb();

reg clk;
reg memWrite; // write enable
reg memRead; // read enable
reg [31:0] address;
reg [31:0] wd; // write data

wire [31:0] rd;

DataMemory datamemory(clk, memWrite, memRead, address, wd, rd);

always @* begin
    #5 clk <= !clk;
end

initial begin
    $dumpfile("datamemory.vcd");
    $dumpvars(0, datamemory_tb);

    clk = 0;
    memWrite = 0;
    memRead = 0;
    address = 32'b0;
    wd = 32'b0;

    // Write to memory[1]
    #10;
    address = 4;
    memWrite = 1;
    memRead = 0;
    wd = 32'h32056890;

    // Read data
    #10;
    memWrite = 0;
    memRead = 1;

    // Write to memory[2]
    #10;
    address = 8;
    memWrite = 1;
    memRead = 0;
    wd = 32'h23909529;

    // Read data
    #10;
    memWrite = 0;
    memRead = 1;

    // Test write/read enable disabled
    #10;
    memRead = 0;

    #10;
    $finish;
end

endmodule