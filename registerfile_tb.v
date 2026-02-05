`include "registerfile.v"
`timescale 1ns/1ns

module registerfile_tb();

reg clk;
reg we;
reg [4:0] rs1;
reg [4:0] rs2;
reg [4:0] wa;
reg [31:0] wd;

wire [31:0] rd1;
wire [31:0] rd2;

RegisterFile registerfile(clk, we, rs1, rs2, wa, wd, rd1, rd2);

always @* begin
    #5 clk <= !clk;
end

initial begin
    $dumpfile("registerfile.vcd");
    $dumpvars(0, registerfile_tb);

    clk = 0;
    we = 0;
    rs1 = 0;
    rs2 = 0;
    wa = 0;
    wd = 32'b0;

    #10;
    // Test writing to register 1
    we = 1;
    wa = 1;
    wd = 32'h03492340;

    #10;
    // Read from register 1
    we = 0;
    rs1 = 1;

    #10;
    // Test writing to register 2  
    we = 1;
    wa = 2;
    wd = 32'h43095903;

    #10;
    // Read from both registers
    we = 0;
    rs1 = 1;
    rs2 = 2;

    #10;
    // Test writing to register 0 (should be ignored)
    we = 1;
    wa = 0;
    wd = 32'h39481232;

    #10;
    // Check register 0 is still 0
    we = 0;
    rs1 = 0;
    rs2 = 1;

    #10;
    $finish;
end

endmodule