`timescale 1ns / 1ps

import cpu_types::*;

module cpu(
  input clk,
  input reset
);

  logic [7:0] status_register;
  control_t ctrl_signals;
  decoded_inst inst;
  logic [7:0] ir1;

  datapath u_datapath(
    .clk(clk),
    .reset(reset),
    .ctrl(ctrl_signals),
    .inst(inst),
    .status_register(status_register),
    .ir1(ir1)
  );

  control_unit u_controls(
    .clk(clk),
    .reset(reset),
    .ir1(ir1),
    .Z(status_register[3]),
    .ctrl(ctrl_signals),
    .inst(inst)
  );

endmodule
