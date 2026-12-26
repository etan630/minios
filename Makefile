CROSS ?= riscv64-elf-
QEMU ?= qemu-system-riscv64

# These flags apply to assembly compiled through GCC.
ASFLAGS := -march=rv64imac -mabi=lp64 -g

QEMUFLAGS := -machine virt -smp 1 -m 128M -bios default -nographic

# Explicitly select the target used when running plain "make".
.DEFAULT_GOAL := all

# These names represent actions, rather than generated files.
.PHONY: all inspect run debug gdb clean

all: build/kernel.elf

# Reassemble when the source changes.
# "|" makes build/ an order-only prerequisite: it must exist,
# but its timestamp does not trigger recompilation.
build/entry.o: kernel/arch/riscv/entry.S | build
	$(CROSS)gcc $(ASFLAGS) -c $< -o $@

# Relink when either the object or linker script changes.
build/kernel.elf: build/entry.o linker.ld
	$(CROSS)ld -T linker.ld -o $@ build/entry.o

build:
	mkdir -p build

inspect: build/kernel.elf
	$(CROSS)readelf -h -l $<
	$(CROSS)objdump -d $<

# Start execution immediately.
run: build/kernel.elf
	$(QEMU) $(QEMUFLAGS) -kernel $<

# Load the image, pause the CPU, and expose the GDB connection.
debug: build/kernel.elf
	$(QEMU) $(QEMUFLAGS) -kernel $< -S -gdb tcp:127.0.0.1:1234

# Run in a second terminal after "make debug".
gdb: build/kernel.elf
	$(CROSS)gdb -q -nx $< -ex "target remote 127.0.0.1:1234"

# Delete only generated build output.
clean:
	rm -rf build
