module forwardunit(
  input  wire [4:0] rs1_addr, rs2_addr,  
  input  wire [4:0] rd_addr_ex, rd_addr_mem,     
  input  wire       reg_write_ex, reg_write_mem,  
  output reg  [1:0] forwardA,
  output reg  [1:0] forwardB
);

  always @(*) begin
    forwardA = 2'b00;
    forwardB = 2'b00;

    if (reg_write_ex && (rd_addr_ex != 5'd0) && (rd_addr_ex == rs1_addr))
      forwardA = 2'b10;  

    else if (reg_write_mem && (rd_addr_mem != 5'd0) && (rd_addr_mem == rs1_addr))
      forwardA = 2'b01; 

    if (reg_write_ex && (rd_addr_mem != 5'd0) && (rd_addr_ex == rs2_addr))
      forwardB = 2'b10; 

    else if (reg_write_mem && (rd_addr_mem != 5'd0) && (rd_addr_mem == rs2_addr))
      forwardB = 2'b01; 
  end

endmodule
