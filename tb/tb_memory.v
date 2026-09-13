`timescale 1ns / 1ps

module tb_instruction_memory();

    reg clk;
    reg [7:0] address;

    wire [7:0] ir1, ir2;

    instruction_memory inst_mem_UT (
        .clk(clk),
        .address(address),
        .ir1(ir1),
        .ir2(ir2)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        address = 0;

        @(negedge clk);
        address = 8'd2;
        
        @(negedge clk);
        address = 8'd4;
        
        @(negedge clk);
        address = 8'd8;
        
        $finish;
    end

endmodule



module tb_data_memory();

    reg clk;
    reg [7:0] data_in;
    reg write_en;
    reg [7:0] address;

    wire [7:0] data_out;

    data_memory mem_UT (
        .clk(clk),
        .data_in(data_in),
        .write_en(write_en),
        .address(address),
        .data_out(data_out)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        write_en = 1;
        data_in = 0;
        address = 8'd8;

        @(negedge clk);
        write_en = 0;
        data_in = 8'h3A;

        @(negedge clk);
        write_en = 1;    

        @(negedge clk);
        @(negedge clk);
        
        $finish;
    end

endmodule
