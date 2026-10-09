`timescale 1ns / 1ps

import cpu_types::*; 

module program_counter(
  input clk,
  input reset,
  input [7:0] ir2, // instruction register for immediates
  input Z_flag,
  input [3:0] opcode,
  input update_ctrl,
  input [1:0] pcmux_sel,
  
  output reg [7:0] program_counter
);

always @(posedge clk) begin
  if (reset)
    program_counter <= 0;

  else if (update_ctrl) begin
    unique case(pcmux_sel)
      2'b00 : program_counter <= program_counter + 1;
      2'b01 : program_counter <= program_counter + 2;
      2'b10, 2'b11 : program_counter <= ir2;
    endcase
  end

end

endmodule
