`timescale 1ns / 1ns

module warmup1_tb;

    // Clock period definitions
    parameter time clk_period = 10;
    logic clk = 0;
    logic rst;

    // signal declarations
    logic [7:0] led;
    logic [15:0] sw;
    lt16soc_top #(
        .RST_ACTIVE_HIGH(1'b1)
    ) dut (
        .clk_sys(clk),
        .rst(rst),
        .sw(sw),
        .led(led)
    );

    always #(clk_period/2) clk = ~clk;

    initial begin
        rst = 0;
        sw = 0;
        #10;
        sw = 16'h0000;
        rst = 1;
        #10us;
        sw = 16'h0001;
        #30us;
        sw = 16'h0002;
        #50us;
        sw = 16'h0003;
        
        #40000;
        
        $finish;
    end
endmodule