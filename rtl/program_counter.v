`timescale 1ns / 1ps

module program_counter(
    input clk,
    input reset,
    input [7:0] ir2, // instruction register for immediates
    input Z_flag,
    input [3:0] opcode,
    
    output reg [7:0] program_counter
);

wire [1:0] pcmux_sel;
assign pcmux_sel[0] = opcode[3] && (opcode[2] || opcode[1]);
assign pcmux_sel[1] = opcode[1] && opcode[2] && opcode[3];

always @(posedge clk) begin
    if (reset)
        program_counter <= 0;

    if (ctrl.)
    else begin
        case(pcmux_sel)
            2'b00 : program_counter <= program_counter + 1;
            2'b01 : program_counter <= program_counter + 2;
            2'b10, 2'b11: begin 
                if (Z_flag)
                    program_counter <= ir2;
                else
                    program_counter <= program_counter + 2;
            end
        endcase
    end
end

endmodule
