module simple_timer # (
    logic [31:0] timer_start = 32'h00000FF0
)(
    input logic clk,
    input logic rst,
    output logic timer_overflow
);

    logic [31:0] cnt = timer_start;

	always_ff @(posedge clk) begin: timer
        if (rst) begin
            timer_overflow <= 0;
        end else begin
            if (cnt == 0) begin
                timer_overflow <= 1;
                cnt <= timer_start;
            end else begin
                timer_overflow <= 0;
                cnt <= cnt-1;
            end
        end
    end
endmodule