import data_bus_pkg::*;
import config_pkg::*;

module io_sw_expanded #(
    parameter base_addr_type base_addr, //= CFG_BADR_LED,
    parameter addr_mask_type addr_mask  //= CFG_MADR_LED
) (
    input  logic clk, 
    input  logic rst, 

    input logic [4:0] buttons, 
    input logic [15:0] switches, 
    
    output logic [2:0] irq,
    //input logic read, //to connect reg_data_o

    DATA_BUS.Slave dslv
);

    logic [0:0][31:0] data, old_data;
    logic new_data_i;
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
    
    always @(buttons, read) begin: irq_proc
    //Can recreate so we have only three interupts, since interrupt 4 is a proble.
    //We would use interrupts for: up/down, left/right, and center, thus, three interrupts. 
    
    if (|buttons[2:0] & !read) //why is it only working with button BTND 
        irq = buttons[2:0];
    else if (read)    
        irq = 3'b000;  
    end

    always @(posedge clk) begin: new_data_proc
        new_data_i <= 1'b0;
        if (rst) begin
            old_data <= 32'b0;
            new_data_i <= 1'b0;
        end else begin
            if (data != old_data) begin
                new_data_i <= 1'b1;
            end else begin
                new_data_i <= 1'b0;
            end
        end
        old_data <= data;

    end
    
    
endmodule

