!============================================================
! CS 2200 Homework 2 Part 1: mod
!
! Edit any part of this file necessary to implement the
! mod operation. Store your result in $v0.
!============================================================

mod:
    addi    $a0, $zero, 28      ! $a0 = 28, the number a to compute mod(a,b)
    addi    $a1, $zero, 13      ! $a1 = 13, the number b to compute mod(a,b)

!       int mod ( int a , int b ) {
!           int x = a ;
!           while ( x >= b ) {
!               x = x - b ;
!           }
!           return x ;
!       }

    add $t0, $a0, $zero
mod_loop:
    bgt     $t0, $a1, subtract  # if (x > b), go to subtract
    beq     $t0, $a1, end_mod   # if (x == b), exit the loop (remainder is 0)
    j       end_mod             # if (x < b), exit the loop

subtract:
    sub     $t0, $t0, $a1       # x = x - b
    j       mod_loop            # repeat the loop

end_mod:
    add     $v0, $t0, $zero     # return x (remainder) in $v0
    jr      $ra                 # return to caller

    
