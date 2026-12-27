.section .data
msg: .string "hello world "

.section .text
.global _start

_start:
    # turn off flash boot mode in timer
    lui t1, 0x6001F # timer group 0

    addi t0, t1, 0x0048 # TIM_WDTCONFIGO_REG
    li t2, 0x00048000   # set 0 flash boot mod

    sw t2, 0(t0)

    addi t0, t1, 0x0090 # RTC_CNTL_WDTCONFIGO_REG
    li t2, 0x00012200   # set 0 flash boot mod

    sw t2, 0(t0)

    # USB Serial
    lui t1, 0x60043 # USB Serial/JTAG adress space 

    addi t0, t1, 0x00  # USB_SERIAL_JTAG_EP1_REG (0x0000)
    la t4, msg
    
    addi t3, t4, 12     #  counter max value
    addi t5, x0, 0
    
loop:
    lb t5, 0(t4)
    sw t5, 0(t0)
    addi t4, t4, 1

    bne t4, t3, loop

    la t4, msg
    j loop


     