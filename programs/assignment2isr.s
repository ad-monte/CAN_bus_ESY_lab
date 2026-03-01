.global _main

_main:
    li s0, 0x000F0000   # LED base address
    li s2, 0            # loop counter
    li s3, 8            # loop counter top value
    li s4, 1            # wait counter top value: simulation
    #li s4, 0x1FC000     # wait counter top value: synthesis
    li s5, 0x000F0010    # SW base address
   
    lh s6, 0(s5)        # sets s6 to current SW value
    addi s6, s6, 1      # adds 1 so prescaler is never zero
    
    loop:
        li s1, 0
        sw s1, 0(s0)
        # lw s6, 0(s5)
        # addi s6, s6, 1
        call wait
        
        fill:
            slli s1, s1, 1
            addi s1, s1, 1
            sw s1, 0(s0)
            call wait

            addi s2, s2, 1
            ble s2, s3, fill
            li s2, 0

        flush:
            slli s1, s1, 1
            sw s1, 0(s0)
            call wait

            addi s2, s2, 1
            ble s2, s3, flush
            li s2, 0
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
    
    # li t1,  0x10000 #Causes unexpected (but functional) behavior. Wir verstehen nichts warum.
    # not t1, t1
    # csrr t2, mip
    # and t2, t2, t1
    # csrw mip, t2

    lh s6, 0(s5)
    addi s6, s6, 1
    li s1, 0
    sw s1, 0(s0)
    
    mret
