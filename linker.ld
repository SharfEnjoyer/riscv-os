
stack = ORIGIN(DRAM) + LENGTH(DRAM); 

MEMORY{
    DRAM (rwx) : ORIGIN = 0x3FCA0000, LENGTH = 0x00010000
    IRAM (rx)  : ORIGIN = 0x40380000, LENGTH = 0x00010000
}

ENTRY(_start)

SECTIONS{
    .text : 
    {
        *(.text)
        *(.text*)
    } > IRAM
    
    .data :
    {
        *(.data)
        *(.data*)
    } > DRAM

    .rodata :
    {
        *(.rodata)
        *(.rodata*)
    } > DRAM

    .srodata :
    {
        *(.srodata)
        *(.srodata*)
    } > DRAM

    .sdata :
    {
        . = ALIGN(4);

        PROVIDE(__global_pointer$ = . + 0x800);

        *(.sdata)
        *(.sdata*)
    } > DRAM

    .bss :
    {
        *(.bss)
        *(.bss*)
    } > DRAM

    .sbss :
    {
        *(.sbss)
        *(.sbss*)
    } > DRAM
}
