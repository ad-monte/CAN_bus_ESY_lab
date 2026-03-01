import data_bus_pkg::*;
import config_pkg::*;

module io_seven_segment_scrolling (
    input logic clk,
    input logic rst,
    input logic [3:0] seg_data,
    input logic seg_off,
    input logic seg_shift,
    input logic seg_write,
    input logic seg_clear,    
    
    output logic [7:0] displayAN, //this is active low
    output logic [7:0] displayChar //cathodes all displays together for the same position. 
); 
logic [2:0][31:0] data; 
logic [1:0][31:0] data_7seg; //= data[2:1];


    logic timer_overflow;
    
    simple_timer #(
        .timer_start(32'h000000FF)
    ) timer_inst(
        .clk(clk),
        .rst(rst), 
        .timer_overflow(timer_overflow)
    );

    logic [4:0] hex_char;
   // assign hex_char = {seg_off, seg_data};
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
            hex_char <= data_7seg[index_shifter[5]][index_shifter[4:0] +: 8];//To run without shifting, add +1 to first index and change variable to data
            displayAN <= ~(1 << annode_counter);
            index_shifter <= index_shifter + 8;
            annode_counter <= annode_counter + 1;
        end;
    end
    
    logic off;
    logic write;
    logic clear;
    logic shift;
    logic [31:0] ctrl_d;
    logic [1:0][31:0] shifted_data_7seg;

    assign off = seg_off;
    assign write = seg_write;
    assign clear = seg_clear;
    assign shift = seg_shift;

/**
* Now takes the value fmro the controller the same way the 
* previous one took it from the ctrl register.
*/

    always_ff @(posedge clk) begin: cltr_reg
        if (clear || rst) begin
            // data_7seg[0] <= 32'h0B0B0B0B;
            // data_7seg[1] <= 32'h0A0A0A0A;
            data_7seg[0] <= 32'h10101010;
            data_7seg[1] <= 32'h10101010;//All off
            ctrl_d <= 0;
        end else begin
            if (write) begin
                data_7seg[1][31:24] <= {off, seg_data};
                if (shift) begin
                    // data_7seg[0]<={data_7seg[1][7:0],data_7seg[0][31:8]};
                    // data_7seg[1] <= {off, data[0][3:0], data_7seg[1][31:8]};
                    
                    data_7seg[0][23:0]<= data_7seg[0][31:8];
                    data_7seg[0][31:24]<= data_7seg[1][7:0];
                    data_7seg[1][23:0]<= data_7seg[1][31:8];
                    data_7seg[1][31:24] <= {off, seg_data};
                end;
            end else if (shift) begin
                data_7seg[0][23:0]<= data_7seg[0][31:8];
                data_7seg[0][31:24]<= data_7seg[1][7:0];
                data_7seg[1][23:0]<= data_7seg[1][31:8];
                data_7seg[1][31:24]<=8'hFF;//Off value
            end;
            ctrl_d <= data[0];
        end;
        
    end




endmodule