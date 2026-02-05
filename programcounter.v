module ProgramCounter(enable, clk, reset, pc_in, pc_out);

input wire clk;
input wire reset;
input wire enable;
input wire [31:0] pc_in;

output wire [31:0] pc_out;

reg [31:0] register;

always @(posedge clk) begin
    if(enable) begin
        if(reset) begin
            register <= 32'b0;
        end else begin
            register <= pc_in;
        end
    end
end

assign pc_out = register;

endmodule