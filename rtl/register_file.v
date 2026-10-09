`timescale 1ns / 1ps

module register_file(
    input clk,
    input ld_reg,
    input [1:0] dr, sr,
    input [7:0] data,
    output [7:0] dr_out, sr_out
);

reg [7:0] register_file [0:3];
integer i;

always @(posedge clk) begin
  if (ld_reg)
    register_file[dr] <= data;
end

assign dr_out = register_file[dr];
assign sr_out = register_file[sr];

endmodule
