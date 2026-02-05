`include "register.v"
`timescale 1ns/1ns

module register_tb();

reg clk;
reg [31:0] in;

wire [31:0] out;

Register register(clk, in, out);

always @* begin
    #5 clk <= !clk;
end

initial begin
    $dumpfile("register.vcd");
    $dumpvars(0, register_tb);

    #10;
    clk = 0;
    in = 32'h00000000;

    #10;
    in = 32'h12345678;

    #10;
    in = 32'hAAAAAAAA;

    #10;
    in = 32'h55555555;

    #10;
    in = 32'hFFFFFFFF;

    #10;
    in = 32'h00000000;

    #10;
    $finish;
end

endmodule