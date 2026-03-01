j _btn0_isr#_riscv_mtvec_platform_irq0
j _btn1_isr #j _riscv_mtvec_platform_irq1
j _btn2_isr#j _riscv_mtvec_platform_irq2
j _can0_isr #_riscv_mtvec_platform_irq3
mret #j _riscv_mtvec_platform_irq4 # This interupts disables all other interrupts. Don't know why. 5 as well.
mret  #j _riscv_mtvec_platform_irq5
mret #j _riscv_mtvec_platform_irq6
mret #j _riscv_mtvec_platform_irq7
mret #j _riscv_mtvec_platform_irq8
mret #j _riscv_mtvec_platform_irq9
mret #j _riscv_mtvec_platform_irq10
mret #j _riscv_mtvec_platform_irq11
mret #j _riscv_mtvec_platform_irq12
mret #j _riscv_mtvec_platform_irq13
mret #j _riscv_mtvec_platform_irq14