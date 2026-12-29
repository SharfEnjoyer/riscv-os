CROSS   = riscv32-esp-elf-
CC      = $(CROSS)gcc
OBJCOPY = $(CROSS)objcopy
SIZE    = $(CROSS)size

CFLAGS  = -march=rv32imc_zicsr -mabi=ilp32 \
          -nostdlib -ffreestanding -Os -Wall \
          -T linker.ld -Wl,--gc-sections

# TARGET = build/timer
# SRC = examples/timer.s

TARGET = build/startup
SRC = src/startup.s \
	  src/kernel.s \
	  src/drivers.s \
	  src/main.c \
	  

all: $(TARGET).elf 

build: 
	mkdir -p build

$(TARGET).elf: build \
	$(SRC) linker.ld
	$(CC) $(CFLAGS) -o $@ $(SRC)

$(TARGET).bin: build \
	$(TARGET).elf
	$(OBJCOPY) -O binary $< $@
	$(SIZE) $<

flash:
	esptool --chip esp32c3 elf2image \
		--flash-mode dio $(TARGET).elf -o $(TARGET).bin
	esptool write-flash 0x0 $(TARGET).bin

erase: 
	esptool erase-flash

clean:
	rm -rf build