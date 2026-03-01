.global _main

_main:
    li s0, 0x000F0000   # LED base address
    li s1, 0x000F0010   # button base addr
    li s2, 0x000F0100   # CAN base address (control Register)
    li s6, 0x000F0020   # 7SD base address
    
    # s9 = flag when CAN message received (set by ISR)

    # Initial LED pattern - startup
    li t1, 0x00000001
    sw t1, 0(s0)

    j _init_can

can_ready:
    li t1, 0x0000000F   # All 4 LEDs on = CAN ready
    sw t1, 0(s0)
    j _init_7sd

_7sd_ready:
    li t1, 0x000000AA   # Pattern to show 7SD ready
    sw t1, 0(s0)
    j loop

loop:
    # Just wait for button press or CAN RX
    beqz s9, loop
    
    # Message received! Show on LEDs and 7SD
    li t1, 0x000000FF   # All LEDs on = MESSAGE RECEIVED!
    sw t1, 0(s0)
    
    # Show "C" on 7-segment (0x43 = 'C')
    li t5, 0x010C0000   # buffer_write bit + 'C' character
    sw t5, 0(s6)
    
    li s9, 0            # Clear flag
    j loop


.global _init_can
_init_can:
    # Disable CAN interrupt in MIE during setup
    li t1, 0x00 << 16
    csrw mie, t1

    # Enter reset mode
    li t1, 0x1
    sb t1, 0(s2)        # Control Register offset 0
    
_wait_reset:
    lb t2, 0(s2)
    andi t3, t2, 1
    beqz t3, _wait_reset

    # *** BASICCAN MODE CONFIGURATION ***
    # Clock Divider Register (offset 31) - BasicCAN mode
    # Bit 7: CANMode = 0 (BasicCAN mode)
    # Bit 3: CBP (bypass) = 0
    # Bit 2-0: Clock divider = 0 (divide by 2)
    li t1, 0x00         # BasicCAN mode, normal clock
    sb t1, 31(s2)       # CDR at offset 31

    # Acceptance Code Register (offset 4) - BasicCAN
    li t1, 0x00
    sb t1, 4(s2)        # Accept all

    # Acceptance Mask Register (offset 5) - BasicCAN  
    li t1, 0xFF         # All bits don't care
    sb t1, 5(s2)

    # *** BUS TIMING FOR 100MHz CLOCK @ 500kbps ***
    # BTR0 at offset 6
    li t1, 0x09         # BRP = 9 (SJW=0 for BasicCAN)
    sb t1, 6(s2)        # BTR0
    
    # BTR1 at offset 7
    li t1, 0x15         # TSEG2=2, TSEG1=6, SAM=0
    sb t1, 7(s2)        # BTR1

    # Output Control Register (offset 8)
    li t1, 0x1A         # Normal output mode for BasicCAN
    sb t1, 8(s2)        # OCR

    # Exit reset mode
    li t1, 0x0
    sb t1, 0(s2)        # Control Register

_wait_normal:
    lb t2, 0(s2)
    andi t3, t2, 1
    bnez t3, _wait_normal

    # Small delay for stabilization
    li t2, 10000
_delay_loop:
    addi t2, t2, -1
    bnez t2, _delay_loop

    # Enable ONLY receive interrupt
    # Control Register: bit 1 = RIE (Receive Interrupt Enable)
    li t1, 0x02         # RIE = 1
    sb t1, 0(s2)        # Control Register

    # Enable CAN IRQ in MIE
    li t1, 0x0F << 16
    csrw mie, t1

    j can_ready


.global _init_7sd
_init_7sd:
    li t1, 0x01DC4000
    sw t1, 4(s6)        # Counter value
    
    li t1, 0x00000001   # Enable display
    sw t1, 0(s6)
    
    # Show initial "0" on display
    li t1, 0x01300000   # '0' character
    sw t1, 0(s6)
    
    j _7sd_ready


# ====================================================================
# BUTTON ISRs - Press any button to send a "PING" message
# ====================================================================

.global _btn0_isr
_btn0_isr:
    # Send a simple PING message using BasicCAN
    
    # Wait for TX buffer to be available
_poll_tx0:
    lb t1, 2(s2)        # Read Status Register (offset 2)
    andi t1, t1, 0x04   # Check TBS bit (Transmit Buffer Status)
    beqz t1, _poll_tx0  # Wait until buffer free

    # Show we're transmitting
    li t1, 0x00000011
    sw t1, 0(s0)

    # *** BASICCAN TX BUFFER LAYOUT (offsets 10-19) ***
    # Offset 10: ID byte 0 (bits 10-3 of 11-bit ID)
    # Offset 11: RTR + ID bits 2-0 + DLC
    # Offset 12-19: Data bytes 0-7

    # Set ID = 0x123 (arbitrary test ID)
    # ID[10:3] = 0x24 (0x123 >> 3)
    li t1, 0x24
    sb t1, 10(s2)       # ID byte 0

    # RTR(bit 7) + ID[2:0](bits 6:4) + DLC[3:0](bits 3:0)
    # RTR = 0 (data frame)
    # ID[2:0] = 3 (lower 3 bits of 0x123)
    # DLC = 1 (1 data byte)
    # = 0x31
    li t1, 0x31
    sb t1, 11(s2)       # RTR + ID + DLC

    # Data byte 0 = 'A' (0x41)
    li t1, 0x0A
    sb t1, 12(s2)       # Data byte 0

    # Send it! Write to Command Register (offset 1)
    # Bit 0 = TR (Transmission Request)
    li t1, 0x01
    sb t1, 1(s2)        # Command Register

    # Show '1' on 7-segment to indicate button 0 pressed
    li t5, 0x01010000   # '1'
    sw t5, 0(s6)


     lw s7, 0(s1) #read lower 8 switches
    and s7, s7, s3 #mask to get only the lower five switches


    # Wait a bit to see the LED pattern
    li t2, 50000
_btn0_delay:
    addi t2, t2, -1
    bnez t2, _btn0_delay

    # Return to ready pattern
    li t1, 0x0000000F
    sw t1, 0(s0)

    mret


.global _btn1_isr
_btn1_isr:
    # Send different message with 'B'
    
_poll_tx1:
    lb t1, 2(s2)
    andi t1, t1, 0x04
    beqz t1, _poll_tx1

    li t1, 0x00000022
    sw t1, 0(s0)

    li t1, 0x24
    sb t1, 10(s2)
    li t1, 0x31
    sb t1, 11(s2)
    
    li t1, 0x0B         # 'B'
    sb t1, 12(s2)

    li t1, 0x01
    sb t1, 1(s2)

    li t5, 0x01020000   # '2'
    sw t5, 0(s6)
    lw s7, 0(s1) #read lower 8 switches
    and s7, s7, s3 #mask to get only the lower five switches
    li t2, 50000
_btn1_delay:
    addi t2, t2, -1
    bnez t2, _btn1_delay

    li t1, 0x0000000F
    sw t1, 0(s0)

    mret


.global _btn2_isr
_btn2_isr:
    # Send message with 'C'
    
_poll_tx2:
    lb t1, 2(s2)
    andi t1, t1, 0x04
    beqz t1, _poll_tx2

    li t1, 0x00000044
    sw t1, 0(s0)

    li t1, 0x24
    sb t1, 10(s2)
    li t1, 0x31
    sb t1, 11(s2)
    
    li t1, 0x0C         # 'C'
    sb t1, 12(s2)

    li t1, 0x01
    sb t1, 1(s2)

    li t5, 0x01030000   # '3'
    sw t5, 0(s6)
    
    lw s7, 0(s1) #read lower 8 switches
    and s7, s7, s3 #mask to get only the lower five switches
    li t2, 50000
_btn2_delay:
    addi t2, t2, -1
    bnez t2, _btn2_delay

    li t1, 0x0000000F
    sw t1, 0(s0)

    mret


.global _btn3_isr
_btn3_isr:
    # Reserved for future use
    li t1, 0x000000BB
    sw t1, 0(s0)
    mret


.global _btn4_isr
_btn4_isr:
    # Reset display
    li t5, 0x01300000   # '0'
    sw t5, 0(s6)
    li t1, 0x0000000F
    sw t1, 0(s0)
    mret


# ====================================================================
# CAN INTERRUPT - Receive handler (BasicCAN)
# ====================================================================

.global _can0_isr
_can0_isr:
    # Read interrupt register (offset 3)
    lbu t1, 3(s2)       # Interrupt Register
    
    # In BasicCAN, bit 0 = RI (Receive Interrupt)
    andi t2, t1, 0x01
    beqz t2, _can_exit  # Not RX interrupt, exit

_can_rx:
    # Message received!
    # BasicCAN RX Buffer layout (offsets 20-29):
    # Offset 20: ID byte 0
    # Offset 21: RTR + ID bits + DLC
    # Offset 22-29: Data bytes 0-7
    
    # Read the first data byte
    lbu t3, 22(s2)      # Data byte 0 at offset 22
    
    # Set flag for main loop
    li s9, 1
    
    # Show the received character on LEDs
    andi t3, t3, 0xFF
    sw t3, 0(s0)
    
    # Release the receive buffer
    # Command Register (offset 1), bit 2 = RRB
    li t4, 0x04         # RRB bit
    sb t4, 1(s2)        # Command Register

_can_exit:
    mret