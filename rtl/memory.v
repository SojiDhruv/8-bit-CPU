`timescale 1ns / 1ps

module instruction_memory(
    input clk,
    input reset,
    input [7:0] address,
    input ld_ir,
    output reg [7:0] ir1, ir2
);

reg [7:0] inst_mem [0:255]; //256 bytes of instruction memory
integer i;

initial begin
  $readmemh(
    "/mnt/c/Users/dhruv/OneDrive/Documents/RTL/8-bit-CPU/program/program.hex", 
    inst_mem
  );
end

always @(posedge clk) begin
  if(reset) begin 
    ir1 <= 8'h0;
    ir2 <= 8'h0;
  end
  else if (ld_ir) begin
    ir1 <= inst_mem[address];
    ir2 <= inst_mem[address+1]; 
  end
end

endmodule



module data_memory(
  input clk,
  input [7:0] data_in,
  input ld_mem,
  input [7:0] address,
  output [7:0] data_out
);

reg [7:0] data_mem [0:255]; //256 bytes of data memory  
integer i;

assign data_out = data_mem[address];

always @(posedge clk) begin
  if (ld_mem)
    data_mem[address] <= data_in;
end

endmodule
