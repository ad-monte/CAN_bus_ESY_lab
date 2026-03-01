.global _main

_main:
    li s0, 0x000F0020   # 7SD base address
    li s7, 0x000F0000

    li s4, 0x00000500 #1            # wait counter top value: simulation
    # li s4, 0x01DC4000# 0x001FC000      # wait counter top value: synthesis
    li s6, 1 #higher wait loop time - simulation
    #  li s6, 8#50 #higher wait loop time - synthesis - previous value 5

    li s8, 0x00000001 # Initial display value

    
    li s5, 0x000001FC #cnt_value (The same relation between simulation and synthesis values
    # li s5, 0x01DC4000 #cnt_value (The same value for wait : 01FC000 * 5 = 09EC000) previous value 3FF

    sw s5, 4(s0) 

    li s2, 0x00000001 # Turn on the display  
    sw s2, 0(s0)

    call wait

    li s2, 0x00000001 # Turn off the display  
    sw s2, 0(s0)


    call wait2 #leave display

    # CHANGE ||||- WAIT - CHANGE - WAIT - CHANGE - WAIT - WAIT 

    loop:
        # li s5, 0x00EE2000 # half of previous value
        li s5, 0x000001FC # half of previous value
        sw s5, 4(s0) 

        li s2, 0x01000000 #0  
        sw s2, 0(s0)

        li s2, 0x010F0000 #F  
        sw s2, 0(s0)

        li s2, 0x010E0000 #E  
        sw s2, 0(s0)

        li s2, 0x010D0000 #D  
        sw s2, 0(s0)

        li s2, 0x010C0000 #C  
        sw s2, 0(s0)

        li s2, 0x010B0000 #B  
        sw s2, 0(s0)

        li s2, 0x010A0000 #A  
        sw s2, 0(s0)

        li s2, 0x01090000 #9  
        sw s2, 0(s0)

        li s2, 0x01080000 # 8
        sw s2, 0(s0)

        li s2, 0x01070000 # 7
        sw s2, 0(s0)

        li s2, 0x01060000 # 6
        sw s2, 0(s0)

        li s2, 0x01050000 # 5
        sw s2, 0(s0)

        li s2, 0x01040000 # 4
        sw s2, 0(s0)

        li s2, 0x01030000 # 3
        sw s2, 0(s0)

        li s2, 0x01020000 # 2
        sw s2, 0(s0)

        li s2, 0x01010001 # 1
        sw s2, 0(s0)

        call wait

        li s2, 0x00000101 #clear
        sw s2, 0(s0)

        li s5, 0x000000FC #cnt_value  original again
        # li s5, 0x01DC4000 #cnt_value  original again
        sw s5, 4(s0) 

        call wait2

        li s2, 0x010F0000 # F
        sw s2, 0(s0)

        li s2, 0x010E0000 # E
        sw s2, 0(s0)

        li s2, 0x110E0000 # E
        sw s2, 0(s0)

        li s2, 0x010B0000 # B
        sw s2, 0(s0)

        li s2, 0x010D0000 # D
        sw s2, 0(s0)

        li s2, 0x010A0000 # A
        sw s2, 0(s0)

        li s2, 0x010E0000 # E
        sw s2, 0(s0)

        li s2, 0x010D0001 # D - ON
        sw s2, 0(s0)

        call wait
        
        li s2, 0x00000101 #clear - OFF
        sw s2, 0(s0)

        li s5, 0x00EE2000 # half of previous value
        sw s5, 4(s0) 

        # call wait

        li s2, 0x01010001 # 1
        sw s2, 0(s0)

        call wait
        
        li s2, 0x00000101 #clear - oFF
        sw s2, 0(s0)
        
        # call wait
        
        li s2, 0x01030000 # 2
        sw s2, 0(s0)
        
        li s2, 0x01020001 # 3
        sw s2, 0(s0)

        call wait
        
        li s2, 0x00000101 #clear - OFF
        sw s2, 0(s0)
        
        # call wait

        li s2, 0x01000000 # 0
        sw s2, 0(s0)
        
        li s2, 0x11000000 # 0
        sw s2, 0(s0)
        
        li s2, 0x21000000 # 0
        sw s2, 0(s0)
        
        li s2, 0x31000001 # 0
        sw s2, 0(s0)

        call wait
        
        li s2, 0x00000101 #clear
        sw s2, 0(s0)

        call wait2 #leave display
    j loop


wait:

    li s7, 0
inner:
    li t1, 0
    inc_i:
        addi t1, t1, 1
        ble t1, s4, inc_i
    
    addi s7, s7, 1
    blt s7, s6, inner

    ret


wait2:

    li s7, 0
inner2:
    li t1, 0
    inc_i_2:
        addi t1, t1, 1
        ble t1, s4, inc_i_2
    
    addi s7, s7, 1
    blt s7, s8, inner2

    ret



.global _sw_isr
_sw_isr:#Re-reads SW values and saves them to S6 only on command fom the interrupt.

    mret
