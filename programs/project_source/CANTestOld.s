.global _main

_main:
    li s0, 0x000F0000   # LED base address
    li s1, 0x000F0010   # button base addr
    #Add LED values here
    li s2, 0x00000033  # LED value to turn on LED
    sw s2, 0(s0)  # Turn on LED

    li s3, 0x000F0100 #CAN base address (control Register)
    lb s4, 0(s3) #value of Control Register
    li s5, 1

    j _init_can
    can_ready:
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
    lb t2, 0(s3) #value of Control Register
    ori t2, t2, 1   
    sb t2, 0(s3)    #set to reset mode
    lb t2, 0(s3)
    andi t3, t2, 1 #and content of the register with 1
    beqz t3, _set_reset
    
    #configuration of acceptance filter
    li t1, 0xFF
    sb t1, 4(s3) # All bits are irrelevant, so we don't care about the value of the acceptance code (byte 4)
    sb t1, 5(s3) #Accepance mask is fifth adress from CAN - in bytes.
        
    #bus timing registers
    li t1, 0x4
    sb t1, 6(s3)
    li t1, 0x7
    sb t1, 7(s3)

    #output control register
    li t1, 0x2
    sb t1, 8(s3)

    #interrupt mode register
    #¿Why are we writing the interrupt register?
    li t1, 0x0
    sb t1, 3(s3)

_unset_reset:
    li t1, 0x1
    not t1, t1
    lb t2, 0(s3) #value of Control Register
    and t2, t2, t1   
    li t1, 0x6      #to avtivate rx and tx interrupt
    or t2, t2, t1  
    sb t2, 0(s3)    #set to normal mode
    lb t2, 0(s3)
    andi t3, t2, 1 #and content of the register with 1
    bnez t3, _unset_reset
    
    #enable CAN IRQ
    li t1, 0x00010000 #position for CAN interrupt bit 
    csrr t2, mie # 0x304 is mie becuase it was not accepting
    or t1, t1, t2
    csrw mie, t1

    j can_ready

.global _btn0_isr
_btn0_isr:    
    li t1, 0x000000B1  # LED value to turn on LED
    lw t2, 0(s1)
    sw t1, 0(s0)  # Turn on LED

#Transmit
    li t1, 0xEF#fill data buffer
    sb t1, 12(s3)
    li t1, 0x1#identifier
    sb t1, 10(s3)
    li t1, 0x1#set ID, RTR bit and Data Length
    sb t1, 11(s3)

    lb t2, 1(s3) #value of Command Register
    li t3, 0x2
    or t2, t2, t3   
    sb t2, 1(s3)    #transmission request

    mret
    
.global _btn1_isr
_btn1_isr:    
    li t1, 0x000000DF  # LED value to turn on LED
    lw t2, 0(s1)
    sw t1, 0(s0)  # Turn on LED

#Transmit
    li t1, 0x9A#fill data buffer
    sb t1, 12(s3)
    li t1, 0x1#identifier
    sb t1, 10(s3)
    li t1, 0x1#set ID, RTR bit and Data Length
    sb t1, 11(s3)

    lb t2, 1(s3) #value of Command Register
    li t3, 0x2
    or t2, t2, t3   
    sb t2, 1(s3)    #transmission request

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
    lw t2, 0(s1)
    sw t1, 0(s0)  # Turn on LED
    lb t1, 3(s3) #read CAN interrupt to clear it

    # lb t1, 12(s3) #read data buffer 
    sw t1, 0(s0)  # Turn on LED with received data

    li t3, 0x4
    sb t3, 1(s3)    #release receive buffer


    mret



