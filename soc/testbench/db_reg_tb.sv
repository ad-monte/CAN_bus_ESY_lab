import data_bus_pkg::*;
import config_pkg::*;

`timescale 1ns / 1ns

module db_reg_tb;

    // Clock period definitions
    parameter time clk_period = 10;
    logic clk = 0;
    logic rst;
    logic [1:0][31:0] reg_data_i, reg_data_o; 
    logic new_data_i;
    DATA_BUS dslv ();

    db_reg_intf #(.n_words(2)
    )dut(
        .clk(clk), .rst(rst),
        .reg_data_i(reg_data_i), .new_data_i(new_data_i), .reg_data_o(reg_data_o),
        .dslv(dslv)
    );
    always #(clk_period/2) clk = ~clk;

    initial begin
        rst = 0;
        dslv.req = 0;
        dslv.we = 0;
        dslv.be = 32'h00000000;
        dslv.addr = 32'h00000004;
        dslv.wdata = 32'h00000000;
        reg_data_i[0] = 32'hFFFFFFFF;
        reg_data_i[1] = 32'hAAAAAAAA;
        new_data_i = 0;
        
        
        #(clk_period*2);

        dslv.req = 1;
        new_data_i = 1;
        
        #(clk_period*1);
        dslv.we = 1;
        dslv.wdata = 32'h12345678;

        #(clk_period*1);
        dslv.req = 1;   
        dslv.we = 1;

        #(clk_period*1);
        rst = 1;
        
        #(clk_period*5);
        // #cl;
        
        $finish;
    end
endmodule