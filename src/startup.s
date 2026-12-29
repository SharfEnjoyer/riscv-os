    .extern stack
    .extern gpoint
    .extern main

    .equ INTC,      0x600c2000
    .equ SYSTEM,    0x600c0000
    .equ TG0,       0x6001f000
    .equ RTC,       0x60008000
    .equ GPIO,      0x60004000
    .equ IO_MUX,    0x60009000
    .equ SYSTIMER,  0x60023000

    .global task2

.section .text
    .option norvc  #all commands 4 byte

    .global _start

_start:

    # 1. Disable interrupts
    csrrci t0, mstatus, 8 # csr = 0x300 

    # 2. Initialize stack pointer
    la sp, stack

    # 3. Initialize global pointer
    la gp, __global_pointer$

    # 4. Initialize .data and .bss
    #todo

    # 5. Disable watchdog for development
    li t1, TG0 # timer group 0

    li t2, 0x00048000 # set 0 flash boot mod
    sw t2, 0x0048(t1) # TIM_WDTCONFIGO_REG

    li t2, 0x00012200   # set 0 flash boot mod
    sw t2, 0x0090(t1) # RTC_CNTL_WDTCONFIGO_REG    

    # 6. Configure GPIO
    li s1, GPIO # GPIO adress space 

    #step one
    addi t2, x0, 0x80  # 
    sw t2, 0x0574(s1)# GPIO_FUNCn_OUT_SEL_CFG_REG 

    li s2, (1 << 8)
    sw s2, 0x000C(s1) # clear reg, set 0
    sw s2, 0x24(s1) # set enable reg

    #step two
    addi t2, x0, 0x02  # 
    sw t2, 0x0094(s1) # 8 pin reg addr 74+20

    #step three
    addi t2, x0, 0xA2  # 16'b0000_0000_1001_0010 payload for IO_MUX_GPIOn_REG (n: 0-21) (0x0004+4*n)
    sw t2, 0x24(s1) # 8 pin reg addr - IO_MUX_GPIOn_REG (n: 0-21) (0x0004+4*n) = 0x20

    # 7. Configure mtvec
    la t0, mtvec_j
    csrw mtvec, t0 # csr = 0x305

    # 8. Configure interrupt matrix
    li t1, INTC #interrupt matrix 

    # Configure CPU interrupt type.
    li t2, 0x0 # set edge type for ID=1 trap-vector 
    sw t2, 0x0108(t1)

    # priority
    li t2, 14 # in range 1(lowest) to 15 (highest)
    sw t2, 0x0118(t1) # INTERRUPT_CORE0_CPU_INT_PRI_n_REG (n: 1 - 31)(0x0118 + 0x4*n)

    li t2, 1
    sw t2, 0x0194(t1) # INTERRUPT_CORE0_CPU_INT_THRESH_REG

    # enable
    li t2, 0x2
    sw t2, 0x0104(t1) # INTERRUPT_CORE0_CPU_INT_ENABLE_REG

    #setup systimer interrupt into cpu interrupt id 1
    li t2, 0x1
    sw t2, 0x0094(t1)
    
    # 10. Configure SYSTIMER
    li t1, SYSTIMER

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

    # 11. Call main
    call main

halt:
    j halt


    .balign 256
mtvec_j:
    j unexpected_trap # Base + 0
    j timer_handler   # Base + 4, CPU IRQ1
    .rept 30 
    j unexpected_trap # CPU IRQ2..31
    .endr

unexpected_trap:
    csrr a0, mcause
    csrr a1, mepc
    csrr a2, mtval
trap_stop:
    j trap_stop

.section .bss
    .balign 4

current_task:
    .space 4

task_sp:
    .space 4

task2_sp:
    .space 4
