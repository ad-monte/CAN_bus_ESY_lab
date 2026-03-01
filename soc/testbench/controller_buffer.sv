`timescale 1ns/1ns

module controller_buffer;

    // --------------------------------------------------
    // Clock & Reset
    // --------------------------------------------------
    logic clk;
    logic rst;

    initial clk = 0;
    always #5 clk = ~clk;   // 100 MHz clock

    // --------------------------------------------------
    // Testbench-driven inputs
    // --------------------------------------------------
    logic on_off;
    logic cnt_done;
    logic buffer_write;
    logic [4:0] buffer_data;
    logic buffer_clear;

    // --------------------------------------------------
    // Internal interconnect signals
    // --------------------------------------------------
    logic next_char;
    logic [4:0] hex_char;

    logic cnt_start;
    logic [3:0] seg_data;
    logic seg_off;
    logic seg_shift;
    logic seg_write;
    logic seg_clear;

    // --------------------------------------------------
    // DUTs
    // --------------------------------------------------
    scrolling_buffer #(
        .buff_size(8),
        .min_wraparound_value(3)
    ) buffer_u (
        .clk(clk),
        .rst(rst),
        .buffer_clear(buffer_clear),
        .buffer_write(buffer_write),
        .buffer_data(buffer_data),
        .next_char(next_char),
        .hex_char(hex_char)
    );

    scrolling_controller controller_u (
        .clk(clk),
        .rst(rst),
        .on_off(on_off),
        .cnt_start(cnt_start),
        .cnt_done(cnt_done),
        .next_char(next_char),
        .hex_char(hex_char),
        .seg_data(seg_data),
        .seg_off(seg_off),
        .seg_shift(seg_shift),
        .seg_write(seg_write),
        .seg_clear(seg_clear)
    );

    // --------------------------------------------------
    // Stimulus
    // --------------------------------------------------
    initial begin
        // defaults
        rst = 1;
        on_off = 0;
        cnt_done = 0;
        buffer_write = 0;
        buffer_data = 0;
        buffer_clear = 0;

        // reset
        repeat (3) @(posedge clk);
        rst = 0;

        // --------------------------------------------------
        // Write buffer contents
        // --------------------------------------------------
        write_char(5'b0_0001);
        write_char(5'b0_0010);
        write_char(5'b0_0011);
        write_char(5'b1_0100);
        write_char(5'b0_0101);

        // --------------------------------------------------
        // Turn scrolling ON
        // --------------------------------------------------
        @(posedge clk);
        on_off = 1;
        @(posedge clk);
        on_off = 0;

        // --------------------------------------------------
        // Manually emulate counter done pulses
        // --------------------------------------------------
        repeat (5) begin
            repeat (3) @(posedge clk);
            cnt_done = 1;
            @(posedge clk);
            cnt_done = 0;
        end
        
        @(posedge clk);
        on_off = 1;
        @(posedge clk);
        on_off = 0;

        @(posedge clk);
        on_off = 1;
        @(posedge clk);
        on_off = 0;

        repeat (5) begin
            repeat (3) @(posedge clk);
            cnt_done = 1;
            @(posedge clk);
            cnt_done = 0;
        end

        // --------------------------------------------------
        // Clear buffer
        // --------------------------------------------------
        @(posedge clk);
        buffer_clear = 1;
        @(posedge clk);
        buffer_clear = 0;

        repeat (5) @(posedge clk);
        $finish;
    end

    // --------------------------------------------------
    // Helper task
    // --------------------------------------------------
    task write_char(input logic [4:0] data);
        begin
            @(posedge clk);
            buffer_data  = data;
            buffer_write = 1;
            @(posedge clk);
            buffer_write = 0;
        end
    endtask

endmodule
