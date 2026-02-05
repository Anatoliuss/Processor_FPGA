module ImmGen(instruction, immediate);

input wire [31:0] instruction;

output reg [31:0] immediate;

always @* begin
    case(instruction[6:0])
        // I-type
        7'b0010011: begin
            immediate = { { 20{instruction[31]} }, instruction[31:20] };
        end

        // Load Word
        7'b0000011: begin
            immediate = { { 20{instruction[31]} }, instruction[31:20] };
        end

        // S-type
        7'b0100011: begin
            immediate = { { 20{instruction[31]} }, instruction[31:25], instruction[11:7] };
        end

        default: immediate = 32'h00000000; // default immediate is 0

    endcase
end

endmodule