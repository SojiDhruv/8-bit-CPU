`timescale 1ns / 1ps

module register_file(
    input clk,
    input [3:0] write_en,
    input [1:0] dr, sr,
    input [7:0] data,
    output [7:0] dr_out, sr_out
);

reg [7:0] register_file [0:3];

always @(posedge clk) begin
    case (write_en)
        4'b0001 : register_file[0] <= data;
        4'b0010 : register_file[1] <= data;
        4'b0100 : register_file[2] <= data;
        4'b1000 : register_file[3] <= data;
    endcase
end

assign dr_out = (dr == 2'b00) ? register_file[0] :
                (dr == 2'b01) ? register_file[1] :
                (dr == 2'b10) ? register_file[2] : register_file[3];

assign sr_out = (sr == 2'b00) ? register_file[0] :
                (sr == 2'b01) ? register_file[1] :
                (sr == 2'b10) ? register_file[2] : register_file[3];

endmodule