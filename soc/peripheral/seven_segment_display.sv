import data_bus_pkg::*;
import config_pkg::*;

module io_seven_segment #(
    parameter base_addr_type base_addr, //= CFG_BADR_LED,
    parameter addr_mask_type addr_mask  //= CFG_MADR_LED
     
) (
    input  logic clk, 
    input  logic rst, 

    output logic [7:0] displayAN, //this is active low
    output logic [7:0] displayChar, //cathodes all displays together for the same position. 

    DATA_BUS.Slave dslv
);

logic [1:0][31:0] data; 

    db_reg_intf #(
        .base_addr(base_addr),
        .addr_mask(addr_mask),
        .n_words(2),
        .reg_init(32'h00000000) //default is off

    ) db_reg_intf_inst(
        .clk(clk),
        .rst(rst),
        .reg_data_i(), //unconnect 
        .new_data_i(),//NOT USED
        .reg_data_o(data),//outputs for display
        
        .reg_read_o(), //fror irq. NOT IN USE
        .dslv(dslv)
    );

    logic timer_overflow;
    
    simple_timer #(
        .timer_start(32'h000000FF)
    ) timer_inst(
        .clk(clk),
        .rst(rst), 
        .timer_overflow(timer_overflow)
    );

    logic [4:0] hex_char;
   // logic [7:0] cathode_val;
    hex2physical SeSdecoder(
        .hex(hex_char),
        .cathodes(displayChar)
    ); 


    //I did nothing here.
    //assign displayChar<=cathode_val;
    logic [2:0] annode_counter;
    logic [5:0] index_shifter;
    
    always_ff @(posedge clk) begin
        if (rst) begin
            hex_char <= 0;
            displayAN <= 0;
            index_shifter <= 0;
            annode_counter <= 0;
        end else if (timer_overflow) begin
            hex_char <= data[index_shifter[5]][index_shifter[4:0] +: 8];
            displayAN <= ~(1 << annode_counter);
            index_shifter <= index_shifter + 8;
            annode_counter <= annode_counter + 1;
        end;
    end




endmodule