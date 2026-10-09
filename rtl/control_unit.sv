`timescale 1ns / 1ps

import cpu_types::*;

module control_unit (
  input logic clk,
  input logic reset,
  input logic [7:0] ir1,
  input logic Z,

  output control_t ctrl, 
  output decoded_inst inst
);

  typedef enum logic [4:0]{
    IR_LOAD,    // 0. Load IR1 and IR2
    PC_UPDATE,  // 1. PC <- PC + 1
    DECODE,     // 2. Separate into opcode, dr, sr

    ADD,        // 3. 
    SUB,        // 4.
    AND,        // 5.
    OR,         // 6.
    XOR,        // 7.

    ST_MAR,     // 8. MAR <- IR2
    ST_MDR,     // 9. MDR <- SR
    MEM_WRITE,  // 10. M[MAR] <- MDR
    
    LD_MAR,     // 11. MAR <- SR
    LD_MDR,     // 12. MDR <- M[MAR]
    WB_LD,      // 13. DR <- MDR

    LDI_MDR,    // 14. MDR <- IR2

    BEQ_CHECK,  // 15. [Z] == 1?
    BRANCH      // 16. 
  } state_t;

  state_t current_state, next_state;

  // setting control signals
  always_comb begin

    ctrl = '0;

    unique case (current_state)
        
      // fetch
      IR_LOAD : ctrl.ld_ir = 1;
      PC_UPDATE : begin
        case (ir1[7:4])
          4'b1110 : begin
            if (Z)
              ctrl.pc_sel = 2'b10;
            else
              ctrl.pc_sel = 2'b01;
          end 
          4'b1010, 4'b1101 : ctrl.pc_sel = 2'b01;
          default : ctrl.pc_sel = 2'b00;
        endcase
        ctrl.update_pc = 1; 
      end
      
      // decode  
      DECODE : begin
        inst.opcode = ir1[7:4];
        inst.dr = ir1[3:2];
        inst.sr = ir1[1:0];
      end
      
      // execute alu
      ADD : begin
        ctrl.ld_reg = 1; 
        ctrl.ld_flags = 1; 
        ctrl.reg_sel = 0; 
        ctrl.op_complete = 1;
      end
      SUB : begin
        ctrl.ld_reg = 1; 
        ctrl.ld_flags = 1; 
        ctrl.reg_sel = 0;
        ctrl.op_complete = 1;
      end
      AND : begin
        ctrl.ld_reg = 1; 
        ctrl.ld_flags = 1; 
        ctrl.reg_sel = 0; 
        ctrl.op_complete = 1;
      end
      OR : begin
        ctrl.ld_reg = 1; 
        ctrl.ld_flags = 1; 
        ctrl.reg_sel = 0; 
        ctrl.op_complete = 1;
      end
      XOR : begin 
        ctrl.ld_reg = 1; 
        ctrl.ld_flags = 1; 
        ctrl.reg_sel = 0; 
        ctrl.op_complete = 1;
      end
      
      // execute store
      ST_MAR : begin
        ctrl.ld_mar = 1;
        ctrl.mar_sel = 0;
      end
      ST_MDR : begin
        ctrl.ld_mdr = 1; 
        ctrl.mdr_sel = 2'b00;
      end
      MEM_WRITE : begin 
        ctrl.ld_mem = 1; 
        ctrl.op_complete = 1;
      end
      
      // execute load
      LD_MAR : begin 
        ctrl.ld_mar = 1; 
        ctrl.mar_sel = 1;
      end
      LD_MDR : begin 
        ctrl.ld_mdr = 1; 
        ctrl.mdr_sel = 0'b11;
      end
      WB_LD : begin
        ctrl.ld_reg = 1; 
        ctrl.reg_sel = 1; 
        ctrl.op_complete = 1;
      end

      // load immediate
      LDI_MDR : begin
        ctrl.ld_mdr = 1; 
        ctrl.mdr_sel = 2'b10;
      end
      
      // execute branch
      BEQ_CHECK : begin
        ctrl = '0;
        if (!Z)
          ctrl.op_complete = 1;
      end
      BRANCH : begin
        ctrl = '0; 
        ctrl.op_complete = 1;
      end
    
    endcase
  
  end
  
  // setting next states
  always_comb begin
      
    next_state = IR_LOAD;

    unique case (current_state)

      IR_LOAD : next_state = PC_UPDATE;
      PC_UPDATE : next_state = DECODE;

      DECODE : begin
        case (inst.opcode)
          4'b0000 : next_state = ADD;
          4'b0010 : next_state = SUB;
          4'b0100 : next_state = AND;
          4'b0110 : next_state = OR;
          4'b1000 : next_state = XOR;
          4'b1010 : next_state = ST_MAR;
          4'b1100 : next_state = LD_MAR;
          4'b1101 : next_state = LDI_MDR;
          4'b1110 : next_state = BEQ_CHECK;
          default : next_state = IR_LOAD;   //invalid
        endcase
      end

      ADD : next_state = IR_LOAD; 
      SUB : next_state = IR_LOAD; 
      AND : next_state = IR_LOAD; 
      OR : next_state = IR_LOAD; 
      XOR : next_state = IR_LOAD; 

      ST_MAR : next_state = ST_MDR;
      ST_MDR : next_state = MEM_WRITE;
      MEM_WRITE : next_state = IR_LOAD;

      LD_MAR : next_state = LD_MDR;
      LD_MDR : next_state = WB_LD;
      WB_LD : next_state = IR_LOAD;

      LDI_MDR : next_state = WB_LD;

      BEQ_CHECK : begin
        if (Z)
            next_state = BRANCH;
        else
            next_state = IR_LOAD;
      end
      BRANCH : next_state = IR_LOAD;

    endcase

  end

  // fsm engine
  always_ff @(posedge clk) begin

    if (reset)
        current_state <= IR_LOAD;
    else
        current_state <= next_state;  
  end

endmodule
