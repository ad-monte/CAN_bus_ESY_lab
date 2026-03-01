
TOOLCHAIN=/import/public/Linux/riscv/riscv-rv32imc/bin/
AS=/import/public/Linux/riscv/riscv-rv32imc/bin/riscv32-unknown-elf-as 
LD=/import/public/Linux/riscv/riscv-rv32imc/bin/riscv32-unknown-elf-ld
OBJCOPY=/import/public/Linux/riscv/riscv-rv32imc/bin/riscv32-unknown-elf-objcopy
GCC=/import/public/Linux/riscv/riscv-rv32imc/bin/riscv32-unknown-elf-gcc 
CFLAGS =-mabi=ilp32 -ffreestanding -march=rv32imc 
ASFLAGS=
RM= rm -f
FORMROM=python3 format_rom.py

# Local toolchain paths
SRC_DIR = ./
LOCAL_TOOLCHAIN=../../riscv-rv32imc/bin/
LOCAL_AS=$(LOCAL_TOOLCHAIN)riscv32-unknown-elf-as
LOCAL_LD=$(LOCAL_TOOLCHAIN)riscv32-unknown-elf-ld
LOCAL_GCC=$(LOCAL_TOOLCHAIN)riscv32-unknown-elf-gcc 
LOCAL_OBJCOPY=$(LOCAL_TOOLCHAIN)riscv32-unknown-elf-objcopy


LINKERSCRIPT=$(SRC_DIR)platform.ld

SRCS_C= $(wildcard $(SRC_DIR)*.c)
SRCS= $(wildcard $(SRC_DIR)*.s)

OBJS  = $(SRCS:.s=.o)  $(SRCS_C:.c=.o)
LOBJS = $(SRCS:.s=.elf) $(SRCS_C:.c=.elf)
VTXT  = $(SRCS:.s=.txt) $(SRCS_C:.c=.txt)
VROM  = $(SRCS:.s=.rom) $(SRCS_C:.c=.rom)
BOOTSRCS= $(wildcard $(SRC_DIR)boot/*.s)
BOOTOBJS= $(BOOTSRCS:.s=.o)

all: $(VROM)

project: 
	$(MAKE) all SRC_DIR=./project_source/

here:
	$(MAKE) all AS=$(LOCAL_AS) LD=$(LOCAL_LD) OBJCOPY=$(LOCAL_OBJCOPY) GCC=$(LOCAL_GCC)

project_here:
	$(MAKE) here SRC_DIR=./project_source/

maps: $(LOBJS)

$(SRC_DIR)boot/%.o: $(SRC_DIR)boot/%.s
	@echo "============================="
	$(AS) $(ASFLAGS) $< -o $@

$(SRC_DIR)%.o: $(SRC_DIR)%.c
	@echo "============================="
	$(GCC) $(CFLAGS) -c $< -o $@	

$(SRC_DIR)%.o: $(SRC_DIR)%.s
	@echo "============================="
	$(AS) $(ASFLAGS) $< -o $@

$(SRC_DIR)%.elf: $(SRC_DIR)%.o $(BOOTOBJS)
	@echo "============================="
	$(LD) -o $@ -T $(LINKERSCRIPT) $^

$(SRC_DIR)%.txt: $(SRC_DIR)%.elf
	@echo "============================="
	$(OBJCOPY) -O verilog $< $@

$(SRC_DIR)%.rom: $(SRC_DIR)%.txt
	@echo "============================="
	$(FORMROM) $< $@

clean:
	$(RM) $(OBJS) $(LOBJS) $(VTXT) $(VROM)

clean_project:
	$(MAKE) clean SRC_DIR=project_source/

.PHONY: all
