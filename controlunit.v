module ControlUnit(opcode, branch, memRead, memToReg, ALUOp, memWrite, ALUSrc, regWrite);

input wire [6:0] opcode;

output reg branch; // for input of branch AND gate
output reg memRead; // read enable for data memory
output reg memToReg; // multiplexer for writing data
output reg [1:0] ALUOp; // for ALU control
output reg memWrite; // write enable for data memory
output reg ALUSrc; // control for multiplexer between rs2/imm
output reg regWrite; // write enable for register

// change whenever input changes
always @* begin
    case (opcode)
        7'b0000011: begin // load word
            branch = 0;
            memRead = 1;
            memToReg = 1;
            ALUOp = 2'b00; // ALU function: add
            memWrite = 0;
            ALUSrc = 1; // immediate
            regWrite = 1; // writing to register file
        end
        7'b0010011: begin // add immediate
            branch = 0;
            memRead = 0;
            memToReg = 0;
            ALUOp = 2'b11; // I-type
            memWrite = 0;
            ALUSrc = 1; // immediate
            regWrite = 1; // writing to register file
        end
        7'b0100011: begin // store word
            branch = 0;
            memRead = 0; // not reading from data memory
            memToReg = 0; // don't care
            ALUOp = 2'b00; // store 
            memWrite = 1; // writing to data memory
            ALUSrc = 1; // immediate
            regWrite = 0; // not writing to register file
        end
        7'b0110011: begin // add & and
            branch = 0;
            memRead = 0;
            memToReg = 0; // from ALU operation not data memory
            ALUOp = 2'b10;
            memWrite = 0; // not writing to data memory
            ALUSrc = 0; // using rs2
            regWrite = 1; // writing back to register file
        end
        default: begin // set all to 0
            branch = 0;
            memRead = 0;
            memToReg = 0;
            ALUOp = 2'b00;
            memWrite = 0;
            ALUSrc = 0;
            regWrite = 0;
        end
    endcase
end

endmodule