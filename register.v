module Register #(parameter WIDTH=32) (enable, clk, in, out);

input wire clk; 
input wire enable;
input wire [WIDTH-1 : 0] in;

output reg [WIDTH-1 : 0] out;

always @(posedge clk) begin
    if (enable) begin
        out <= in;
    end
end

initial begin
    out <= 0;
end

endmodule