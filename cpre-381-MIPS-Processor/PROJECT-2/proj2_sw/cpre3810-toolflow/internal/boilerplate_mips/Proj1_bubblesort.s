# Proj1_bubblesort.s
#
# Application that sorts an array with N elements using the BubbleSort algorithm.
#

.data
array:  .word 5, 2, 8, 4, 1, 9, 0, 6, 3, 7  # Array of 10 elements
N:      .word 10                            # Number of elements in the array

.text
.globl main

main:
    # Load array size into $t0
    lui $t0, 4097
    nop
    nop

    ori $t0, $t0, 40
    nop
    nop

    lw $t0, 0($t0)        # $t0 = N

    # Load base address of the array into $s0
    lui $s0, 4097         # $s0 = base address of array

    # BubbleSort Algorithm
    # Outer loop: for i = 0 to N-1
    addi $s1, $zero, 0    # i = 0
    nop
    nop


outer_loop:
    # if i >= N-1, exit outer loop
    add $t1, $s1, $zero   # $t1 = i
    nop
    nop
    addi $t2, $t0, -1     # $t2 = N - 1
    nop
    nop
    slt $at, $t1, $t2
    nop
    nop
    beq $at, $zero, end_sort
    nop

    # Inner loop: for j = 0 to N - i - 1
    addi $s2, $zero, 0    # j = 0

inner_loop:
    # if j >= N - i - 1, exit inner loop
    sub $t3, $t0, $s1     # $t3 = N - i
    nop
    nop

    addi $t3, $t3, -1     # $t3 = N - i - 1
    nop
    nop
    nop
    slt $at, $s2, $t3
    nop
    nop
    beq $at, $zero, outer_increment
    nop

    # Load array[j] into $t4
    sll $t5, $s2, 2       # $t5 = j * 4 (word size)
    nop
    nop

    add $t5, $t5, $s0     # $t5 = address of array[j]
    nop
    nop

    lw $t4, 0($t5)        # $t4 = array[j]

    # Load array[j+1] into $t6
    addi $t6, $s2, 1      # $t6 = j + 1
    nop
    nop

    sll $t6, $t6, 2       # $t6 = (j + 1) * 4
    nop
    nop

    add $t6, $t6, $s0     # $t6 = address of array[j+1]
    nop
    nop

    lw $t7, 0($t6)        # $t7 = array[j+1]
    nop
    nop

    # Compare array[j] and array[j+1]
    sub $t8, $t4, $t7     # $t8 = array[j] - array[j+1]
    nop
    nop
    slti $t9, $t8, 1
    nop
    nop
    bne $t9, $zero, no_swap
    nop
    nop
  #  blez $t8, no_swap     # If array[j] <= array[j+1], no swap needed

    # Swap array[j] and array[j+1]
    sw $t7, 0($t5)        # array[j] = array[j+1]
    sw $t4, 0($t6)        # array[j+1] = array[j]

no_swap:
    # Increment j
    addi $s2, $s2, 1      # j = j + 1
    j inner_loop
    nop
   

outer_increment:
    # Increment i
    addi $s1, $s1, 1      # i = i + 1
    j outer_loop
    nop

end_sort:
    # Print sorted array
    lui $at, 4097 # $a0 = address of array
    nop
    nop
    ori $a0, $at, 0
    li $a1, 10            # $a1 = array size
    jal print_array
    nop
    

    # Exit program
    li $v0, 10            # syscall 10: exit
    nop
    nop
    syscall

# Subroutine to print the array
# Arguments:
#   $a0 - base address of the array
#   $a1 - size of the array
print_array:
    lui $at, 32767
    nop
    nop
    ori $sp, $at, 65524    # Allocate stack space
    nop
    nop
    sw $ra, 4($sp)        # Save return address
    sw $s0, 0($sp)        # Save $s0
    nop
    nop	

    move $s0, $a0         # $s0 = base address of array
    move $t0, $a1         # $t0 = size
    li $t1, 0             # i = 0
    nop
    nop

print_loop:
    # if i >= size, exit loop

    slt $at,$t1,$t0
    nop
    nop
    beq $at, $zero, print_end
    nop

    # Load array[i] into $a0
    sll $t2, $t1, 2       # $t2 = i * 4
    nop
    nop
    add $t3, $s0, $t2     # $t3 = address of array[i]
    nop
    nop
    lw $a0, 0($t3)        # $a0 = array[i]
    nop
    nop

    # Print integer
    li $v0, 1             # syscall 1: print integer
    nop
    nop
    nop
    syscall

    # Print space
    li $a0, 32            # ASCII code for space ' '
    li $v0, 11            # syscall 11: print character
    nop
    nop
    nop
    syscall

    # Increment i
    addi $t1, $t1, 1
    nop
    nop
    j print_loop
    nop

print_end:
    # Print newline
    li $a0, 10            # ASCII code for newline '\n'
    li $v0, 11            # syscall 11: print character
    nop
    nop
    nop
    syscall

    # Restore saved registers and return
    lw $s0, 0($sp)
    lw $ra, 4($sp)
    nop
    nop
    addi $sp, $sp, 8
    nop
    nop
    jr $ra
    nop
