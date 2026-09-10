`timescale 1ns / 1ps

module tb_program_counter();

    reg clk;
    reg reset;
    reg [7:0] ir2;
    reg [2:0] opcode;

    wire [7:0] program_counter;

    program_counter pc_ut (
        .clk(clk),
        .reset(reset),
        .ir2(ir2),
        .opcode(opcode),
        .program_counter(program_counter)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        reset = 1;
        ir2 = 8'h3A;

        // testing for 7 opcodes
        @(negedge clk);
        reset = 0;
        opcode = 3'b000;
        @(negedge clk);
        opcode = 3'b001;
        @(negedge clk);
        opcode = 3'b010;
        @(negedge clk);

        // testing reset
        reset = 1;
        @(negedge clk);

        // continuing opcode test
        reset = 0;
        opcode = 3'b011;
        @(negedge clk);
        opcode = 3'b100;
        @(negedge clk);
        opcode = 3'b101;
        @(negedge clk);
        opcode = 3'b110;
        @(negedge clk);

        // testing BEQ  
        opcode = 3'b111;
        #10;

        $finish;
    end

endmodule