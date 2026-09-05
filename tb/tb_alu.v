`timescale 1ns / 1ps

module tb_alu();

    reg signed [7:0] A, B;
    reg [2:0] opcode;

    wire [7:0] status_register;
    wire [7:0] out;

    alu uut (
        .A(A),
        .B(B),
        .opcode(opcode),
        .status_register(status_register),
        .out(out)
    );

    initial begin

        // standard operations
        A = 5;
        B = 2; 

        opcode = 3'b000;   // ADD
        #10;

        opcode = 3'b001;   // SUB
        #10;

        opcode = 3'b010;   // AND -> 0
        #10;

        opcode = 3'b011;   // OR -> 7
        #10;

        opcode = 3'b100;   // XOR -> 7
        #10;

        // Illegal Opcode
        opcode = 3'b101;
        #10;
        opcode = 3'b110;
        #10;
        opcode = 3'b111;
        #10;

        // Z bit
        B = 5;
        opcode = 3'b001;
        #10;

        // S bit and result is correct negative
        A = 2;
        opcode = 3'b001;
        #10;

        A = -10;
        B = 5;
        opcode = 3'b000;
        #10;

        // V bit
        A = 127;
        B = 1;
        opcode = 3'b000;
        #10;

        A = -128;
        B = -1;
        opcode = 3'b000;
        #10;

        A = 127;
        B = -1;
        opcode = 3'b001;
        #10;

        A = -128;
        B = 1;
        opcode = 3'b001;
        #10;

        // V should NOT be set
        A = 126;
        B = 1;
        opcode = 3'b000;
        #10;

        // C bit
        // V should NOT be set
        A = 255; // (-1)
        B = 1;
        opcode = 3'b000;
        #10;

        A = 5;
        B = 2;
        opcode = 3'b001; // should be set (no borrow)
        #10;

        A = 2;
        B = 5;
        opcode = 3'b001; // should not be set (borrow)
        #10;

        // C should be set: equal operands require no borrow
        A = 5;
        B = 5;
        opcode = 3'b001;
        #10;

        // No signed overflow, but carry occurs
        A = -1;
        B = 1;
        opcode = 3'b000;
        #10;
        
        $finish;
    end

endmodule
