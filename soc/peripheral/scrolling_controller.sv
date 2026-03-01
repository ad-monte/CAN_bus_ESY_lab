// module scrolling_controller(
// input logic clk,
// input logic rst,
// input logic on_off,
// output logic cnt_start,
// input logic cnt_done,
// output logic next_char,
// input logic [4:0] hex_char,
// output logic [3:0] seg_data,
// output logic seg_off,
// output logic seg_shift,
// output logic seg_write,
// output logic seg_clear
// );


// typedef enum {OFF, WAIT, UPDATE} controller_state;

// controller_state currentState, nextState;

// logic next_seg_off, next_seg_shift, next_seg_write, next_seg_clear, future_next_char, next_cnt_start; //??? maybe not needed
// logic [3:0] next_seg_data;
// // assign next_char = future_next_char;//Cambio acá
// always_ff @ (posedge clk) begin: seq_logic

//     if (rst) begin 
//     currentState <= OFF;
//     seg_clear <= 1; 
//     next_char <= 0;
//     cnt_start <= 0;
//     seg_off <= 0;
//     seg_shift <= 0;
//     seg_write <= 0;

//     seg_data <= 0; ///off data
    
//     /*next_char <= future_next_char;
//     cnt_start <= next_cnt_start;
    
//     seg_data <= next_seg_data;*/
    
    
//     end else begin 
    
//     currentState <= nextState;

//     seg_off <= next_seg_off;
//     seg_shift <= next_seg_shift;
//     seg_write <= next_seg_write;
//     seg_clear <= next_seg_clear; 
//     // next_char <= future_next_char;
//     //Removed flip flop behavior because it seemed to be turning on one cycle late, which resulted in
//     //hex_char from the buffer taking one more cycle to arrive here

//     cnt_start <= next_cnt_start;
    
//     seg_data <= next_seg_data;

//     //should i put all the outputs as regs so they respond to the clock? ---maybe not bc on_off, buffer_write and buffer_clear will output to registers in  scrolling_top

//     end
// end

// always_comb begin: comb_logic
//     future_next_char = 0;
//     case (currentState)
//         OFF: begin            

//             if (on_off) begin
//                 nextState = UPDATE;
//                 next_cnt_start = 1;
//                 future_next_char = 1; 
//                 next_seg_shift = 1;
//                 next_seg_write = 1; 
//                 //This was reading from hex_char right away
//                 //And that was causing a problem because hex_char is not valid yet
//                 //So I changed it to read from the previous seg_data and seg_off
//                 next_seg_data = seg_data;//hex_char[3:0]; //Cambio acá
//                 next_seg_off = seg_off;//hex_char [4];

//                 next_seg_clear = 0;                

//             end else begin 
//                 nextState = OFF;
//                 next_cnt_start = 0;  
//                 future_next_char = 0; 
//                 next_seg_shift = 0;
//                 next_seg_write = 0; 

//                 next_seg_clear = 0;  

//                 next_seg_off = seg_off;  
//                 next_seg_data = seg_data;
//                 //seg_data = hex_char[3:0]; what to do with this don't cares?
//                 //next_seg_off = hex_char [4];

//             end        

//         end

//         UPDATE: begin

//             next_seg_data = hex_char[3:0];
//             next_seg_off = hex_char [4]; //bc they are dont care in transition to off....

//             if (on_off)begin
//                 nextState = OFF;
//                 next_seg_clear = 1;
//                 next_cnt_start = 0;
//                 future_next_char = 0;
//                 //rest are dc 

//                 next_seg_shift = 0; //dc
//                 next_seg_write = 0; //dc

//                 next_seg_data = seg_data;//dc
//                 next_seg_off = seg_off;//dc


//             end else begin 
//                 nextState = WAIT;
//                 next_seg_clear = 0;
//                 next_cnt_start = 0;
//                 future_next_char = 0;
//                 // seg_data = hex_char[3:0];
//                 // next_seg_off = hex_char [4];

//                 next_seg_data = hex_char[3:0];
//                 next_seg_off = hex_char [4];

//                 next_seg_shift = 1;
//                 next_seg_write = 1;

//                 //rest? dc
//             end            
//         end

//         WAIT: begin

//             next_seg_data = seg_data;
//             next_seg_off = seg_off; //bc they are dc in all of the transitions but in reality they shouldn't change

//             if (on_off)begin
//                 nextState = OFF;
//                 next_seg_clear = 1;
//                 next_cnt_start = 0;
//                 future_next_char = 0;
//                 //rest is dc
//                 next_seg_shift = 0; //dc
//                 next_seg_write = 0; //dc

//             end else if (cnt_done ) begin 
//                 nextState = UPDATE;
//                 next_seg_shift = 0;
//                 next_seg_write = 0;
//                 next_seg_clear = 0;
//                 next_cnt_start = 1;
//                 future_next_char = 1;                

//             end else if (!cnt_done) begin                 
//                 nextState = WAIT;
//                 next_seg_shift = 0;
//                 next_seg_write = 0;
//                 next_seg_clear = 0;
//                 next_cnt_start = 0;
//                 future_next_char = 0;

//             end
//         end
//     endcase


// end





// endmodule








module scrolling_controller(
input logic clk,
input logic rst,
input logic on_off,
output logic cnt_start,
input logic cnt_done,
output logic next_char,
input logic [4:0] hex_char,
output logic [3:0] seg_data,
output logic seg_off,
output logic seg_shift,
output logic seg_write,
output logic seg_clear
);


typedef enum {OFF, WAIT, UPDATE} controller_state;

controller_state currentState, nextState;

logic next_seg_off, next_seg_shift, next_seg_write, next_seg_clear, future_next_char, next_cnt_start; //??? maybe not needed
logic [3:0] next_seg_data;
assign next_char = future_next_char;//Cambio acá
always_ff @ (posedge clk) begin: seq_logic

    if (rst) begin 
        currentState <= OFF;
        seg_clear <= 1; 
        next_char <= 0;
        cnt_start <= 0;
        seg_off <= 0;
        seg_shift <= 0;
        seg_write <= 0;

        seg_data <= 0; ///off data
        
        /*next_char <= future_next_char;
        cnt_start <= next_cnt_start;
        
        seg_data <= next_seg_data;*/
        
    
    end else begin 

    case (currentState)
    OFF: begin            

        if (on_off) begin
            currentState <= UPDATE;
            cnt_start <= 1;
            next_char <= 1; 
            seg_shift <= 1;
            seg_write <= 1; 
            //This was reading from hex_char right away
            //And that was causing a problem because hex_char is not valid yet
            //So I changed it to read from the previous seg_data and seg_off
            seg_data <= seg_data;//hex_char[3:0]; //Cambio acá
            seg_off <= seg_off;//hex_char [4];

            seg_clear <= 0;                

        end else begin 
            currentState <= OFF;
            cnt_start <= 0;  
            next_char <= 0; 
            seg_shift <= 0;
            seg_write <= 0; 

            seg_clear <= 0;  

            seg_off <= seg_off;  
            seg_data <= seg_data;
            //seg_data <= hex_char[3:0]; what to do with this don't cares?
            //next_seg_off <= hex_char [4];

        end        

    end

    UPDATE: begin

        seg_data <= hex_char[3:0];
        seg_off <= hex_char [4]; //bc they are dont care in transition to off....

        if (on_off)begin
            currentState <= OFF;
            seg_clear <= 1;
            cnt_start <= 0;
            next_char <= 0;
            //rest are dc 

            seg_shift <= 0; //dc
            seg_write <= 0; //dc

            seg_data <= seg_data;//dc
            seg_off <= seg_off;//dc


        end else begin 
            currentState <= WAIT;
            seg_clear <= 0;
            cnt_start <= 0;
            next_char <= 0;
            // seg_data <= hex_char[3:0];
            // next_seg_off <= hex_char [4];

            seg_data <= hex_char[3:0];
            seg_off <= hex_char [4];

            seg_shift <= 1;
            seg_write <= 1;

            

            //rest? dc
        end            
    end

    WAIT: begin

        seg_data <= seg_data;
        seg_off <= seg_off; //bc they are dc in all of the transitions but in reality they shouldn't change

        if (on_off)begin
            currentState <= OFF;
            seg_clear <= 1;
            cnt_start <= 0;
            next_char <= 0;
            //rest is dc
            seg_shift <= 0; //dc
            seg_write <= 0; //dc

        end else if (cnt_done ) begin 
            currentState <= UPDATE;
            seg_shift <= 0;
            seg_write <= 0;
            seg_clear <= 0;
            cnt_start <= 1;
            next_char <= 1;                

        end else if (!cnt_done) begin                 
            currentState <= WAIT;
            seg_shift <= 0;
            seg_write <= 0;
            seg_clear <= 0;
            cnt_start <= 0;
            next_char <= 0;

        end
    end
    endcase





    end
end



endmodule