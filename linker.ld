
stack = ORIGIN(DRAM) + LENGTH(DRAM); 
gpoint = (ORIGIN(DRAM) + LENGTH(DRAM)) / 2;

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

}
