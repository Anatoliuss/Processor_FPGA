module Multiplexer(in_1, in_2, selection, out);

input wire [31:0] in_1;
input wire [31:0] in_2;
input wire selection;

output wire [31:0] out;

assign out = (selection) ? in_1 : in_2;

endmodule