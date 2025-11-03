!==================================================================================
! CS 2200 Homework 2 Part 2: Fibonacci Sequence
!
! Apart from initializing the stack, please do not edit main's functionality.
! You do not need to save the return address before jumping to fibonacci in main.
!==================================================================================

main:
    add     $zero, $zero, $zero     ! TODO: Here, you need to get the address of the stack
                                    ! using the provided label to initialize the stack pointer.
                                    ! load the label address into $sp and in the next instruction,
                                    ! use $sp as base register to load the value (0xFFFF) into $sp.
    lea     $sp, stack          !!
    lw      $sp, 0($sp)         !!                     


    lea     $at, fibonacci          ! loads address of fibonacci label into $at

    lea     $a0, testFibInput1      ! loads address of number into $a0
    lw      $a0, 0($a0)             ! loads value of number into $a0

    jalr    $at, $ra                ! jump to fibonacci, set $ra to return addr
    halt                            ! when we return, just halt

fibonacci: 
    ! TODO: perform post-call portion of the calling convention.
    ! Make sure to save any registers you will be using!

    addi    $sp, $sp, -1            ! move the stack pointer up by one
    sw      $fp, 0($sp)             ! and store $fp onto the stack

    addi    $fp, $sp, 0             ! since frame pointer and stack pointer point
                                    ! to the same thing, initialize it here


    ! the stack
    ! |-------------------------|
    ! |         $fp             | <-- stack and frame pointers point here
    ! |-------------------------|
    ! |         $ra             |
    ! |-------------------------|
    ! |         $t1             |
    ! |-------------------------|



    ! TODO: Implement the following pseudocode in assembly:
    ! IF ($a0 == 0)
    !    GOTO base (just returns $a0)
    ! ELSE IF ($a0 == 1)
    !    GOTO base 
    ! ELSE:
    !    GOTO else (main recursive logic)

    ! jayden
    addi    $t0, $zero, 0           !! t0 == 0
    beq     $a0, $t0, base          !!Check if $a0 == 0

    addi    $t0, $zero, 1           !! t0 == 0
    beq     $a0, $t0, base          !!Check if $a0 == 1

    beq     $zero, $zero, else      ! unconditional branch to else



else:
    ! TODO: perform recursion after decrementing
    ! the parameter by 1 (n - 1 step). Remember, 
    ! $a0 holds the parameter value. Then, 
    ! perform recursion for the second step after 
    ! decrementing the parameter by 1 again.
    ! Note that this process might be more involved
    ! than what it seems because of clobbering.
    ! (Hint: should we use the stack somewhere?)

    ! creating a new stack frame ontop of our current one
    ! bc we're about to call the function again
    addi    $sp, $sp, -1            ! move the stack pointer up by 1
    sw      $ra, 0($sp)             ! and put $ra on the stack

    addi    $a0, $a0, -1            ! set $a0 to 'n - 1'

    ! call the function
    ! we don't have to put 'fibonacci' back into $at bc we never change it
    jalr    $at, $ra

    ! after we are done w function call
    addi    $a0, $a0, 1             ! set $a0 back to 'n'

    ! and get $ra back
    addi    $sp, $sp, 1
    lw      $ra, -1($sp)

    ! at this point we've finished one of the calls.
    ! so we know that *that* call's return value
    ! is in $v0
    ! so what i'm gonna do is temporarily relocate it
    ! *outside* of $v0 so it doesn't get overwritten
    ! when i call the function again in two seconds
    addi    $t1, $v0, 0

    ! so now i'm gonna call the function again (but w n-2 this time)
    addi    $sp, $sp, -1            ! move sp ujp by 1
    sw      $t1, 0($sp)             ! put t1 on the stack FJHKDLHSBHJKFSD

    addi    $sp, $sp, -1            ! move sp up by 1
    sw      $ra, 0($sp)             ! store stack pointer

    addi    $a0, $a0, -2            ! set a0 to 'n - 2'

    ! call function
    jalr    $at, $ra

    addi    $a0, $a0, 2             ! set a0 back

    ! get ra and t1 back
    addi    $sp, $sp, 1
    lw      $ra, -1($sp)

    addi    $sp, $sp, 1
    lw      $t1, -1($sp)

    ! so now the result of the *second* call is in $v0

    ! TODO: Implement the following pseudocode in assembly:
    ! $v0 = f(n - 1) + f(n - 2)
    ! RETURN $v0

    ! v0 = first call return val + second call return val
    add     $v0, $t1, $v0

    ! branch unconditionally to teardown
    beq     $zero, $zero, teardown

base:
    ! TODO: Return $a0
    addi    $v0, $a0, 0
    beq     $zero, $zero, teardown

teardown:
    ! TODO: perform pre-return portion
    ! of the calling convention
    addi    $sp, $sp, 1
    lw      $fp, -1($sp)
    
    jalr    $ra, $zero              ! return to caller


stack: .word 0xFFFF                 ! the stack begins here


! Words for testing \/

! 1
testFibInput1:
    .word 0x0001

! 10
testFibInput2:
    .word 0x000a

! 20
testFibInput3:
    .word 0x0014