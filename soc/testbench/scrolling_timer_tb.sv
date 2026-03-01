`timescale 1ns/1ps

module simple_timer_tb;

    logic clk;
    logic rst;
    logic cnt_start;
    logic cnt_done;
    logic [31:0] cnt_value;

    scrolling_timer dut (
        .clk(clk),
        .rst(rst),
        .cnt_start(cnt_start),
        .cnt_done(cnt_done),
        .cnt_value(cnt_value)
    );

    always #5 clk = ~clk;

    initial begin
        $display("===== Simple Timer Testbench Start =====");

        clk       = 0;
        rst       = 1;
        cnt_start = 0;
        cnt_value = 0;

        repeat(3) @(posedge clk);
        rst = 0;

        cnt_value = 10;
        cnt_start = 1;
        @(posedge clk);
        cnt_start = 0;

        wait(cnt_done === 1);
        $display("[%0t] Timer finished counting from 10", $time);

        @(posedge clk);

        cnt_value = 3;
        cnt_start = 1;
        @(posedge clk);
        cnt_start = 0;

        wait(cnt_done === 1);
        $display("[%0t] Timer finished counting from 3", $time);

        $display("===== Simple Timer Testbench Completed =====");
        $finish;
    end

endmodule
