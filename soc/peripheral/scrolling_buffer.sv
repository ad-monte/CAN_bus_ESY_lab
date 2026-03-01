module scrolling_buffer #(
	parameter int unsigned buff_size = 32'h00000004, //= CFG_BADR_SW,
	parameter logic [buff_size - 1 : 0][4:0] buffer_reset_value  = 5'h10,
    parameter int unsigned min_wraparound_value = 7
)(
    input logic clk,
    input logic rst,
    input logic buffer_clear,
    input logic buffer_write,
    input logic [4:0] buffer_data,
    input logic next_char,
    output logic [4:0] hex_char,
    output logic [31:0] ptr_read_out,
    output logic [31:0] ptr_write_out
);


    typedef enum { IDLE, ACCESS} bufferstates;

    bufferstates rd_cstate, rd_nstate;//states for read
    bufferstates wr_cstate, wr_nstate;//states for write

    localparam int ptr_width = $clog2(buff_size);
    logic [buff_size - 1 : 0][4:0] buffer, static_buffer;
    logic [ptr_width - 1 : 0] ptr_write, ptr_read, ptr_last, last_readable;
    logic [ptr_width - 1 : 0] nptr_write, nptr_read, nptr_last;
    logic [4:0] nout;

    logic full_buffer_flag, nfull_buffer_flag;

    assign static_buffer = {5'h0F, 5'h0E, 5'h0D, 5'h0C, 5'h0B, 5'h0A, 5'h09, 5'h08, 5'h07, 5'h06, 5'h05, 5'h04, 5'h03, 5'h02, 5'h01, 5'h00 }; //Example reset value;
    //Change behaviour so the ptr_read just checks the written part
    assign ptr_read_out = ptr_read;
    always_comb begin: ReadFSM
        nptr_read =  ptr_read;
        rd_nstate =  rd_cstate;
        hex_char = buffer[ptr_read];
        case (rd_cstate)
        
            IDLE: begin
                if (next_char) begin
                    rd_nstate =  ACCESS;
                end else begin
                    rd_nstate =  IDLE;
                end
            end

            ACCESS: begin
                if (ptr_read == last_readable) begin//Wrap around behavior for normal rea
                    nptr_read = 0;
                end else begin
                    nptr_read =  ptr_read + 1;
                end
                // nptr_read = ptr_read + 1;
                if (next_char) begin
                    rd_nstate =  ACCESS;
                end else begin
                    rd_nstate =  IDLE;
                end
            end
        endcase

    end

    // always_ff @(posedge clk) begin: ReadFSM//To correct initial out of phase behavior
    //     if (rst) begin
    //         //state variables reset
    //         rd_cstate <= IDLE;
    //         //pointers reset
    //         ptr_read <= 0;
    //         //should the buffer and output be reste here? or can their initial values be set somewhere else?
    //         // buffer<= '{default: buffer_reset_value};
    //         hex_char <= 5'h0F; //Example reset value;
    //     end else begin
    //         hex_char <= buffer[ptr_read];
    //         case (rd_cstate)
        
    //             IDLE: begin
    //                 if (next_char) begin
    //                     rd_cstate <=  ACCESS;
    //                 end else begin
    //                     rd_cstate <=  IDLE;
    //                 end
    //             end

    //             ACCESS: begin
    //                 if (ptr_read == last_readable) begin//Wrap around behavior for normal read
    //                     ptr_read <= 0;
    //                 end else begin
    //                     ptr_read <=  ptr_read + 1;
    //                 end
    //                 // nptr_read = ptr_read + 1;
    //                 if (next_char) begin
    //                     rd_cstate <=  ACCESS;
    //                 end else begin
    //                     rd_cstate <=  IDLE;
    //                 end
    //             end    
    //         endcase
    //     end
    // end


    // always @(wr_cstate, buffer_write, ptr_write ) begin: WriteFSM//Explicity sensitivity list leads to desired behavior
    always_comb begin: WriteFSM
    //always_ff @(posedge clk) begin: WriteFSM
        wr_nstate =  wr_cstate;
        nptr_write =  ptr_write;
        nptr_last =  ptr_last;
        nfull_buffer_flag = full_buffer_flag;
        nout = buffer[ptr_write];
        case (wr_cstate)
        
            IDLE: begin
                if (buffer_write) begin
                    wr_nstate =  ACCESS;
                end else begin
                    wr_nstate =  IDLE;
                end
            end

            ACCESS: begin
                // buffer[ptr_write] =  buffer_data;
                nout = buffer_data;
                nptr_write =  ptr_write + 1;
                if (!full_buffer_flag && ptr_write == buff_size -1) begin
                    nptr_last =  buff_size -1;
                    nfull_buffer_flag = 1;
                end else begin
                    nptr_last =  ptr_write;
                end
               if (buffer_write) begin //buffer_write
                   wr_nstate =  ACCESS;
               end else begin
                    wr_nstate =  IDLE;
               end
            end
        endcase

    end

	always_ff @(posedge clk) begin: seq
        if (rst || buffer_clear) begin
            //state variables reset
            rd_cstate <= IDLE;
            wr_cstate <= IDLE;
            //pointers reset
            ptr_last <=-1;
            ptr_read <= 0;
            ptr_write <= 0;
            //should the buffer and output be reste here? or can their initial values be set somewhere else?
            // buffer<= '{default: buffer_reset_value};
            buffer <= '{default: buffer_reset_value}; //Example reset value;
            //Removed because there was two drivers for hex_char with this one.
            //Now it is only combinational output.
            // hex_char<='0;
            full_buffer_flag <= 0;
            last_readable <= 0;
        end else begin
            rd_cstate <= rd_nstate;
            wr_cstate <= wr_nstate;
            ptr_write <= nptr_write;
            ptr_last <= nptr_last;
            ptr_read <= nptr_read;
            buffer[ptr_write] <= nout;
            if(nptr_last >= min_wraparound_value) begin
                last_readable <= nptr_last;
            end else begin
                last_readable <= min_wraparound_value;
            end
        end
    end

endmodule