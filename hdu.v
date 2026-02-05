module HDU(
  input  wire       reg_write_dx,
  input  wire       reg_write_xm,
  input  wire       reg_write_mw,
  input  wire [4:0] rd_register_dx,
  input  wire [4:0] rd_register_xm,
  input  wire [4:0] rd_register_mw,
  input  wire [4:0] rs1_register_fd,
  input  wire [4:0] rs2_register_fd,
  output reg        stall
);
  always @(*) begin
    stall = 1'b0;

    // rs1 hazards
    if (reg_write_dx && (rd_register_dx != 5'd0) && (rd_register_dx == rs1_register_fd))
      stall = 1'b1;
    else if (reg_write_xm && (rd_register_xm != 5'd0) && (rd_register_xm == rs1_register_fd))
      stall = 1'b1;
    else if (reg_write_mw && (rd_register_mw != 5'd0) && (rd_register_mw == rs1_register_fd))
      stall = 1'b1;

    // rs2 hazards
    else if (reg_write_dx && (rd_register_dx != 5'd0) && (rd_register_dx == rs2_register_fd))
      stall = 1'b1;
    else if (reg_write_xm && (rd_register_xm != 5'd0) && (rd_register_xm == rs2_register_fd))
      stall = 1'b1;
    else if (reg_write_mw && (rd_register_mw != 5'd0) && (rd_register_mw == rs2_register_fd))
      stall = 1'b1;
  end
endmodule
