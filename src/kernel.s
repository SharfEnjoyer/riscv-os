    .global timer_handler
    .global kernel_start
    .global task_create

#
    .equ SYSTIMER,  0x60023000

.section .bss
    .balign 4

    task_count:
        .space 4

    current_task:
        .space 4

    task1_sp:
        .space 4

    task2_sp:
        .space 4

    .balign 16

    task1_stack:
        .space 1024
    task1_stack_top:

.section .text
    .option norvc  #all commands 4 byte

timer_handler:
    # check current task and call save context and restore

task_create:
    # initialize task sp and general context field 
    la s0, task1_stack_top
    addi t1, s0, -128
    #maybe add gp?

    la s0, task1_sp
    sw t1, 0(s0)

kernel_start:
    # select first task 
    ?????

    # set current task = 0
    la s0, current_task
    add s1, zero, zero
    sw s1, 0(s0)

    # clear pending SYSTIMER interrupt
    li s0, SYSTIMER
    li s1, 0x1
    sw s1, 0x006C(s0)

    #load task1_sp into sp 
    la sp, task1_sp

    j restore_context

save_context:
    addi sp, sp, -128
    # start

scheduler:

restore_context:
    #csr restore
    lw s0, 120(sp)
    csrw 341, s0
    lw s0, 124(sp)
    csrw 300, s0

    # general reg restore
    lw x3, 0(sp)
    lw x4, 4(sp)
    lw x5, 8(sp)
    #...
    lw x31, 116(sp)

    addi sp, sp, 128(sp)
    mret

task_exit:
    