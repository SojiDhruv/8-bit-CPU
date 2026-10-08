`timescale 1ns / 1ps

package cpu_types;

  typedef struct packed {
    logic [3:0] opcode;
    logic [1:0] dr;
    logic [1:0] sr;
    logic       ld_reg;
    logic       ld_mar;
    logic       ld_mdr;
    logic       ld_mem;
    logic       ld_flags;
    logic [1:0] mdr_sel;
    logic       mar_sel;
    logic       reg_sel;
    logic       op_complete;
  } control_t;

endpackage
