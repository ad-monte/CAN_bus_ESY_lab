.global _main

_main:

    li s0, 0x000F0000   # LED base address
    li s1, 0x000F0010   # button base addr
    #Add LED values here
    li s2, 0x00000033  # LED value to turn on LED
    sw s2, 0(s0)  # Turn on LED

    li s2, 0x000F0100 #CAN base address (control Register)
    li s3, 0x1F #mask to get only the lower five switches
    li s4, 0xFF #lower byte mask for switches speed
    #s5 holds frame type
    li s6, 0x000F0020   # 7SD base address
    #s7 holds value form switches for char
    #s8 holds value form switches for speed
    li s9, 0x00  #s9 has  flag form  can

    j _init_can

    can_ready:
    li t1, 0xF
    sw t1, 0(s0)  # Turn on LED with received data 
    
    j _init_7sd
    _7sd_ready:
    
#         #Transmit
#     li t1, 0x1#identifier
#     sb t1, 10(s2)
#     li t2, 0x2#set ID, RTR bit and Data Length
#     sb t2, 11(s2)

#     li s5, 0
#     sb s5, 12(s2) #frame type
    
#     sb t1, 13(s2) #data 

#     li t2, 0x1
#     sb t2, 1(s2)    #transmission request
    
#     li t1, 0x55
#     sw t1, 0(s0)  # Turn on LED with received data 

#     jal wait_3s

# _poll_tx_status:
#         lb t1, 2(s2)
#         sw t1, 0(s0)  # Turn on LED with received data 
#         li t2, 0x4
#         and t1, t1, t2
#     beqz t1, _poll_tx_status

    loop:     
        li t1, 0xFF
        sw t1, 0(s0)  # Turn on LED with 1  

        beqz s9, loop
        li t5, 0x010C0000 # buffer_write bit
        sw t5, 0(s6)  #Add character to 7SD
        li s9, 0  

        li t1, 0x1
        sw t1, 0(s0)  # Turn on LED with 1 

        j loop


.global _init_can
    
# init_can:
#     li s0, 0x000F0100               # CAN base address
#     li s3, 0x000F0020               # 7SD base address
#     li s4, 0x000F0010               # buttons and switches base address
#     # disable host interrupts
#     li t1, 0x00 << 16
#     csrw mie, t1

# # enter reset mode
# reset_mode:
#     lb s1, 0(s0)            # load ModeControlReg
#     li s2, 0x01
#     and s1, s1, s2          # ModeControlReg & RM_RR_Bit
#     bnez s1, end_reset_mode # while((ModeControlReg & RM_RR_Bit ) == ClrByte)

#     lb s1, 0(s0)
#     li s2, 0x01
#     or s1, s1, s2
#     sb s1, 0(s0)            # ModeControlReg = ModeControlReg | RM_RR_Bit;

#     j reset_mode
# end_reset_mode:

#     # set clock divider register (not necessary actually)
#     li s1, 0x00
#     sb s1, 31(s0)

#     # disable interrupts in IR
#     li s1, 0
#     sb s1, 3(s0)

#     # set Acceptance Code register
#     li s1, 0x00
#     sb s1, 4(s0)            # load ClrByte to Acceptance Code register

#     # set Acceptance Mask register
#     li s1, 0xFF
#     sb s1, 5(s0)            # load Dont Care to Acceptance Mask register

#     # set bus timing register
#     # BusTiming0Reg = SJW_MB_24 | Presc_MB_24;
#     li s1, 0x04
#     sb s1, 6(s0)

#     # set bus timing register
#     # BusTiming1Reg = TSEG2_MB_24 | TSEG1_MB_24;
#     li s1, 0x07
#     sb s1, 7(s0)

#     # set output control register
#     # OutControlReg = Tx1Float | Tx0PshPull | NormalMode;
#     li s1, 0x02             # Tx1Float | Tx0PshPull | NormalMode
#     sb s1, 8(s0)

#     # leave reset mode
# clear_reset:
#     li s2, 0x00
#     sb s2, 0(s0)            # ModeControlReg = ClrByte;

#     lb s1, 0(s0)            # load control register
#     li s2, 0x01
#     and s1, s1, s2          # ModeControlReg & RM_RR_Bit
#     bnez s1, clear_reset    # while((ModeControlReg & RM_RR_Bit ) != ClrByte)

#     # enable interrupts in CMR
#     li s1, 2
#     sb s1, 0(s0)

#     # enable host interrupts
#     li t1, 0xF << 16
#     csrw mie, t1

#     ret

_init_can:
   #disable CAN interrupt source in the host controller
    # li t1, 0x00010000 #position for CAN interrupt bit 
    # not t1, t1
    # csrr t2, mie # 0x304 is mie becuase it was not accepting
    # and t1, t1, t2
    # csrw mie, t1
    li t1, 0x00 << 16
    csrw mie, t1


_set_reset:     #enter reset mode/request
    li t1, 0x6
    sw t1, 0(s0)  # Turn on LED with received data 
    li t1, 0x1
    lb t2, 0(s2) #value of Control Register
    #ori t2, t2, 1   
    sb t2, 0(s2)    #set to reset mode
    lbu t2, 0(s2)
    andi t3, t2, 1 #and content of the register with 1
    beqz t3, _set_reset

    #################################
    lb t1, 0(s2) #  
    sw t1, 0(s0)  # Turn on LED with control reg data 
    jal ra, wait_3s
    ###############################################
    
    #configuration of acceptance filter
    li t1, 0x00
    sb t1, 4(s2) # All bits are irrelevant, so we don't care about the value of the acceptance code (byte 4)
    
    #################################
    lb t1, 4(s2) #  
    sw t1, 0(s0)  # Turn on LED with control reg data 
    jal ra, wait_3s
    ###############################################

    li t1, 0xFF
    sb t1, 5(s2) #Accepance mask is fifth adress from CAN - in bytes.

    #################################
    lb t1, 5(s2) #  
    sw t1, 0(s0)  # Turn on LED with control reg data 
    jal ra, wait_3s
    ###############################################
    
    #should print to led values firts and then 
    #jal ra, wait_3s

    #bus timing registers
    li t1, 0x16 #0x4 synthesis
    sb t1, 6(s2)
    li t1,  0x1C #0x7 synthesis
    sb t1, 7(s2)

    #output control register
    li t1, 0x2
    sb t1, 8(s2)

    #interrupt mode register
    #¿Why are we writing the interrupt register?
    li t1, 0x0
    sb t1, 3(s2)
 
_unset_reset:
    #li t1, 0x1
    # not t1, t1
    # lbu t2, 0(s2) #value of Control Register
    # and t2, t2, t1   
    li t1, 0x0      #to avtivate rx and tx interrupt
    #or t2, t2, t1  
    sb t1, 0(s2)    #set to normal mode
    lbu t2, 0(s2)
    andi t3, t2, 1 #and content of the register with 1
    bnez t3, _unset_reset

    li t1, 0x02       #to avtivate rx and tx interrupt
    sb t1, 0(s2) 

#################################
    lb t1, 0(s2) #  
    sw t1, 0(s0)  # Turn on LED with control reg data 
    jal ra, wait_3s
###############################################

    #enable CAN IRQ
    li t1, 0x000F0000 #position for CAN interrupt bit 
    # csrr t1, mie # 0x304 is mie becuase it was not accepting
    # or t1, t1, t2
    csrw mie, t1
#####################################3
    csrr t1, mie
    srli t1, t1, 16
    sw t1, 0(s0)  # Turn on LED with mie data 

    #should print to led values firts and then 
    jal ra, wait_3s
###############################################################


    j can_ready

.global _init_7sd

_init_7sd:
    li t1, 0x01DC4000 #0x00001FC #cnt_value 0x01DC4000
    sw t1, 4(s6) #cnt_value (The same relation between simulation and synthesis values
    # li s5, 0x01DC4000 #cnt_value (The same value for wait : 01FC000 * 5 = 09EC000) previous value 3FF
    li t1, 0x00000001 # Turn on the display
    sw t1, 0(s6)
    li t1, 0x01070000
    sw t1, 0(s6)  #Add character to 7SD
    j _7sd_ready

.global _btn0_isr
_btn0_isr:    #Send data byte ISR

    # _poll_tx_status0:
    #     lb t1, 2(s2)
    #     li t2, 0x4
    #     and t1, t1, t2
    # beqz t1, _poll_tx_status0

    # _transmitpls:    
    # li t2, 0x1
    # lb t3, 0(s2)
    # andi t3, t3, 1

    # li t1, 0x0E
    # sw t1, 0(s0)  # Turn on LED with status register 
    # bnez t3, _transmitpls

    
    li t1, 0x1
    sw t1, 0(s0)  # Turn on LED with received data    
    
    #Read switches
    lw s7, 0(s1) #read lower 8 switches
    and s7, s7, s3 #mask to get only the lower five switches

    #Transmit
    # li t1, 0x1#identifier
    # sb t1, 10(s2)
    # li t2, 0x2#set ID, RTR bit and Data Length
    # sb t2, 11(s2)

    # li s5, 0
    # sb s5, 12(s2) #frame type
    
    # sb s7, 13(s2) #data 

    # li t2, 0x1
    # sb t2, 1(s2)    #transmission request

    li t5, 0x01010000 # buffer_write bit
    sw t5, 0(s6)  #Add character to 7SD

    # lb t1, 2(s2)
    # sw t1, 0(s0)  # Turn on LED with status register  
    mret
    
.global _btn1_isr
_btn1_isr:    
    #  _poll_tx_status1:
    #     lb t1, 2(s2)
    #     li t2, 0x4
    #     and t1, t1, t2
    #     beqz t1, _poll_tx_status1

    li t1, 0x03
    sw t1, 0(s0)  # Turn on LED with received data    
    
    #Read switches
    lw s5, 0(s1) #read lower 8 switches
    
    # #Transmit    
    # li s5, 0x1#identifier
    # sb s5, 10(s2)
    # li s5, 0x1#set ID, RTR bit and Data Length
    # sb s5, 11(s2)
    # sb s5, 12(s2) #frame type  
    
    # li t2, 0x1
    # sb t2, 1(s2)    #transmission request

    li t5, 0x01020000 # buffer_write bit
    sw t5, 0(s6)  #Add character to 7SD

    lb t1, 2(s2)
    sw t1, 0(s0)  # Turn on LED with status register      
    mret

.global _btn2_isr
_btn2_isr:    
    
    # _poll_tx_status2:
    #     lb t1, 2(s2)
    #     li t2, 0x4
    #     and t1, t1, t2
    #     beqz t1, _poll_tx_status2
        
    li t1, 0x7
    sw t1, 0(s0)  # Turn on LED with received data    
    
    #Read switches
    lw s8, 0(s1) #read lower 16 switches and save in a global register

    # #Transmit
    # li s5, 0x1#identifier
    # sb s5, 10(s2)
    # li s5, 0x3 #set ID, RTR bit and Data Length
    # sb s5, 11(s2)

    # li s5, 0x2
    # sb s5, 12(s2) #frame type
    
    # sb s8, 14(s2) #data LSB of switches
    
    # srl t1, s8, 8 #shift to get higher byte
    # sb t1, 13(s2) #data 

    # li t2, 0x1  
    # sb t2, 1(s2)    #transmission request


    #simple send add character

    #Transmit
    li t1, 0x1#identifier
    sb t1, 10(s2)
    li t2, 0x2#set ID, RTR bit and Data Length
    sb t2, 11(s2)

    li s5, 0
    sb s5, 12(s2) #frame type
    
    sb s7, 13(s2) #data 

    li t2, 0x1
    sb t2, 1(s2)    #transmission request



    li t5, 0x01030000 # buffer_write bit
    sw t5, 0(s6)  #Add character to 7SD

    lb t1, 2(s2)
    sw t1, 0(s0)  # Turn on LED with status register  
    mret

.global _btn3_isr
_btn3_isr:    
    li t1, 0x000000BB  # LED value to turn on LED
    lw t2, 0(s1)
    sw t1, 0(s0)  # Turn on LED
    mret

.global _btn4_isr
_btn4_isr:    
    li t1, 0x000000FF  # LED value to turn on LED
    lw t2, 0(s1)
    sw t1, 0(s0)  # Turn on LED
    mret

    
.global _can0_isr
_can0_isr:

    li s9, 0x1 #flag can interrupt
    li t1, 0x000000CC  # LED value to turn on LED
    sw t1, 0(s0)  # Turn on LED



    lbu t1, 3(s2) #read CAN interrupt to clear it
    
    and t1, t1, s3 #mask to get only the lower five interrupt bits
    # sw t0, 0(s0)  # Turn on LED

    li t2, 0x1
    beq t2, t1, _rx_can   #check if receive interrupt
    
    li t2, 0x2
    bne t2, t1, _finish_can  #check if not transmit interrupt to exit can
    
    # _tx_can:#s5 - frame type
    #     bnez s5, _clear_or_speed_tx   #check frame type on tx
    #     #Execute frame zero instructions - data 
    #         li t5, 0x01000000 # buffer_write bit
    #         slli s7, s7, 16
    #         or t5, t5, s7 #combine
    #         j _write_7sd
    #     _clear_or_speed_tx:
    #         li t2, 0x1
    #         beq s5, t2, _create_clear_wrd
    #         # slli s8, s8, 16 #Don't use for simulation
    #         li t5, 0x0
    #         or t5, t5, s8
    #         j _write_7sd_wrd1
 
    _rx_can:
    #     lbu t5, 22(s2) #read rx data buffer - frame type

    #     sw t5, 0(s0)  # Turn on LED with received data    
        
    #     bnez t5, _clear_or_speed_rx
    #     #Execute frame zero instructions - data 
    #         li t5, 0x01000000 # buffer_write bit
    #         lbu t6, 23(s2) # rx data buffer byte 1
    #         slli t6, t6, 16 # shit to position 16
    #         or t5, t5, t6 #combine

    #         li t3, 0x4
    #         sb t3, 1(s2)    #release receive buffer

    #         j _write_7sd

    #     _clear_or_speed_rx:
    #         li t2, 0x1
    #         beq t5, t2, _create_clear_wrd_rx
    #         li t5, 0x0
    #         lbu t5, 23(s2)
    #         slli t5, t5, 8
    #         li t6, 0x0 
    #         lbu t6, 24(s2)
    #         or t5, t5, t6
    #         slli t5, t5, 16 #shift outside simulation

    #         li t3, 0x4
    #         sb t3, 1(s2)    #release receive buffer

    #         j _write_7sd_wrd1
    #     _create_clear_wrd:
    #         li t5, 0x00000100 # buffer clear bit
    #         #continue to write to 7sd
    #     j _write_7sd

    #     _create_clear_wrd_rx:

    #     li t5, 0x00000100 # buffer clear bit
    #     li t3, 0x4
    #     sb t3, 1(s2)    #release receive buffer        
    #     #continue to write to 7sd
    #     j _write_7sd

    # _write_7sd_wrd1:
    #     sw t5, 4(s6)
    #     j _finish_can
    # _write_7sd:
    #     sw t5, 0(s6)  #Add character to 7SD
    #     srli t5, t5, 16
    #     sw t5, 0(s0)  # Turn on LED with received data    
    
    # _finish_can:
    li t3, 0x4
    sb t3, 1(s2)    #release receive buffer

    _finish_can:

    mret

.global wait_3s
    wait_3s:
        li t0, 37500000      # Load counter value (Decimal: 37,500,000)
                            # Use 75,000,000 if your core runs at 100 MHz

    delay_loop:
        addi t0, t0, -1      # Decrement counter
        bnez t0, delay_loop  # If not zero, jump back
        ret                  # Return to caller


