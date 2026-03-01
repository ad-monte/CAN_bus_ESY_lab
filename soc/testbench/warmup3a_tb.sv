`timescale 1ns / 1ns

module warmup3a_tb;

    // Clock period definitions
    parameter time clk_period = 10;
    logic clk = 0;
    logic rst;

    // signal declarations
    logic [7:0] led;
    logic [15:0] sw;
    logic [4:0] btn;
    logic [7:0] AN, SSD; //display common Anode
    logic CA;
    logic CB;
    logic CC;
    logic CD;
    logic CE;
    logic CF;
    logic CG;
    logic DP; 
    logic [10:1] JA, JA2;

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
        .led(led),
        .AN(AN), //display common Anode
        .CA(CA),
        .CB(CB),
        .CC(CC),
        .CD(CD),
        .CE(CE),
        .CF(CF),
        .CG(CG),
        .DP(DP),
        .JA(JA)
    );

    lt16soc_top #(
        .RST_ACTIVE_HIGH(1'b1)
    ) dut2 (
        .clk_sys(clk),
        .rst(rst),
        .BTNC(),  // Button Center - Pin N17, LVCMOS33
        .BTNU(),  // Button Up     - Pin M18, LVCMOS33
        .BTNL(),  // Button Left   - Pin P17, LVCMOS33
        .BTNR(),  // Button Right  - Pin M17, LVCMOS33
        .BTND(),
        .sw(sw),        
        .led(led),
        .AN(AN), //display common Anode
        .CA(CA),
        .CB(CB),
        .CC(CC),
        .CD(CD),
        .CE(CE),
        .CF(CF),
        .CG(CG),
        .DP(DP),
        .JA(JA2)
    );
    assign SSD ={DP, CG, CF, CE, CD, CC, CB, CA};

    logic can_bus;
    assign can_bus = JA[3] && JA2[3];
    assign JA[1] = can_bus;
    assign JA2[1] = can_bus;


    always #(clk_period/2) clk = ~clk;
    
    initial begin
        rst = 0;
        sw = 0;
        btn = {0, 0, 0, 0};
        #10;
        sw = 16'h0000;
        rst = 1;
        // #100us;
        sw = 16'h0001;
        btn[0] = 1;
        #10;
        btn[0] = 0;
        #30us;
        sw = 16'h0002;
        #10us;
        btn[1] = 1;
        #20;
        btn[1] = 0;
        #50us;
        sw = 16'h0003;
        btn[2] = 1;
        #10;
        btn[2] = 0;
        #10us;
        btn[4] = 1;
        #10;
        btn[4] = 0;
        #80us;
        btn[4] = 1;
        #10;
        btn[4] = 0;
        #10;
        #120us;
        
        $finish;
    end
endmodule