`timescale 1ns / 1ps

module register_file #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 2,
    parameter REG_COUNT = 4
)(
    input clk,
    input [REG_COUNT-1:0] write_en,
    input [ADDR_WIDTH-1:0] dr, sr,
    input [DATA_WIDTH-1:0] data,
    output [DATA_WIDTH-1:0] dr_out, sr_out
);

reg [DATA_WIDTH-1:0] register_file [0:REG_COUNT-1];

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