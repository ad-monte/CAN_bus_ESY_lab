`timescale 1ns/1ps

module scrolling_buffer_tb;

    localparam int BUFF_SIZE = 16;

    logic clk;
    logic rst;
    logic buffer_clear;
    logic buffer_write;
    logic [4:0] buffer_data;
    logic next_char;
    logic [4:0] hex_char;

    logic [BUFF_SIZE-1:0][4:0] init_buffer = '0;

    scrolling_buffer #(
        .buff_size(BUFF_SIZE)
    ) dut (
        .clk(clk),
        .rst(rst),
        .buffer_clear(buffer_clear),
        .buffer_write(buffer_write),
        .buffer_data(buffer_data),
        .next_char(next_char),
        .hex_char(hex_char)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        rst = 1;
        buffer_clear = 0;
        buffer_write = 0;
        buffer_data = 0;
        next_char = 0;

        repeat(4) @(posedge clk);
        rst = 0;

        buffer_data = 5'h01;
        buffer_write = 1;
        repeat(2) @(posedge clk);
        
        buffer_write = 0;
        repeat(2) @(posedge clk);
        
        buffer_data = 5'h02;
        buffer_write = 1;
        repeat(2) @(posedge clk);

        buffer_write = 0;
        repeat(2) @(posedge clk);
        
        buffer_data = 5'h02;
        buffer_write = 1;
        repeat(2) @(posedge clk);
        buffer_write = 0;
        next_char = 1;
        repeat(16) @(posedge clk);
        next_char = 0;
        buffer_write = 1;
        repeat(1) @(posedge clk);

        buffer_data = 5'h03;
        buffer_write = 1;
        repeat(2) @(posedge clk);

        buffer_write = 0;
        next_char = 1; 
        repeat(3) @(posedge clk);
        next_char = 0;
        buffer_write = 1;
        repeat(1) @(posedge clk);

        buffer_data = 5'h05;
        buffer_write = 1;
        repeat(3) @(posedge clk);
        
        buffer_data = 5'h0F;
        buffer_write = 1;
        repeat(3) @(posedge clk);

        buffer_data = 5'h0A;
        buffer_write = 1;
        repeat(5) @(posedge clk);

        buffer_write = 0;
        next_char = 1;
        repeat(32) @(posedge clk);
        next_char = 0;

        buffer_clear = 1;
        @(posedge clk);
        buffer_clear = 0;

        repeat(5) @(posedge clk);

        $finish;
    end

endmodule
