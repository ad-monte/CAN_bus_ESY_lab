import data_bus_pkg::*;
import config_pkg::*;

module io_sw #(
    parameter base_addr_type base_addr, //= CFG_BADR_LED,
    parameter addr_mask_type addr_mask  //= CFG_MADR_LED
) (
    input  logic clk, 
    input  logic rst, 

    input logic [4:0] buttons, 
    input logic [15:0] switches, 
    
    output logic irq=0,
    //input logic read, //to connect reg_data_o

    DATA_BUS.Slave dslv
);

    logic [0:0][31:0] data;
    logic read;

    db_reg_intf #(
        .base_addr(base_addr),
        .addr_mask(addr_mask),
        .n_words(1),
        .reg_init(32'h00000000) //default is off
    ) db_reg_intf_inst(
        .clk(clk),
        .rst(rst),
        .reg_data_i(data), //connect 5 buttons and 16 switches
        .new_data_i(new_data_i),
        .reg_data_o(),//can be unconnected
        
        .reg_read_o(read), //to create irq
        .dslv(dslv)
    );
    

    
//Hay que agregar que dispare el new_data_i cuando haya un cambio en los switches o buttons
//Hay que asignar valores en el databus, como el write enable, bitmask y otros
    assign data[0][15:0] = switches;
    assign data[0][20:16] = buttons; //used to be {0,0,0,0,0}
    assign data[0][31:21] = 11'd0;
    //assign irq = (buttons[0] | buttons[1] | buttons[2] | buttons[3] | buttons[4]) ? 1 : 0;
    
    always @(buttons, read) begin: irq_proc
    
    if ((buttons[0] | buttons[1] | buttons[2] | buttons[3] | buttons[4]) & !read) //why is it only working with button BTND 
    irq = 1;
    else if (read)    
    irq = 0;  
    
    end
    
    
endmodule

