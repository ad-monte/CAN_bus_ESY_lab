# initialize machine trap-vector register
# register layout:
#   [31:2]: base address, which we will set to 0
#   [ 1:0]: mode, which we will set to "vectored"
li t1, 1#Sets mode to vectored, 32:2 as 0 sets the base address as zero
csrw mtvec, t1

# enable interrupts in the mie csr
# we are mostly concerned with the "fast interrupts",
# which are mapped to [30:15] in the mie csr
li t1, 0x000E0000 #bit 16, fast interrutp [0] enabled
csrr t2, mie
or t2, t1, t2
#Interrupts [16] is CAN, next 5 are buttons. - 0x000E0000n enables this way.
csrw mie, t2#Why are we using this instead of the Machine external Interrupt enabled??

# globally enable interrupts in the mstatus csr

li t1, 0x8
csrr t2, mstatus
or t2, t1, t2
csrw mstatus, t2

# jump to main routine 
j _main
