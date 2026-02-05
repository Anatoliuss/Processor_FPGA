`include "cpu.v"
`timescale 1ns/1ns

module cpu_tb();

reg clk;
reg reset;

//Instantiation
CPU cpu(clk, reset);

// Clock generation
always begin
    #5 clk = !clk;
end

initial begin
    $dumpfile("cpu.vcd");
    $dumpvars(0, cpu_tb);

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