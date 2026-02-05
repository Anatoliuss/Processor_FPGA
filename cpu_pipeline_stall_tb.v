`include "cpu_pipeline_stall.v"
`timescale 1ns/1ns

module cpu_pipeline_stall_tb();

reg clk;
reg reset;

//Instantiation
CPU_Pipeline_Stall cpu_pipeline_stall(clk, reset);


// Clock generation
always begin
    #5 clk = !clk;
end

initial begin
    $dumpfile("cpu_pipeline_stall.vcd");
    $dumpvars(0, cpu_pipeline_stall_tb);

    #10;
    clk = 0;
    reset = 1; // enable reset

    #10;
    reset = 0; // disable reset

  #100; // let CPU run for several clock cycles

    #10;
    reset = 1; // enable reset

    #10;
    reset = 0; // disable reset

    #100; // run for more cycles

    #10;
    $finish;
end

endmodule