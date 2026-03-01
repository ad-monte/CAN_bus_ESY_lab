.global _main

_main:
    li s0, 0x000F0300               # CAN base address
    li s3, 0x000F0020               # 7SD base address
    li s4, 0x000F0010               # buttons and switches base address

    call init_can

    li s1, 0x00800000               # write scrolling frequency: synthesis
    #li s1, 0x0001100#0x00010000     # write scrolling frequency: simulation
    sw s1, 4(s3)

    li s1, 0x00000001               # turn scrolling display on
    sw s1, 0(s3)

    li s1, 0
    sw s1, 0(s3)

halt:
    j halt

####################################################################
###################### normal routines #############################
####################################################################

init_can:

    # disable host interrupts
    li t1, 0x00 << 16
    csrw mie, t1

# enter reset mode
reset_mode:
    lb s1, 0(s0)            # load ModeControlReg
    li s2, 0x01
    and s1, s1, s2          # ModeControlReg & RM_RR_Bit
    bnez s1, end_reset_mode # while((ModeControlReg & RM_RR_Bit ) == ClrByte)

    lb s1, 0(s0)
    li s2, 0x01
    or s1, s1, s2
    sb s1, 0(s0)            # ModeControlReg = ModeControlReg | RM_RR_Bit;

    j reset_mode
end_reset_mode:

    # set clock divider register (not necessary actually)
    li s1, 0x00
    sb s1, 31(s0)

    # disable interrupts in IR
    li s1, 0
    sb s1, 3(s0)

    # set Acceptance Code register
    li s1, 0x00
    sb s1, 4(s0)            # load ClrByte to Acceptance Code register

    # set Acceptance Mask register
    li s1, 0xFF
    sb s1, 5(s0)            # load Dont Care to Acceptance Mask register

    # set bus timing register
    # BusTiming0Reg = SJW_MB_24 | Presc_MB_24;
    li s1, 0x04
    sb s1, 6(s0)

    # set bus timing register
    # BusTiming1Reg = TSEG2_MB_24 | TSEG1_MB_24;
    li s1, 0x07
    sb s1, 7(s0)

    # set output control register
    # OutControlReg = Tx1Float | Tx0PshPull | NormalMode;
    li s1, 0x02             # Tx1Float | Tx0PshPull | NormalMode
    sb s1, 8(s0)

    # leave reset mode
clear_reset:
    li s2, 0x00
    sb s2, 0(s0)            # ModeControlReg = ClrByte;

    lb s1, 0(s0)            # load control register
    li s2, 0x01
    and s1, s1, s2          # ModeControlReg & RM_RR_Bit
    bnez s1, clear_reset    # while((ModeControlReg & RM_RR_Bit ) != ClrByte)

    # enable interrupts in CMR
    li s1, 2
    sb s1, 0(s0)

    # enable host interrupts
    li t1, 0xF << 16
    csrw mie, t1

    ret

wait:
    li t1, 0
    li t2, 0x0000050
    inc_i:
        addi t1, t1, 1
        ble t1, t2, inc_i
    ret

####################################################################
############################ ISRs ##################################
####################################################################

.global _can0_isr
_can0_isr:

    # check Receive Interrupt of IR
    lb s1, 3(s0)
    andi s1, s1, 0x01
    beqz s1, else_rx

    # read the receive buffers
    # 20-29
    lb s1, 20(s0)           # ID -- ignore
    lb s1, 21(s0)           # ID + RTR and DLC

    # here, we use the data length to decode the frame
    andi s1, s1, 0x0F
    li s2, 1                # data set clear frame DLC
    beq s1, s2, receive_clear_display
    li s2, 2                # data add frame DLC
    beq s1, s2, receive_add_character
    li s2, 3                # update frequency frame DLC
    beq s1, s2, receive_change_speed

receive_clear_display:

    # turn scrolling display off and clear buffer
    li s2, 0x00000101
    sw s2, 0(s3)

    # turn display on
    li s2, 0x00000001
    sw s2, 0(s3)

    li s2, 0
    sw s2, 0(s3)

    j end_decode_frame

receive_add_character:

    # read character data
    lb s2, 22(s0)           # ignore first byte
    lb s2, 23(s0)
    andi s2, s2, 0x0F

    # turn scrolling display off
    li s1, 0x00000001
    sw s1, 0(s3)

    # add value to display
    li s5, 0x01000000
    slli s2, s2, 16
    or s2, s2, s5
    sw s2, 0(s3)

    # turn scrolling display on
    li s1, 0x00000001
    sw s1, 0(s3)

    li s1, 0
    sw s1, 0(s3)

    j end_decode_frame

receive_change_speed:

    # read speed value
    lb s2, 22(s0)           # ignore first byte
    lh s2, 23(s0)           # reads offset 23 and 24

    slli s2, s2, 16
    sw s2, 4(s3)

    j end_decode_frame

end_decode_frame:

    # release the Receive Buffer
    li s1, 0x04
    sb s1, 1(s0)
else_rx:
    mret

.global _btn0_isr
_btn0_isr:

    lw s2, 0(s4)            # switches and buttons values
    li t1, 0x00010000
    and s5, s2, t1          # mask the first button
    bnez s5, add_character

    li t1, 0x20000
    and s5, s2, t1          # mask the second button
    bnez s5, clear_display

    li t1, 0x40000
    and s5, s2, t1          # mask the third button
    bnez s5, change_speed

    j end_button_press

# handle add character
add_character:

    # get character value from switches
    li t1, 0x0000000F
    and s2, s2, t1          # SW value

    # poll TBS bit
poll_tbs1:
    lb t1, 2(s0)
    andi t1, t1, 0x04           # mask TBS bit of SR
    beqz t1, poll_tbs1          # loop while TBS_Bit == 0

    # build frame
    li t1, 0x04                 # code ID = 000001
    sb t1, 10(s0)
    li t1, 0x02                 # group ID = 0, length = 2
    sb t1, 11(s0)
    li t1, 0x00                 # first data byte = 0
    sb t1, 12(s0)
    sb s2, 13(s0)               # second data byte = 0's + SW value

    # transmit frame
    li t1, 0x01
    sb t1, 1(s0)

    # turn scrolling display off
    li s1, 0x00000001
    sw s1, 0(s3)

    # add value to display
    li s5, 0x01000000
    slli s2, s2, 16
    or s2, s2, s5
    sw s2, 0(s3)

    # turn scrolling display on
    li s1, 0x00000001
    sw s1, 0(s3)

    li s1, 0
    sw s1, 0(s3)

    j end_button_press

# handle clear display
clear_display:

    # poll TBS bit
poll_tbs2:
    lb t1, 2(s0)
    andi t1, t1, 0x04           # mask TBS bit of SR
    beqz t1, poll_tbs2          # loop while TBS_Bit == 0

    # build frame
    li t1, 0x04                 # code ID = 000001
    sb t1, 10(s0)
    li t1, 0x01                 # group ID = 0, length = 1
    sb t1, 11(s0)
    li t1, 0x01                 # first data byte = 1
    sb t1, 12(s0)

    # transmit frame
    li t1, 0x01
    sb t1, 1(s0)

    # turn scrolling display off and clear buffer
    li s1, 0x00000101
    sw s1, 0(s3)

    # turn display on
    li s1, 0x00000001
    sw s1, 0(s3)

    li s1, 0
    sw s1, 0(s3)

    j end_button_press

# handle change speed
change_speed:

    # get speed value from switches
    li t1, 0xFFFF
    and s2, s2, t1

    # poll TBS bit
poll_tbs3:
    lb t1, 2(s0)
    andi t1, t1, 0x04           # mask TBS bit of SR
    beqz t1, poll_tbs3          # loop while TBS_Bit == 0

    # build frame
    li t1, 0x04                 # code ID = 000001
    sb t1, 10(s0)
    li t1, 0x03                 # group ID = 0, length = 3
    sb t1, 11(s0)
    li t1, 0x02                 # first data byte = 2
    sb t1, 12(s0)
    srli t1, s2, 8              # second data byte = SW value[16:8]
    sb t1, 13(s0)
    andi t1, s2, 0xFF           # third data byte = SW value[7:0] -- AND not necessary here
    sb t1, 14(s0)

    # transmit frame
    li t1, 0x01
    sb t1, 1(s0)

    # update speed
    slli s2, s2, 16
    sw s2, 4(s3)

    j end_button_press

end_button_press:

    mret

.global _btn1_isr
_btn1_isr:    
    li t1, 0x000000FF  # LED value to turn on LED
    lw t2, 0(s1)
    sw t1, 0(s0)  # Turn on LED
    mret

.global _btn2_isr
_btn2_isr:    
    li t1, 0x000000FF  # LED value to turn on LED
    lw t2, 0(s1)
    sw t1, 0(s0)  # Turn on LED
    mret

.global _btn3_isr
_btn3_isr:    
    li t1, 0x000000FF  # LED value to turn on LED
    lw t2, 0(s1)
    sw t1, 0(s0)  # Turn on LED
    mret