`timescale 1ns / 1ps

module instruction_memory(
    input clk,
    input [7:0] address,
    output reg [7:0] ir1, ir2
);

reg [7:0] inst_mem [0:255]; //256 bytes of instruction memory

initial begin
    $readmemh(
        "C:/Users/Dhruv Sojitra/Documents/RTL/my_cpu_repo/mem/program.hex", 
        inst_mem
    );
end

always @(posedge clk) begin
    ir1 <= inst_mem[address];
    ir2 <= inst_mem[address+1];
end

endmodule



module data_memory(
    input clk,
    input [7:0] data_in,
    input ld_mem,
    input [7:0] address,
    output reg [7:0] data_out
);

reg [7:0] data_mem [0:255]; //256 bytes of data memory  

always @(posedge clk) begin
    if (ld_mem)
        data_mem[address] <= data_in;
    data_out <= data_mem[address];
end

endmodule
