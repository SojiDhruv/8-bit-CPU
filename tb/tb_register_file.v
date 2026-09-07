`timescale 1ns / 1ps

module tb_register_file();

    reg clk;
    reg [3:0] write_en;
    reg [1:0] dr, sr;
    reg [7:0] data;

    wire [7:0] dr_out, sr_out;

    register_file file_ut (
        .clk(clk),
        .write_en(write_en),
        .dr(dr),
        .sr(sr),
        .data(data),
        .dr_out(dr_out),
        .sr_out(sr_out)
    );


    always #5 clk = ~clk;

    initial begin
        clk = 0;
        write_en = 0;

        // write to R0
        @(negedge clk);
        write_en = 4'b0001;
        data = 8'd55;
        dr = 2'b00;
        sr = 2'b00;

        // testing writes when write_en = 0
        @(negedge clk);
        write_en = 0;
        data = 8'd42;
        @(posedge clk);

        // R1
        @(negedge clk);
        write_en = 4'b0010;
        data = 8'd60;
        dr = 2'b01;
        sr = 2'b01;

        @(negedge clk);
        write_en = 0;
        data = 8'd42;
        @(posedge clk);

        // R2
        @(negedge clk);
        write_en = 4'b0100;
        data = 8'd65;
        dr = 2'b10;
        sr = 2'b10;

        @(negedge clk);
        write_en = 0;
        data = 8'd42;
        @(posedge clk);

        // R3
        @(negedge clk);
        write_en = 4'b1000;
        data = 8'd70;
        dr = 2'b11;
        sr = 2'b11;

        @(negedge clk);
        write_en = 0;
        data = 8'd42;
        @(posedge clk);

        // checking storage property
        @(negedge clk);
        write_en = 0;
        dr = 0;
        sr = 2'b10;
        
        @(negedge clk);
        write_en = 0;
        dr = 2'b01;
        sr = 2'b11;

        @(negedge clk); // wait one more falling edge
        $finish;
    end

endmodule