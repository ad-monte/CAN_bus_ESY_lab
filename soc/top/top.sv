import data_bus_pkg::*;
import config_pkg::*;

module lt16soc_top #(
    parameter logic RST_ACTIVE_HIGH = 1'b1
) (
    input logic clk_sys, //clock signal
    input logic rst, //external reset button
    input logic [15 : 0]  sw, //16 switches
    input BTNC,  // Button Center - Pin N17, LVCMOS33
    input BTNU,  // Button Up     - Pin M18, LVCMOS33
    input BTNL,  // Button Left   - Pin P17, LVCMOS33
    input BTNR,  // Button Right  - Pin M17, LVCMOS33
    input BTND,  // Button Down   - Pin P18, LVCMOS33
    output logic [7 : 0] led,
    output logic [7:0] AN, //display common Anode
    output logic CA,
    output logic CB,
    output logic CC,
    output logic CD,
    output logic CE,
    output logic CF,
    output logic CG,
    output logic DP,
    output logic can_n_read_en,
    output logic can_tx,
    input logic can_rx,
    output logic can_driver_en

);

    DATA_BUS  db_slv_vector [NSLV-1 : 0] ();
    DATA_BUS  db_mst_vector [NMST-1 : 0] ();

    INSTR_BUS ibus ();

    logic rst_gen;

    logic [15:0] irq_lines;

    assign rst_gen = ~rst;//RST_ACTIVE_HIGH?~rst:rst;
    
    logic clk;

    // assign clk = clk_sys;

    clk_div clock_div_inst(
       .clk_out1(clk),
       .reset(rst_gen),
       .locked(),
       .clk_in1(clk_sys)
   );

    corewrapper corewrap_inst (
        .clk(clk),
        .rst(rst_gen),
        .irq_lines(irq_lines),
        .imst(ibus),
        .dmst(db_mst_vector[CFG_CORE])
    );

    data_interconnect dicn_inst (
        .clk(clk),
        .rst(rst_gen),
        .mst(db_mst_vector),
        .slv(db_slv_vector)
    );

    memwrapper #(
        .base_addr(CFG_BADR_MEM),
        .addr_mask(CFG_MADR_MEM)
    ) memwrap_inst(
        .clk(clk),
        .rst(rst_gen),
		.fault(),
        .islv(ibus),
		.dslv(db_slv_vector[CFG_MEM])
    );

    io_led #(
        CFG_BADR_LED, CFG_MADR_LED
    ) led_inst(
        clk, rst_gen, led, db_slv_vector[CFG_LED]
    );

    logic [4:0] btn;
    assign btn = {BTNC, BTNU, BTNL, BTNR, BTND};
    //Remake so that we have onlz 3 interrupts and not 4. 
    io_sw_expanded #(
        CFG_BADR_SW, CFG_MADR_SW
    ) sw_inst(
        clk, rst_gen, btn, sw, irq_lines[2:0], db_slv_vector[CFG_SW]
    );

    // io_sw #(
    //     CFG_BADR_SW, CFG_MADR_SW
    // ) sw_inst(
    //     clk, rst_gen, btn, sw, irq_lines[0], db_slv_vector[CFG_SW]
    // );


    logic [7:0] displayChar;
    
    assign {DP, CG, CF, CE, CD, CC, CB, CA} = displayChar;
  
    //Commenting while I test BTN IRQ
    
    scrolling_top #(
    CFG_BADR_SeSD, CFG_MADR_SeSD   
    ) seven_segment_inst (
        clk, rst_gen, AN, displayChar, db_slv_vector[CFG_SeSD]/*, led *//*LED for debugging, unnedded now*/
        );

    //logic can_rx, can_tx, can_driver_en, can_n_read_en;

    
    // assign JD[1] = can_n_read_en;
    // assign JD[2] = can_tx;
    // assign can_rx = JD[3];
    // assign JD[4] = can_driver_en;
    

    can_wrapper #( 
        .base_addr(CFG_BADR_CAN), 
        .addr_mask(CFG_MADR_CAN)
    ) can_inst(clk, rst_gen, can_rx, can_tx, can_driver_en, can_n_read_en,  irq_lines[3],  
                db_slv_vector[CFG_CAN] 
                 );                           
                            
            /*input  logic rx_i,
            output logic tx_o,
            output logic driver_en,
            output logic n_read_en,*/

            //output logic irq,// which irq??            
        


    

endmodule