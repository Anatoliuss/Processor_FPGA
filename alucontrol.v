module ALUControl(function7, function3, ALUOp, ALUControl);

input wire [6:0] function7;
input wire [2:0] function3;
input wire [1:0] ALUOp;

output reg [3:0] ALUControl;

always @* begin
    case(ALUOp)
        2'b00: begin
            ALUControl = 4'b0010; // same for load/store
        end

        2'b11: begin
            case(function3)
                3'b000: ALUControl = 4'b0010; // ADDI
                3'b111: ALUControl = 4'b0000; // ANDI
                default: ALUControl = 4'b1111;
            endcase
        end

        2'b10: begin
            case(function3)
                3'b000: begin
                    case(function7)
                        7'b0000000: ALUControl = 4'b0010; // ADD
                        7'b0100000: ALUControl = 4'b0110; // SUB
                        default: ALUControl = 4'b1111; // NOP
                    endcase
                end

                3'b111: ALUControl = 4'b0000; // AND
                3'b110: ALUControl = 4'b0001; // OR
                3'b100: ALUControl = 4'b0011; // XOR
                default: ALUControl = 4'b1111; // NOP
            endcase
        end

        default: ALUControl = 4'b1111; // NOP
    endcase
end

endmodule