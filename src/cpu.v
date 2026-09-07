`timescale 1ns / 1ps

module cpu(
    input clk, // reset,
    //temporary inputs (tb)
    input [3:0] write_en,
    input [2:0] opcode,
    input [1:0] dr, sr,
    // temporary outputs (tb)
    output [7:0] alu_out,
    output [7:0] status_register,
    output [7:0] dr_out, sr_out,

    // temp tb inputs
    input [7:0] test_data,
    input use_test_data
);

// reg [1:0] dr, sr;
// reg [3:0] write_en;
// reg [2:0] opcode;

// wire [7:0] alu_out;
// wire [7:0] status_register;
// wire [1:0] dr_out, sr_out;

// temporary mux to test function
wire [7:0] data;
assign data = use_test_data ? test_data : alu_out;

alu alu_8bit (
    .A(dr_out),
    .B(sr_out),
    .opcode(opcode),
    .status_register(status_register),
    .out(alu_out)
);

register_file rf_8bit (
    .clk(clk),
    .write_en(write_en),
    .dr(dr),
    .sr(sr),
    .data(data),
    .dr_out(dr_out),
    .sr_out(sr_out)
);

endmodule