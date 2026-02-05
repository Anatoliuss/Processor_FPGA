module RegisterFile(clk, we, rs1, rs2, wa, wd, rd1, rd2);

input wire clk; // clock
input wire we; // write enable
input wire [4:0] rs1; // register 1
input wire [4:0] rs2; // register 2
input wire [4:0] wa; // write address
input wire [31:0] wd; // write data

output wire [31:0] rd1; // read data 1
output wire [31:0] rd2; // read data 2

// Internal registers
reg [31:0] registers [0:31];
integer i;

// set all registers to 0
initial begin
    for(i = 0; i < 32; i++) begin
        registers[i] = 0;
    end
end

// Writing to registers
always @(posedge clk) begin
    if(we && (wa != 5'b0)) begin // can't overwrite reg 0
        registers[wa] <= wd;
    end
end

// Reading from registers
assign rd1 = (rs1 == 5'b0) ? 32'b0 : registers[rs1];
assign rd2 = (rs2 == 5'b0) ? 32'b0 : registers[rs2];

endmodule