`timescale 1ns / 1ps

import cpu_types::*;

module datapath(
  input logic clk,
  input logic reset,
  input control_t ctrl,

  output logic [7:0] status_register,
  output logic [7:0] ir1
);

logic [7:0] alu_flags;
logic [7:0] alu_out;
logic [7:0] dr_out, sr_out;
logic [7:0] mem_out;
logic [7:0] ir2;
logic [7:0] pc;
logic [7:0] mar, mdr;
logic [7:0] reg_in;

alu u_alu (
    .A(dr_out),
    .B(sr_out),
    .opcode(ctrl.opcode),
    .alu_flags(alu_flags),
    .out(alu_out)
);

register_file u_rf (
    .clk(clk),
    .reset(reset),
    .ld_reg(ctrl.ld_reg),
    .dr(ctrl.dr),
    .sr(ctrl.sr),
    .data(reg_in),
    .dr_out(dr_out),
    .sr_out(sr_out)
);

data_memory u_data_mem (
  .clk(clk),
  .reset(reset),
  .data_in(mdr),
  .ld_mem(ctrl.ld_mem),
  .address(mar),
  .data_out(mem_out)
);

instruction_memory u_inst_mem (
  .clk(clk),
  .reset(reset),
  .address(pc),
  .ir1(ir1),
  .ir2(ir2)
);

program_counter u_pc (
  .clk(clk),
  .reset(reset),
  .ir2(ir2),
  .Z_flag(status_register[3]),
  .opcode(ctrl.opcode),
  .program_counter(pc)
);

always_ff @(posedge clk) begin
  if (reset) begin
    status_register <= 0;
    pc <= 0;
  end 
  else begin
    if (ctrl.ld_flags)
      status_register <= alu_flags;

    if (ctrl.ld_mar)
      if (ctrl.mar_sel)
        mar <= ir2;
      else
        mar <= sr_out;

    if (ctrl.ld_mdr)
      unique case(ctrl.mdr_sel)
        2'b11 : mdr <= mem_out;
        2'b00 : mdr <= sr_out;
        default : mdr <= ir2;   // mdr_sel = 01 or 10
      endcase

    if (ctrl.reg_sel)
      reg_in <= mdr;
    else
      reg_in <= alu_out;
  end

end

endmodule
