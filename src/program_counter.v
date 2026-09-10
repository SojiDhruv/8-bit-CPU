`timescale 1ns / 1ps

module program_counter(
    input clk,
    input [7:0] ir2, // instruction register for immediates
    input [2:0] opcode,
    output reg [7:0] program_counter
);

wire pcmux_sel;
assign pcmux_sel = opcode[0] && opcode[1] && opcode[2];

always @(posedge clk) begin
    if (pcmux_sel)
        program_counter <= ir2;
    else
        program_counter <= program_counter + 1;
end

endmodule