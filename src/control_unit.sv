`timescale 1ns / 1ps

import cpu_types::*;

module control_unit (
    input logic clk,
    input logic reset,
    input logic [7:0] ir1,
    input logic Z,

    output control_t ctrl 
);

    typedef enum logic [3:0]{
        IR_LOAD,    // Load IR1 and IR2
        PC_UPDATE,  // PC <- PC + 1
        DECODE,     // Separate into opcode, dr, sr
        ADD,        
        SUB,
        AND,
        OR,
        XOR,
        ST_MAR,     // MAR <- IR2
        ST_MDR,     // MDR <- SR
        MEM_WRITE,  // M[MAR] <- MDR
        LD_MAR,     // MAR <- IR2
        LDR_MAR,    // MAR <- SR
        LD_MDR,     // MDR <- M[MAR]
        WB_LD,      // DR <- MDR
        BEQ_CHECK,  // [Z] == 1?
        BRANCH
    } state_t;

    state_t current_state, next_state;

    // setting control signals
    always_comb begin

        ctrl = '0;

        unique case (current_state)
            
            // fetch
            IR_LOAD : ctrl = '0;
            PC_UPDATE : ctrl = '0;
            
            // decode  
            DECODE : begin
                ctrl.opcode = ir1[7:5];
                ctrl.dr = ir1[3:2];
                ctrl.sr = ir1[1:0];
            end
            
            // execute alu
            ADD : ctrl.ld_reg = 1; ctrl.ld_flags = 1; ctrl.reg_sel = 0;
            SUB : ctrl.ld_reg = 1; ctrl.ld_flags = 1; ctrl.reg_sel = 0;
            AND : ctrl.ld_reg = 1; ctrl.ld_flags = 1; ctrl.reg_sel = 0;
            OR : ctrl.ld_reg = 1; ctrl.ld_flags = 1; ctrl.reg_sel = 0;
            XOR : ctrl.ld_reg = 1; ctrl.ld_flags = 1; ctrl.reg_sel = 0;
            
            // execute store
            ST_MAR : ctrl.ld_mar = 1;
            ST_MDR : ctrl.ld_mdr = 1; ctrl.mdr_sel = 0;
            MEM_WRITE : ctrl.ld_mem = 1;
            
            // execute load
            LD_MAR : ctrl.ld_mar = 1; ctrl.mar_sel = 1;
            LDR_MAR : ctrl.ld_mar = 1; ctrl.mar_sel = 0;
            LD_MDR : ctrl.ld_mdr = 1; ctrl.mdr_sel = 1;
            WB_LD : ctrl.ld_reg = 1; ctrl.reg_sel = 1;
            
            // execute branch
            BEQ_CHECK : ctrl = '0;
            BRANCH : ctrl = '0;
        
        endcase
    
    end
   
    // setting next states
    always_comb begin
        
        next_state = IR_LOAD;

        unique case (current_state)
    
            IR_LOAD : next_state = PC_UPDATE;
            PC_UPDATE : next_state = DECODE;

            DECODE : begin
                unique case (ctrl.opcode)
                    3'b000 : next_state = ADD;
                    3'b001 : next_state = SUB;
                    3'b010 : next_state = AND;
                    3'b011 : next_state = OR;
                    3'b100 : next_state = XOR;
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
            LDR_MAR : next_state = LD_MDR;
            LD_MDR : next_state = WB_LD;
            WB_LD : next_state = IR_LOAD;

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
