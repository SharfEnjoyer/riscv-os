.section .data
    msg: .string "hello world "

.section .text

.global _start

.align 8
mtvec_j:
    nop
    nop
    j togle
    mret

_start:
    #interrupt setting
    li t1, 0x600c2000 #interrupt matrix 

    #step 1, set MIE zero
    csrr t0, 0x300
    li t2, 0xFFFFFFF7
    and t0, t0, t2
    csrw 0x300, t0

    #step 2, Configure CPU interrupt type.
    li t2, 0x0 # set edge type for ID=1 trap-vector 
    sw t2, 0x0108(t1)

    #step 3, priority
    li t2, 14 # in range 1(lowest) to 15 (highest)
    sw t2, 0x0118(t1) # INTERRUPT_CORE0_CPU_INT_PRI_n_REG (n: 1 - 31)(0x0118 + 0x4*n)

    li t2, 1
    sw t2, 0x0194(t1) # INTERRUPT_CORE0_CPU_INT_THRESH_REG (0x0194

    #step 4, enable
    li t2, 0x2
    sw t2, 0x0104(t1)

    #setup systimer interrupt into cpu interrupt id 1
    li t2, 0x1
    sw t2, 0x0094(t1)

    #setup mtvec
    la t0, mtvec_j
    csrw 0x305, t0

    #step 5, fence
    fence

    #step 6, MIE, csr interrupt enable
    csrr t0, 0x300
    li t2, 0x8
    or t0, t0, t2
    csrw 0x300, t0

    
    
    #turn off flash boot mode in timer
    li t1, 0x6001F000 # timer group 0

    li t2, 0x00048000 # set 0 flash boot mod
    sw t2, 0x0048(t1) # TIM_WDTCONFIGO_REG

    li t2, 0x00012200   # set 0 flash boot mod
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



    #systimer
    li t1, 0x60023000 # systimer
    li s3, 0x60023000 # systimer

    # Update timer UNIT0, 
    li t2, 0x40000000 # SYSTIMER_TIMER_UNIT0_UPDATE
    lw t3, 0x0004(t1) # SYSTIMER_UNIT0_OP_REG
    or t2, t2, t3
    sw t2, 0x0004(t1) # SYSTIMER_UNIT0_OP_REG

    # clear interrupt reg
    li t2, 0x00000001
    sw t2, 0x006C(t1)

    # systimer 0 enable
    li t3, 0x40000000
    lw t2, 0(t1)
    or t2, t2, t3
    sw t2, 0(t1)

    # configure periodic alarms
    #step 1
    sw zero, 0x0034(t1)

    #step 2
    li t2, 0x00f42400
    sw t2, 0x0034(t1)

    #step 3
    li t2, 0x00000001
    sw t2, 0x0050(t1)

    #step 4
    li t3, 0x40800000
    lw t2, 0x0034(t1)
    or t2, t2, t3
    sw t2, 0x0034(t1)

    #step 5
    li t3, 0x01000000
    lw t2, 0(t1)
    or t2, t2, t3
    sw t2, 0(t1)

    #step 6
    li t2, 0x00000001
    sw t2, 0x0064(t1)

loop:
    j loop
    
togle:
    #systimer interrupt clear
    li t0, 3
    sw t0, 0x006C(s3)    

    #togle 
    xori s5, s5, 4
    sw s2, 0(s5)

    mret
