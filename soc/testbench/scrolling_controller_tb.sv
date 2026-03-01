`timescale 1ns/1ps

module scrolling_controller_tb;

    // Clock and reset
    logic clk;
    logic rst;
    
    // Control inputs
    logic on_off;
    logic cnt_done;
    logic [4:0] hex_char;
    
    // Outputs
    logic cnt_start;
    logic next_char;
    logic [3:0] seg_data;
    logic seg_off;
    logic seg_shift;
    logic seg_write;
    logic seg_clear;
    
    // DUT instantiation
    scrolling_controller dut (
        .clk(clk),
        .rst(rst),
        .on_off(on_off),
        .cnt_start(cnt_start),
        .cnt_done(cnt_done),
        .next_char(next_char),
        .hex_char(hex_char),
        .seg_data(seg_data),
        .seg_off(seg_off),
        .seg_shift(seg_shift),
        .seg_write(seg_write),
        .seg_clear(seg_clear)
    );
    
    // Clock generation (100 MHz)
    initial begin
        clk = 0;
        forever #5 clk = ~clk;  // 10ns period
    end
    
    // Test stimulus
    initial begin
        // Initialize signals
        rst = 1;
        on_off = 1;  // Start in OFF state (active high turns it off)
        cnt_done = 0;
        hex_char = 5'b00001;  // Character '1'
        
        // Wait a few clocks
        repeat(3) @(posedge clk);
        rst = 0;
        
        $display("=== Test 1: Turn on scrolling (on_off=0) ===");
        repeat(2) @(posedge clk);
        on_off = 0;  // Enable scrolling
        hex_char = 5'b00101;  // Character '5'
        
        // Wait for transition to UPDATE state
        @(posedge clk);
        
        // Simulate counter done after some cycles
        repeat(5) @(posedge clk);
        $display("=== Test 2: Counter done, should go to WAIT ===");
        cnt_done = 1;
        hex_char = 5'b01010;  // Character 'A'
        
        @(posedge clk);
        cnt_done = 0;
        
        // Stay in WAIT state
        repeat(10) @(posedge clk);
        
        $display("=== Test 3: Counter done again, cycle to UPDATE ===");
        cnt_done = 1;
        hex_char = 5'b01111;  // Character 'F'
        
        @(posedge clk);
        cnt_done = 0;
        
        repeat(8) @(posedge clk);

        $display("=== Test 3.1: Counter done again, cycle to UPDATE ===");
        cnt_done = 1;
        hex_char = 5'b10111;  // Character 'h17'
        
        @(posedge clk);
        cnt_done = 0;
        
        repeat(3) @(posedge clk);
        
        $display("=== Test 4: Turn off scrolling (on_off=1) ===");
        on_off = 1;  // Turn off
        
        repeat(5) @(posedge clk);
        
        $display("=== Test 5: Try turning on again ===");
        on_off = 0;
        hex_char = 5'b10011;  // Character with seg_off bit set
        
        repeat(10) @(posedge clk);
        
        $display("Simulation completed successfully!");
        $finish;
    end
    
    // Monitor state changes and important signals
    initial begin
        $monitor("Time=%0t | State=%s | on_off=%b | cnt_done=%b | hex_char=%h | cnt_start=%b | next_char=%b | seg_shift=%b | seg_write=%b | seg_clear=%b | seg_data=%h | seg_off=%b", 
                 $time, dut.currentState.name(), on_off, cnt_done, hex_char, 
                 cnt_start, next_char, seg_shift, seg_write, seg_clear, seg_data, seg_off);
    end
    


endmodule