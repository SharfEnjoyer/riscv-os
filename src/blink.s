.section .text

.global _start

_start:
    lui t1, 0x6001F # timer group 0

    addi t0, t1, 0x0048 # TIM_WDTCONFIGO_REG
    li t2, 0x00048000   # set 0 flash boot mod

    sw t2, 0(t0)

    addi t0, t1, 0x0090 # RTC_CNTL_WDTCONFIGO_REG
    li t2, 0x00012200   # set 0 flash boot mod

    sw t2, 0(t0)

    lui t1, 0x60004 # GPIO adress space 

    #step one
    addi t0, t1, 0x574 # GPIO_FUNCn_OUT_SEL_CFG_REG 
    addi t2, x0, 0x80  # 

    sw t2, 0(t0)

    addi t0, t1, 0x0C # clear reg, set 0
    addi t2, x0, 1
    slli t2, t2, 8

    sw t2, 0(t0)

    addi t0, t1, 0x24 # set enable reg
    addi t2, x0, 1
    slli t2, t2, 8

    sw t2, 0(t0)

    #step two
    addi t0, t1, 0x94 # 8 pin reg addr 74+20
    addi t2, x0, 0x02  # 

    sw t2, 0(t0)

    #step three
    addi t0, t1, 0x24 # 8 pin reg addr - IO_MUX_GPIOn_REG (n: 0-21) (0x0004+4*n) = 0x20
    addi t2, x0, 0xA2  # 16'b0000_0000_1001_0010 payload for IO_MUX_GPIOn_REG (n: 0-21) (0x0004+4*n)

    sw t2, 0(t0)


    # lui  t3, 0x0125 # 40_000_000 count 
    # addi t4, x0, 0x500 
    # slli t4, t4, 1
    # add  t3, t3, t4  
    li t3, 0x00200000 #set counter value

begin:

    add t4, x0, x0
loop:
    addi t4, t4, 1
    bne  t3, t4, loop
    
    addi t0, t1, 0x08 # set reg GPIO_OUT_W1TS_REG to set GPIO_OUT_REG
    addi t2, x0, 1
    slli t2, t2, 8

    sw t2, 0(t0)


    add t4, x0, x0
loop1:
    addi t4, t4, 1
    bne  t3, t4, loop1
    
    addi t0, t1, 0x0C # set reg GPIO_OUT_W1TC_REG to clear GPIO_OUT_REG
    addi t2, x0, 1
    slli t2, t2, 8

    sw t2, 0(t0)

    j begin

     