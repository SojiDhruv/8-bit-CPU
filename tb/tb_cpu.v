`timescale 1ns / 1ps

module tb_cpu();

    reg clk;
    reg [3:0] write_en;
    reg [2:0] opcode;
    reg [1:0] dr, sr;
    reg [7:0] data;
    reg use_test_data;
    
    wire [7:0] alu_out, status_register;
    wire [7:0] dr_out, sr_out;

    cpu cpu_ut (
        .clk(clk),
        .write_en(write_en),
        .opcode(opcode),
        .dr(dr),
        .sr(sr),
        .alu_out(alu_out),
        .status_register(status_register),
        .dr_out(dr_out),
        .sr_out(sr_out),
        .test_data(data),
        .use_test_data(use_test_data)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        opcode = 0;
        dr = 0;
        sr = 0;
        use_test_data = 1;
        write_en = 4'b0001;
        data = 8'd20;

        @(negedge clk);
        write_en = 4'b0010;
        data = 8'd25;
        dr = 2'b01;

        @(negedge clk);
        write_en = 4'b0100;
        data = 8'd30;
        dr = 2'b10;

        @(negedge clk);
        write_en = 4'b1000;
        data = 8'd35;
        dr = 2'b11;

        @(negedge clk);
        use_test_data = 0;
        write_en = 0;

        @(negedge clk);
        opcode = 3'b000;
        write_en = 4'b0001;
        dr = 2'b00;
        sr = 2'b10;

        @(negedge clk);
        opcode = 3'b000;
        write_en = 4'b0010;
        dr = 2'b01;
        sr = 2'b11;

        $finish;
    end

endmodule