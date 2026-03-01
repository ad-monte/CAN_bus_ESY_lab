module scrolling_top #(
    parameter base_addr_type base_addr, //= CFG_BADR_LED,
    parameter addr_mask_type addr_mask  //= CFG_MADR_LED
     
) (
    input  logic clk, 
    input  logic rst, 

    output logic [7:0] displayAN, //this is active low
    output logic [7:0] displayChar, //cathodes all displays together for the same position. 

    DATA_BUS.Slave dslv

    // output logic [7:0] led //debugging LEDs
);

logic [1:0][31:0] data, data_feedback; 
logic [31:0] ctrl_word;
logic [1:0] new_data_i;
db_reg_intf #(
        .base_addr(base_addr),
        .addr_mask(addr_mask),
        .n_words(2),
        .reg_init(32'h00000000) //default is off

    ) db_reg_intf_inst(
        .clk(clk),
        .rst(rst),
        .reg_data_i(data_feedback), //unconnect {data_7seg, ctrl_wrd}
        .new_data_i(new_data_i),//NOT USED
        .reg_data_o(data),//outputs for display
        
        .reg_read_o(), //fror irq. NOT IN USE
        .dslv(dslv)
    );

logic cnt_start, cnt_done;
logic [31:0] cnt_value;
assign cnt_value = data[1];
scrolling_timer sTimer (
        .clk(clk),
        .rst(rst),
        .cnt_start(cnt_start),
        .cnt_done(cnt_done),
        .cnt_value(cnt_value)
    );




logic [3:0] seg_data;
logic seg_shift, seg_write, seg_clear, seg_off;

io_seven_segment_scrolling seven_segment_display(
    .clk         (clk),
    .rst         (rst),
    .seg_data    (seg_data),
    .seg_off     (seg_off),
    .seg_shift   (seg_shift),//Cambio acá
    .seg_write   (seg_write),//Cambio acá
    .seg_clear   (seg_clear),
    .displayAN   (displayAN),
    .displayChar (displayChar)
);

logic buffer_write, buffer_clear, on_off, next_char;
logic [4:0] buffer_data, hex_char;
logic [31:0] ptr_read_out;

scrolling_controller scrolling_controller_inst (
    .clk        (clk),
    .rst        (rst),
    .on_off     (on_off),
    .cnt_start  (cnt_start),
    .cnt_done   (cnt_done),
    .next_char  (next_char),
    .hex_char   (hex_char),
    .seg_data   (seg_data),
    .seg_off    (seg_off),
    .seg_shift  (seg_shift),
    .seg_write  (seg_write),
    .seg_clear  (seg_clear)
);

/**
Debugging LED funcitonality
 LED logic: 
 LED[0] toggles on next_char
 LED[1] toggles on seg_write
 LED[2] toggles on cnt_done
 LED[7:3] shows ptr_read_out from the scrolling buffer
*/
// always_ff @ (posedge clk) begin
//     if (rst) begin
//         led <= '{default: 1'b0};
//     end else begin
//         if(next_char) begin
//             led[0] <= ~led[0]; //toggle
//             led[7:3] <= ptr_read_out; //turn off other leds
//         end
//         if(seg_write) begin
//             led[1] <= ~led[1]; //toggle
//         end
//         if(cnt_done) begin
//             led[2] <= ~led[2]; //toggle
//         end
//     end
// end

scrolling_buffer #(
    .buff_size            (16),
    .buffer_reset_value   (5'h10)
) scrolling_buffer_inst (
    .clk          (clk),
    .rst          (rst),
    .buffer_clear (buffer_clear),
    .buffer_write (buffer_write),
    .buffer_data  (buffer_data),
    .next_char    (next_char),
    .hex_char     (hex_char),
    .ptr_read_out (ptr_read_out)
);
typedef enum {IDLE, NEW_WORD} top_state;
top_state state, nstate;

always_ff @ (posedge clk) begin: seq_logic
    new_data_i <= 2'b0;

    if (rst) begin 
        buffer_write <= 1'b0;
        buffer_clear <= 1'b0;
        on_off       <= 1'b0;
        buffer_data  <= 5'b0;
        state        <= IDLE;
        new_data_i   <= 2'b0;
        ctrl_word    <= 32'b0;
        data_feedback <= '{default: 32'b0};
    end else begin 
        case (state)
            IDLE: begin
                state <= IDLE;
                if (ctrl_word != data[0]) begin
                    buffer_write <= data[0][24];
                    buffer_data <= data[0][20:16];
                    buffer_clear <= data[0][8];
                    on_off <= data[0][0];
                    state <= NEW_WORD;
                end 
            end
            NEW_WORD: begin
                data_feedback <= data;
                data_feedback[0][24] <= 1'b0;   // buffer_write bit
                data_feedback[0][8]  <= 1'b0;   // buffer_clear bit
                data_feedback[0][0]  <= 1'b0;   // on_off bit
                buffer_write <= 1'b0;     // clear bit 24
                buffer_clear <= 1'b0;     // clear bit 8
                on_off       <= 1'b0;     // clear bit 0
                // buffer_data stays unchanged

                new_data_i <= 2'b1;
                state <= IDLE;
                // data[0][20:16] left unchanged (buffer_data)
            end
        endcase
        ctrl_word = data[0];
    end
end

/*
 buffer_write <= data[0][24];
                    buffer_data <= data[0][20:16];
                    buffer_clear <= data[0][8];
                    on_off <= data[0][0];

*/
endmodule