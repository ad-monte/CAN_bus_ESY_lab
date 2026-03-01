module scrolling_timer (
  
    input logic clk,
    input logic rst,
    input logic cnt_start,
    output logic cnt_done,
    input logic [31:0] cnt_value
);

    logic [31:0] current_count, new_count;

    typedef enum { IDLE, COUNTING } timerstates;

    timerstates currentState, newState;

	always_ff @(posedge clk) begin: seq
        if (rst) begin
            //timer_overflow <= 0;
            currentState <= IDLE;
            current_count <= 0;

        end else begin
            /*if (cnt == 0) begin
                timer_overflow <= 1;
                cnt <= timer_start;
            end else begin
                timer_overflow <= 0;
                cnt <= cnt-1;
            end*/
            currentState <= newState;
            current_count <= new_count;
        end
    end

    // always @ (cnt_start, currentState, current_count) begin: combinational
    always_comb begin: combinational

        new_count = cnt_value;
    case (currentState)

    IDLE: begin

        cnt_done = 0;
        
        if (cnt_start) begin            
            newState = COUNTING;            
        end else begin
            newState = IDLE;
            
        end
    end

    COUNTING: begin
        if (current_count>0) begin
            new_count = current_count - 1;
            newState = COUNTING;
            cnt_done = 0;
        end else begin 
            newState = IDLE;
            cnt_done = 1;
        end
           
    
    end
   
    endcase

    end


endmodule