.global _main

_main:
    li s0, 0x000F0020   # 7SD base address
    #li s2, 0            # loop counter
    #li s3, 8            # loop counter top value
    # li s4, 0x00000500 #1            # wait counter top value: simulation
    li s4, 0x001FC000     # wait counter top value: synthesis
    #  li s6, 1 #higher wait loop time - simulation
    li s6, 5 #higher wait loop time - synthesis

    li s2, 0x0000000 # shft-clr-wr-off(1b)-data
    sw s2, 0(s0)
    call wait

        li s5, 0x00000000
        li s8, 0x00000000
        sw s5, 4(s0)
        sw s8, 8(s0)
    
    loop:
        # li s5, 0x04030201
        # li s8, 0x08070605
        # sw s5, 4(s0)
        # sw s8, 8(s0)
        # call wait

        # li s5, 0x0C0B0A09
        # li s8, 0x000F0E0D
        # sw s5, 4(s0)
        # sw s8, 8(s0)
        li s2, 0x0100010F # shft-clr-wr-off(1b)-data  # og was 0x0100011F
        sw s2, 0(s0)
        call wait
        li s2, 0x01000100 # shft-clr-wr-off(1b)-data
        sw s2, 0(s0)
        call wait
        li s2, 0x0100010F # shft-clr-wr-off(1b)-data  # og was 0x0100011F
        sw s2, 0(s0)
        call wait
        li s2, 0x01000100 # shft-clr-wr-off(1b)-data
        sw s2, 0(s0)
        call wait
        li s2, 0x0100010F # shft-clr-wr-off(1b)-data  # og was 0x0100011F
        sw s2, 0(s0)
        call wait
        li s2, 0x01000100 # shft-clr-wr-off(1b)-data
        sw s2, 0(s0)
        call wait
        li s2, 0x0100011F # shft-clr-wr-off(1b)-data  # og was 0x0100011F
        sw s2, 0(s0)
        call wait
        li s2, 0x01000100 # shft-clr-wr-off(1b)-data
        sw s2, 0(s0)
        
        call wait
        li s2, 0x00000101 # shft-clr-wr-off(1b)-data
        sw s2, 0(s0)
        call wait
        li s2, 0x00000102 # shft-clr-wr-off(1b)-data
        sw s2, 0(s0)
        call wait
        li s2, 0x00000103 # shft-clr-wr-off(1b)-data
        sw s2, 0(s0)
        call wait
        li s2, 0x01000003 # shft-clr-wr-off(1b)-data
        sw s2, 0(s0)
        call wait

        call wait
        li s2, 0x00010000 # shft-clr-wr-off(1b)-data
        sw s2, 0(s0)
        call wait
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

.global _sw_isr
_sw_isr:#Re-reads SW values and saves them to S6 only on command fom the interrupt.

    mret
