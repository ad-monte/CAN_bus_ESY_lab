`timescale 1ns / 1ns

module warmup2_isr_tb;

    // Clock period definitions
    parameter time clk_period = 10;
    logic clk = 0;
    logic rst;

    // signal declarations
    logic [7:0] led;
    logic [15:0] sw;
    logic [4:0] btn;
    lt16soc_top #(
        .RST_ACTIVE_HIGH(1'b1)
    ) dut (
        .clk_sys(clk),
        .rst(rst),
        .BTNC(btn[0]),  // Button Center - Pin N17, LVCMOS33
        .BTNU(btn[1]),  // Button Up     - Pin M18, LVCMOS33
        .BTNL(btn[2]),  // Button Left   - Pin P17, LVCMOS33
        .BTNR(btn[3]),  // Button Right  - Pin M17, LVCMOS33
        .BTND(btn[4]),
        .sw(sw),        
        .led(led)
    );

    always #(clk_period/2) clk = ~clk;

    initial begin
        rst = 0;
        sw = 0;
        btn = {0, 0, 0, 0, 0};
        #10;
        sw = 16'h0000;
        rst = 1;
        #12us;
        sw = 16'h0001;
        btn[4] = 1;
        #10;
        btn[4] = 0;
        #30us;
        sw = 16'h0002;
        #10us;
        btn[3] = 1;
        #20;
        btn[3] = 0;
        #50us;
        sw = 16'h0003;
        btn[2] = 1;
        #10us;
        btn[2] = 0;
        #10us;
        btn[1] = 1;
        #10us;
        btn[1] = 0;
        #10us;
        btn[0] = 1;
        #10us;
        btn[0] = 0;
        #10us;
        #40000;
        
        $finish;
    end
endmodule