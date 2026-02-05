module ALU(op, a, b, c, z);

input wire [3:0] op;
input wire [31:0] a;
input wire [31:0] b;

output reg [31:0] c;
output wire z;

// output changes whenver an input changes
always @* begin
    case (op)
        0 : c <= a & b;
        1 : c <= a | b;
        2 : c <= a + b;
        3 : c <= a ^ b;
        6 : c <= a - b;
    endcase

end

assign z = !c;

endmodule