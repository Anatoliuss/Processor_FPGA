module AdderIncrement(in, out);

input wire [31:0] in;

output wire [31:0] out;

assign out = in + 32'h00000004;

endmodule