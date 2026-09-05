`timescale 1ns / 1ps

module alu(
    input [7:0] A, B,
    input [2:0] opcode,
    output [7:0] status_register,
    output reg [7:0] out
);

reg [8:0] sum, diff; // 8-bit sum/difference with carry
wire diffv, sumv;   // Overflow bits

assign sumv = (sum[7] & ~B[7] & ~A[7]) | (~sum[7] & B[7] & A[7]);       // Overflow logic
assign diffv = (~diff[7] & ~B[7] & A[7]) | (diff[7] & B[7] & ~A[7]);

assign status_register[7:5] = 3'b000;    // reserved bits

assign status_register[4] = opcode[2] & (opcode[1] | opcode[0]);    // illegal opcode
assign status_register[3] = (out == 0);     // Z
assign status_register[2] = out[7];         // S
assign status_register[1] = (opcode == 3'b000) ? sumv : (opcode == 3'b001) ? diffv : 1'b0;   // V
assign status_register[0] = (opcode == 3'b000) ? sum[8] : (opcode == 3'b001) ? diff[8] : 1'b0;   // C

// Combinational Logic
always @(*) begin

    sum = {0'b1, A} + {0'b1, B};
    diff = {0'b1, A} + {0'b1, ~B} + 0'b1;

    case (opcode)
        3'b000 : out = sum[7:0];
        3'b001 : out = diff[7:0];
        3'b010 : out = A & B;
        3'b011 : out = A | B;
        3'b100 : out = A ^ B;
        default : out = 0;
    endcase
end

endmodule