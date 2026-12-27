.section .text

.global _start

_start:

#turn off flash boot mode in timer
    li t1, 0x6001F000 # timer group 0

    li t2, 0x00048000 # set 0 flash boot mod
    sw t2, 0x0048(t1) # TIM_WDTCONFIGO_REG

    li t2, 0x00012200 # set 0 flash boot mod
    sw t2, 0x0090(t1) # RTC_CNTL_WDTCONFIGO_REG

#GPIO init
    li s1, 0x60004000 # GPIO adress space 
    addi s5, s1, 0x0C 
    #step one
    addi t2, x0, 0x80  # 
    sw t2, 0x0574(s1)# GPIO_FUNCn_OUT_SEL_CFG_REG 

    addi s2, x0, 1
    slli s2, s2, 8
    sw s2, 0x000C(s1) # clear reg, set 0

    addi t2, x0, 1
    slli t2, t2, 8
    sw t2, 0x24(s1) # set enable reg

    #step two
    addi t2, x0, 0x02  # 
    sw t2, 0x0094(s1) # 8 pin reg addr 74+20

    #step three
    addi t2, x0, 0xA2  # 16'b0000_0000_1001_0010 payload for IO_MUX_GPIOn_REG (n: 0-21) (0x0004+4*n)
    sw t2, 0x24(s1) # 8 pin reg addr - IO_MUX_GPIOn_REG (n: 0-21) (0x0004+4*n) = 0x20

    li t3, 5000000 #set counter value

begin:

    add t4, x0, x0
loop:
    addi t4, t4, 1
    bne  t3, t4, loop
    
    xori s5, s5, 4
    sw s2, 0(s5)

    j begin

     