.global _main

_main:
    li s0, 0x000F0000   # LED base address
    li s1, 0x000F0010   # button base addr
    #Add LED values here
    li s2, 0x000000BB  # LED value to turn on LED
    sw s2, 0(s0)  # Turn on LED

    # li s3, 0x000F0100 #CAN base address (control Register)
    # lb s4, 0(s3) #value of Control Register
    # li s5, 1
    # or s4, s4, s5   
    # sb s5, 0(s3)    #set to reset mode

    loop:
        li s2, 0x000000F0  # LED value to turn on LED
        sw s2, 0(s0)  # Turn on LED
        j loop
    

.global _btn0_isr
_btn0_isr:    
    li t1, 0x000000B1  # LED value to turn on LED
    lw t2, 0(s1)
    sw t1, 0(s0)  # Turn on LED
    mret
    
.global _btn1_isr
_btn1_isr:    
    li t1, 0x000000AA  # LED value to turn on LED
    lw t2, 0(s1)
    sw t1, 0(s0)  # Turn on LED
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
    li t1, 0x000000FF  # LED value to turn on LED
    sw t1, 0(s0)  # Turn on LED
    mret