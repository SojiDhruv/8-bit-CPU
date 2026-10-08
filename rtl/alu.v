`timescale 1ns / 1ps

module alu(
    input [7:0] A, B,
    input [3:0] opcode,
    output [7:0] alu_flags,
    output reg [7:0] out
);

reg [8:0] sum, diff; // 8-bit sum/difference with carry
wire diffv, sumv;   // Overflow bits

assign sumv = (sum[7] & ~B[7] & ~A[7]) | (~sum[7] & B[7] & A[7]);       // Overflow logic
assign diffv = (~diff[7] & ~B[7] & A[7]) | (diff[7] & B[7] & ~A[7]);

assign alu_flags[7:4] = 4'b0000;    // reserved bits

assign alu_flags[3] = (out == 0) && (opcode != 4'b1010) && (opcode != 4'b1100) && (opcode != 4'b1101) && (opcode != 4'b1110);     // Z
assign alu_flags[2] = out[7];         // S
assign alu_flags[1] = (opcode == 4'b0000) ? sumv : (opcode == 4'b0010) ? diffv : 1'b0;   // V
assign alu_flags[0] = (opcode == 4'b0000) ? sum[8] : (opcode == 4'b0010) ? diff[8] : 1'b0;   // C

// Combinational Logic
always @(*) begin

    sum = {1'b1, A} + {1'b1, B};
    diff = {1'b1, A} + {1'b1, ~B} + 1'b1;

    case (opcode)
        4'b0000 : out = sum[7:0];
        4'b0010 : out = diff[7:0];
        4'b0100 : out = A & B;
        4'b0110 : out = A | B;
        4'b1000 : out = A ^ B;
        default : out = 0;
    endcase
end

endmodule
