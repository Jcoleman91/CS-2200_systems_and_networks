! Fall 2024 Revisions 

! This program executes pow as a test program using the LC-2200 calling convention
! Check your registers ($v0) and memory to see if it is consistent with this program

! vector table
vector0:
        .fill 0x00000000                        ! device ID 0
        .fill 0x00000000                        ! device ID 1
        .fill 0x00000000                        ! ...
        .fill 0x00000000
        .fill 0x00000000
        .fill 0x00000000
        .fill 0x00000000
        .fill 0x00000000                        ! device ID 7
        ! end vector table

main:	lea $sp, initsp                         ! initialize the stack pointer
        lw $sp, 0($sp)                          ! finish initialization


        ! TO-DO #1 ========================================================================================================
        ! Load the address of the timer_handler into the IVT using vector0
        ! =================================================================================================================
        lea $t0, timer_handler  ! timer handler address --> t0
        lea $t1, vector0        ! vector address --> t1
        sw $t0, 0($t1)          ! timer handler address --> vector address


        ! TO-DO #2 ========================================================================================================
        ! Load the address of the distance_tracker_handler into the IVT (vector0 was already loaded in to-do #1)
        ! =================================================================================================================
        lea $t0, distance_tracker_handler       ! distance tracker handler address --> t0
                                                ! remember, vector address is still in t1!
        sw $t0, 1($t1)                          ! since vector0 is in t1, we can just increment by 1


        lea $t0, minval
        lw $t0, 0($t0)
	lea $t1, INT_MAX 			! store 0x7FFFFFFF into minval (to initialize)
	lw $t1, 0($t1)	                  		
        sw $t1, 0($t0)

        ei                                      ! Enable interrupts

        addi $t0, $zero, 5                      ! Code to test whether min and max still work
        addi $t1, $zero, -15
        min $t2, $t0, $t1
        min $t2, $t1, $t0
        max $t2, $t0, $t1
        max $t2, $t1, $t0

        add $t0, $zero, $zero
        add $t1, $zero, $zero
        add $t2, $zero, $zero

        lea $a0, BASE                           ! load base for pow
        lw $a0, 0($a0)
        lea $a1, EXP                            ! load power for pow
        lw $a1, 0($a1)
        lea $at, POW                            ! load address of pow
        jalr $at, $ra                           ! run pow
        lea $a0, ANS                            ! load base for pow
        sw $v0, 0($a0)

        halt                                    ! stop the program here
        addi $v0, $zero, -1                     ! load a bad value on failure to halt

BASE:   .fill 2
EXP:    .fill 8
ANS:	.fill 0                                 ! should come out to 256 (BASE^EXP)

INT_MAX: .fill 0x7FFFFFFF

POW:    addi $sp, $sp, -1                       ! allocate space for old frame pointer
        sw $fp, 0($sp)

        addi $fp, $sp, 0                        ! set new frame pointer

        blt $zero, $a1, BASECHK                 ! check if $a1 is zero
        beq $zero, $zero, RET1                  ! if the exponent is 0, return 1

BASECHK:blt $zero, $a0, WORK                    ! if the base is 0, return 0
        beq $zero, $zero, RET0

WORK:   addi $a1, $a1, -1                       ! decrement the power
        lea $at, POW                            ! load the address of POW
        addi $sp, $sp, -2                       ! push 2 slots onto the stack
        sw $ra, -1($fp)                         ! save RA to stack
        sw $a0, -2($fp)                         ! save arg 0 to stack
        jalr $at, $ra                           ! recursively call POW
        add $a1, $v0, $zero                     ! store return value in arg 1
        lw $a0, -2($fp)                         ! load the base into arg 0
        lea $at, MULT                           ! load the address of MULT
        jalr $at, $ra                           ! multiply arg 0 (base) and arg 1 (running product)
        lw $ra, -1($fp)                         ! load RA from the stack
        addi $sp, $sp, 2

        beq $zero, $zero, FIN                   ! unconditional branch to FIN

RET1:   add $v0, $zero, $zero                   ! return a value of 0
	addi $v0, $v0, 1                        ! increment and return 1
        beq $zero, $zero, FIN                   ! unconditional branch to FIN

RET0:   add $v0, $zero, $zero                   ! return a value of 0

FIN:	lw $fp, 0($fp)                          ! restore old frame pointer
        addi $sp, $sp, 1                        ! pop off the stack
        jalr $ra, $zero

MULT:   add $v0, $zero, $zero                   ! return value = 0
        addi $t0, $zero, 0                      ! sentinel = 0
AGAIN:  add $v0, $v0, $a0                       ! return value += argument0
        addi $t0, $t0, 1                        ! increment sentinel
        blt $t0, $a1, AGAIN                     ! while sentinel < argument, loop again
        jalr $ra, $zero                         ! return from mult


timer_handler:

        ! TO-DO #3 ========================================================================================================
        ! Implement the timer_handler code by first doing handler setup (save $k0, enable interrupts, then save registers).
        !
        ! Next, retrieve ticks from memory, increment it by 1, then restore it back into memory
        !
        ! Finally, do the handler "teardown" (restore processor state, disable interrupts, then RETI). 
        ! =================================================================================================================
        ! == handler setup ==
        ! save k0
        addi $sp, $sp, -1       ! increment stack pointer...
        sw $k0, 0($sp)          ! ... and store k0 on the stack.

        ! enable interrupts
        ei                      ! now we can enable interrupts!

        ! save registers
        addi $sp, $sp, -1       ! increment stack pointer...
        sw $t0, 0($sp)          ! ... and store t0.
        addi $sp, $sp, -1       ! increment stack pointer...
        sw $t1, 0($sp)          ! ... and store t1.

        ! == actual interrupt code ==
        ! retrieve ticks from memory
        lea $t0, ticks          ! address of address of ticks --> t0
        lw $t0, 0($t0)          ! address of ticks --> t0
        lw $t1, 0($t0)          ! ticks --> t1
        
        ! increment ticks by 1
        addi $t1, $t1, 1        ! ticks = ticks + 1

        ! restore ticks to memory
        sw $t1, 0($t0)          ! ticks + 1 (t1) --> address of ticks (t0)

        ! == handler teardown ==
        ! restore processor state (in reverse order!!!)
        lw $t1, 0($sp)          ! load t1 from the stack...
        addi $sp, $sp, 1        ! ... and decrement stack pointer.
        lw $t0, 0($sp)          ! load t0 from the stack...
        addi $sp, $sp, 1        ! ... and decrement stack pointer.

        ! disable interrupts
        di                      ! now we must disable interrupts

        ! restore k0
        lw $k0, 0($sp)          ! load k0 from the stack...
        addi $sp, $sp, 1        ! ... and decrement stack pointer.

        ! reti
        reti




distance_tracker_handler:

        ! TO-DO #4 ========================================================================================================
        ! Implement the distance_tracker_handler code by first doing handler setup (save $k0, enable interrupts, then save registers).
        !
        ! Then, retrieve the current val from the distance tracker, update maxval and minval accordingly, and then calculate the range
        !
        ! Finally, do the handler "teardown" (restore processor state, disable interrupts, then RETI).
        ! =================================================================================================================
        ! == handler setup ==
        ! save k0
        addi $sp, $sp, -1       ! increment stack pointer...
        sw $k0, 0($sp)          ! ... and store k0 on the stack.

        ! enable interrupts
        ei                      ! now we can enable interrupts!

        ! save registers
        addi $sp, $sp, -1       ! increment stack pointer...
        sw $t0, 0($sp)          ! ... and store t0.
        addi $sp, $sp, -1       ! increment stack pointer...
        sw $t1, 0($sp)          ! ... and store t1.
        addi $sp, $sp, -1       ! increment stack pointer...
        sw $t2, 0($sp)          ! ... and store t2.

        ! == actual interrupt code ==
        ! retrieve current val from distance tracker
        in $t0, 1               ! distance tracker data --> t0

        ! update maxval
        lea $t1, maxval         ! address of address of maxval --> t1
        lw $t1, 0($t1)          ! address of maxval --> t1
        lw $t2, 0($t1)          ! maxval --> t2
        max $t2, $t0, $t2       ! max(distance tracker data, maxval) --> t2
        sw $t2, 0($t1)          ! max(distance tracker data, maxval) --> address of maxval

        ! update minval
        lea $t1, minval         ! address of address of minval --> t1
        lw $t1, 0($t1)          ! address of minval --> t1
        lw $t2, 0($t1)          ! minval --> t2
        min $t2, $t0, $t2       ! min(distance tracker data, minval) --> t2
        sw $t2, 0($t1)          ! min(distance tracker data, minval) --> address of minval

        ! calculate range
        lea $t0, range          ! address of address of range --> t0
        lw $t0, 0($t0)          ! address of range --> t0
        lea $t1, maxval         ! address of address of maxval --> t1
        lw $t1, 0($t1)          ! address of maxval --> t1
        lw $t1, 0($t1)          ! maxval --> t1
                                ! right now we have:
                                !     address of range --> t0
                                !     maxval --> t1
                                !     minval --> t2 (from last step)
        nand $t2, $t2, $t2      ! t1 = not minval
        addi $t2, $t2, 1        ! t1 = -minval
        add $t2, $t1, $t2       ! t2 = maxval - minval (aka range!)
        sw $t2, 0($t0)          ! range --> address of range

        ! == handler teardown ==
        ! restore processor state (in reverse order!!!)
        lw $t2, 0($sp)          ! load t2 from the stack...
        addi $sp, $sp, 1        ! ... and decrement stack pointer.
        lw $t1, 0($sp)          ! load t1 from the stack...
        addi $sp, $sp, 1        ! ... and decrement stack pointer.
        lw $t0, 0($sp)          ! load t0 from the stack...
        addi $sp, $sp, 1        ! ... and decrement stack pointer.

        ! disable interrupts
        di                      ! now we must disable interrupts

        ! restore k0
        lw $k0, 0($sp)          ! load k0 from the stack...
        addi $sp, $sp, 1        ! ... and decrement stack pointer.

        ! reti
        reti



initsp: .fill 0xA000
ticks:  .fill 0xFFFF
range:  .fill 0xFFFE
maxval: .fill 0xFFFD
minval: .fill 0xFFFC