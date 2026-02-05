`include "HDU.v"
`timescale 1ns/1ns
module HDU_tb();
`reg MemRead_ex;
reg [4:0] rt_ex;
reg [4:0] rs_ifid;
reg [4:0] rt_ifid;
wire stall;
HDU hdu(MemRead_ex, rt_ex, rs_ifid, rt_ifid
, stall);
initial begin
    $dumpfile("HDU.vcd");
    $dumpvars(0, HDU_tb);
    // No hazard, expect stall = 0
    MemRead_ex = 1'b0;
    rt_ex = 5'd1; rs_ifid = 5'd2; rt_ifid = 5'd3;
    #10;
    // Hazard on rs, expect stall = 1
    MemRead_ex = 1'b1;
    rt_ex = 5'd2; rs_ifid = 5'd2; rt_ifid = 5'd3;
    #10;
    // Hazard on rt, expect stall = 1
    MemRead_ex = 1'b1;
    rt_ex = 5'd3; rs_ifid = 5'd2; rt_ifid = 5'd3;
    #10;
    // Hazard on both rs and rt, expect stall = 1
    MemRead_ex = 1'b1;
    rt_ex = 5'd4; rs_ifid = 5'd4; rt_ifid = 5'd4;
    #10;
    // No hazard with MemRead_ex = 0, expect stall = 0
    MemRead_ex = 1'b0;
    rt_ex = 5'd5; rs_ifid = 5'd5; rt_ifid = 5'd5;
    #10;
    $finish;
   
end
endmodule