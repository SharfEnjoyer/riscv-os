# risc-v-os
Learning-oriented RISC-V OS for ESP-32 C3

## Building & Flashing

**Prerequisites:** `riscv32-esp-elf-` toolchain and [esptool](https://github.com/espressif/esptool) (`pip install esptool`) on your PATH.

**Build:**
```bash
make                 # builds build/blink.elf
make build/blink.bin # optional raw binary

make flash           # convert ELF + write to flash at 0x0
make erase           # wipe the chip
make clean           # remove build