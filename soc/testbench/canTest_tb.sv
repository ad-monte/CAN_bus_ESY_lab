`timescale 1ns / 1ns

module canTest_tb;
    
 // Clock period definitions
    parameter time clk_period = 10;
    logic clk = 0;
    logic rst;

    // signal declarations
    logic [7:0] led, led2;
    logic [15:0] sw, sw2;
    logic [4:0] btn, btn2;
    logic [7:0] AN, AN2, SSD, SSD2; //display common Anode
    logic CA, CA2;
    logic CB, CB2;
    logic CC, CC2;
    logic CD, CD2;
    logic CE, CE2;
    logic CF, CF2;
    logic CG, CG2;
    logic DP, DP2; 
    logic [4:1] JD, JD2;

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
        .JD(JD)
    );

    lt16soc_top #(
        .RST_ACTIVE_HIGH(1'b1)
    ) dut2 (
        .clk_sys(clk),
        .rst(rst),
        .BTNC(btn2[0]),  // Button Center - Pin N17, LVCMOS33
        .BTNU(btn2[1]),  // Button Up     - Pin M18, LVCMOS33
        .BTNL(btn2[2]),  // Button Left   - Pin P17, LVCMOS33
        .BTNR(btn2[3]),  // Button Right  - Pin M17, LVCMOS33
        .BTND(btn2[4]),
        .sw(sw2),        
        .led(led2),
        .AN(AN2), //display common Anode
        .CA(CA2),
        .CB(CB2),
        .CC(CC2),
        .CD(CD2),
        .CE(CE2),
        .CF(CF2),
        .CG(CG2),
        .DP(DP2),
        .JD(JD2)
    );
    assign SSD ={DP, CG, CF, CE, CD, CC, CB, CA};
    assign SSD2 ={DP2, CG2, CF2, CE2, CD2, CC2, CB2, CA2};

    logic can_bus;
    assign can_bus = JD[2] && JD2[2];
    assign JD[3] = can_bus;
    assign JD2[3] = can_bus;


    always #(clk_period/2) clk = ~clk;
    
    initial begin
        rst = 0;
        sw = 0;
        btn = {0, 0, 0, 0};
        btn2 = {0, 0, 0, 0};
        #10;
        sw = 16'h0000;
        rst = 1;
        #50us;
        sw = 16'h0003;
        sw2 = 16'h00AB;
        // btn[2] = 1;
         #10;
        // btn[2] = 0;
        for(int i=0; i<2; i=i+1) begin
            #10us;
            sw2 = 16'h00AB;
            btn[4] = 1;
            #10;
            btn[4] = 0;
            #150us;
            sw = 16'h000D;
            btn[4] = 1;
            #10;
            btn[4] = 0;
            #150us;
            sw = 16'h000E;
            btn[4] = 1;
            #10;
            btn[4] = 0;
            #150us;
            sw2 = 16'h0009;
            btn2[4] = 1;
            #10;
            btn2[4] = 0;
            #10;
            #150us;
            sw2 = 16'h00DF;
            btn2[4] = 1;
            #10;
            btn2[4] = 0;
            #150us;
            sw = 16'h00EE;
            btn[4] = 1;
            #10;
            btn[4] = 0;
            #150us;
            sw = 16'h02FC;
            btn[2] = 1;
            #10;
            btn[2] = 0;     
            #150us;
            sw2 = 16'h03FC;
            btn2[2] = 1;
            #10;
            btn2[2] = 0;
            #300us;
        end
        
        
        $finish;
    end
endmodule