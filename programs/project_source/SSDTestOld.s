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
    #s5 holds value read from switches
    li s6, 0x000F0020   # 7SD base address

    j _init_can

    can_ready:

    j _init_7sd
    _7sd_ready:

        j loop
    loop:
        j loop


.global init_can
_init_can:
   #disable CAN interrupt source in the host controller
    li t1, 0x00010000 #position for CAN interrupt bit 
    not t1, t1
    csrr t2, mie # 0x304 is mie becuase it was not accepting
    and t1, t1, t2
    csrw mie, t1

_set_reset:     #enter reset mode/request
    lb t2, 0(s2) #value of Control Register
    ori t2, t2, 1   
    sb t2, 0(s2)    #set to reset mode
    lb t2, 0(s2)
    andi t3, t2, 1 #and content of the register with 1
    beqz t3, _set_reset
    
    #configuration of acceptance filter
    li t1, 0xFF
    sb t1, 4(s2) # All bits are irrelevant, so we don't care about the value of the acceptance code (byte 4)
    sb t1, 5(s2) #Accepance mask is fifth adress from CAN - in bytes.
        
    #bus timing registers
    li t1, 0x4
    sb t1, 6(s2)
    li t1, 0x7
    sb t1, 7(s2)

    #output control register
    li t1, 0x2
    sb t1, 8(s2)

    #interrupt mode register
    #¿Why are we writing the interrupt register?
    li t1, 0x0
    sb t1, 3(s2)
 
_unset_reset:
    li t1, 0x1
    not t1, t1
    lb t2, 0(s2) #value of Control Register
    and t2, t2, t1   
    li t1, 0x6      #to avtivate rx and tx interrupt
    or t2, t2, t1  
    sb t1, 0(s2)    #set to normal mode
    lb t2, 0(s2)
    andi t3, t2, 1 #and content of the register with 1
    bnez t3, _unset_reset
    
    #enable CAN IRQ
    li t1, 0x00010000 #position for CAN interrupt bit 
    csrr t2, mie # 0x304 is mie becuase it was not accepting
    or t1, t1, t2
    csrw mie, t1

    j can_ready

.global _init_7sd

_init_7sd:
    li t1, 0x00001FC #cnt_value
    sw t1, 4(s6) #cnt_value (The same relation between simulation and synthesis values
    # li s5, 0x01DC4000 #cnt_value (The same value for wait : 01FC000 * 5 = 09EC000) previous value 3FF
    li t1, 0x00000001 # Turn on the display
    sw t1, 0(s6)
    j _7sd_ready

.global _btn0_isr
_btn0_isr:    #Send data byte ISR
    
    #Read switches
    lb s7, 0(s1) #read lower 8 switches
    and s7, s7, s3 #mask to get only the lower five switches

    # slli s5, s5, 16
    # li t4, 0x01000000
    # or s5, s5, t4
    
    #li s5, 0x15 #test value to global varible of read switches to write on tx interrupt

    #Transmit
    li s5, 0x1#identifier
    sb s5, 10(s2)
    li s5, 0x2#set ID, RTR bit and Data Length
    sb s5, 11(s2)

    li s5, 0
    sb s5, 12(s2) #frame type
    
    sb s7, 13(s2) #data 

    lb t2, 1(s2) #value of Command Register
    li t3, 0x2
    or t2, t2, t3   
    sb t2, 1(s2)    #transmission request

    mret
    
.global _btn1_isr
_btn1_isr:    

    #Read switches
    lb s5, 0(s1) #read lower 8 switches
    
    #Transmit
    
    li s5, 0x1#identifier
    sb s5, 10(s2)
    li s5, 0x1#set ID, RTR bit and Data Length
    sb s5, 11(s2)
    sb s5, 12(s2) #frame type   


    lb t2, 1(s2) #value of Command Register
    li t3, 0x2
    or t2, t2, t3   
    sb t2, 1(s2)    #transmission request

    mret

.global _btn2_isr
_btn2_isr:    
    li t1, 0x00000010  # LED value to turn on LED
    lw t2, 0(s1)
    sw t1, 0(s0)  # Turn on LED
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

    
    li t1, 0x000000CC  # LED value to turn on LED
    sw t1, 0(s0)  # Turn on LED



    lb t1, 3(s2) #read CAN interrupt to clear it
    
    and t1, t1, s3 #mask to get only the lower five interrupt bits
    # sw t0, 0(s0)  # Turn on LED

    li t2, 0x1
    beq t2, t1, _rx_can   #check if receive interrupt
    
    li t2, 0x2
    bne t2, t1, _finish_can  #check if not transmit interrupt to exit can
    
    _tx_can:
        bnez s5, _create_clear_wrd   #check frame type on tx
        #Execute frame zero instructions - data 
            li t5, 0x01000000 # buffer_write bit
            slli s7, s7, 16
            or t5, t5, s7 #combine
            j _write_7sd
 
    _rx_can:
        lb t5, 22(s2) #read rx data buffer - frame type

        _cont_can:
        sw t5, 0(s0)  # Turn on LED with received data    
        
        bnez t5, _create_clear_wrd
        #Execute frame zero instructions - data 
            li t5, 0x01000000 # buffer_write bit
            lb t6, 23(s2) # rx data buffer byte 1
            slli t6, t6, 16 # shit to position 16
            or t5, t5, t6 #combine
            j _write_7sd
        _create_clear_wrd:
            li t5, 0x00000100 # buffer clear bit
        #continue to write to 7sd
        
    _write_7sd:
        sw t5, 0(s6)  #Add character to 7SD
    sw t5, 0(s0)  # Turn on LED with received data    
    
    _finish_can:
    li t3, 0x4
    sb t3, 1(s2)    #release receive buffer


    mret



