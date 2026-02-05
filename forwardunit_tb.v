`include "forwardunit.v"
`timescale 1ns/1ns
module forwardunit_tb();
reg [4:0] rs1_addr;
reg [4:0] rs2_addr;
reg [4:0] rd_addr_ex;
reg [4:0] rd_addr_mem;
reg       reg_write_ex;
reg       reg_write_mem;
wire [1:0] forwardA;
wire [1:0] forwardB;
ForwardUnit fu(rs1_addr, rs2_addr, rd_addr_ex, rd_addr_mem,
                 reg_write_ex, reg_write_mem,
                 forwardA, forwardB);
initial begin
    $dumpfile("forwardunit.vcd");
    $dumpvars(0, forwardunit_tb);
    // No hazard, expect forwardA = 00, forwardB = 00
    rs1_addr = 5'd1; rs2_addr = 5'd2;
    rd_addr_ex = 5'd3; rd_addr_mem = 5'd4;
    reg_write_ex = 1'b0; reg_write_mem = 1'b0;
    #10;
    // Hazard on rs1 from EX stage, expect forwardA = 10
    rs1_addr = 5'd3; rs2_addr = 5'd2;
    rd_addr_ex = 5'd3; rd_addr_mem = 5'd4;
    reg_write_ex = 1'b1; reg_write_mem = 1'b0;
    #10;
    // Hazard on rs2 from EX stage, expect forwardB = 10
    rs1_addr = 5'd1; rs2_addr = 5'd3;
    rd_addr_ex = 5'd3; rd_addr_mem = 5'd4;
    reg_write_ex = 1'b1; reg_write_mem = 1'b0;
    #10;
    $finish;
end
endmodule