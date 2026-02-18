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
    
    

    ori $t0, $t0, 40
    
    

    lw $t0, 0($t0)        # $t0 = N

    # Load base address of the array into $s0
    lui $s0, 4097         # $s0 = base address of array

    # BubbleSort Algorithm
    # Outer loop: for i = 0 to N-1
    addi $s1, $zero, 0    # i = 0
    
    


outer_loop:
    # if i >= N-1, exit outer loop
    add $t1, $s1, $zero   # $t1 = i
    
    
    addi $t2, $t0, -1     # $t2 = N - 1
    
    
    slt $at, $t1, $t2

    beq $at, $zero, end_sort
    

    # Inner loop: for j = 0 to N - i - 1
    addi $s2, $zero, 0    # j = 0

inner_loop:
    # if j >= N - i - 1, exit inner loop
    sub $t3, $t0, $s1     # $t3 = N - i
    
    

    addi $t3, $t3, -1     # $t3 = N - i - 1
    
    
    
    slt $at, $s2, $t3
    

    beq $at, $zero, outer_increment
    

    # Load array[j] into $t4
    sll $t5, $s2, 2       # $t5 = j * 4 (word size)
    
    

    add $t5, $t5, $s0     # $t5 = address of array[j]
    
    

    lw $t4, 0($t5)        # $t4 = array[j]

    # Load array[j+1] into $t6
    addi $t6, $s2, 1      # $t6 = j + 1
    
    

    sll $t6, $t6, 2       # $t6 = (j + 1) * 4
    
    

    add $t6, $t6, $s0     # $t6 = address of array[j+1]
    
    

    lw $t7, 0($t6)        # $t7 = array[j+1]
    
    

    # Compare array[j] and array[j+1]
    sub $t8, $t4, $t7     # $t8 = array[j] - array[j+1]
    
    
    slti $t9, $t8, 1
    

    bne $t9, $zero, no_swap
    
    
  #  blez $t8, no_swap     # If array[j] <= array[j+1], no swap needed

    # Swap array[j] and array[j+1]
    sw $t7, 0($t5)        # array[j] = array[j+1]
    sw $t4, 0($t6)        # array[j+1] = array[j]

no_swap:
    # Increment j
    addi $s2, $s2, 1      # j = j + 1
    j inner_loop
    
   

outer_increment:
    # Increment i
    addi $s1, $s1, 1      # i = i + 1
    j outer_loop
    

end_sort:
    # Print sorted array
    lui $at, 4097 # $a0 = address of array
    
    
    ori $a0, $at, 0
    li $a1, 10            # $a1 = array size
    jal print_array
    
    

    # Exit program
    li $v0, 10            # syscall 10: exit
    
    
    syscall

# Subroutine to print the array
# Arguments:
#   $a0 - base address of the array
#   $a1 - size of the array
print_array:
    lui $at, 32767
    
    
    ori $sp, $at, 65524    # Allocate stack space
    
    
    sw $ra, 4($sp)        # Save return address
    sw $s0, 0($sp)        # Save $s0
    
    	

    move $s0, $a0         # $s0 = base address of array
    move $t0, $a1         # $t0 = size
    li $t1, 0             # i = 0
    
    

print_loop:
    # if i >= size, exit loop

    slt $at,$t1,$t0

    beq $at, $zero, print_end
    

    # Load array[i] into $a0
    sll $t2, $t1, 2       # $t2 = i * 4
    
    
    add $t3, $s0, $t2     # $t3 = address of array[i]
    
    
    lw $a0, 0($t3)        # $a0 = array[i]
    
    

    # Print integer
    li $v0, 1             # syscall 1: print integer
    
    
    
    syscall

    # Print space
    li $a0, 32            # ASCII code for space ' '
    li $v0, 11            # syscall 11: print character
    
    
    
    syscall

    # Increment i
    addi $t1, $t1, 1
    
    
    j print_loop
    

print_end:
    # Print newline
    li $a0, 10            # ASCII code for newline '\n'
    li $v0, 11            # syscall 11: print character
    
    
    
    halt

    # Restore saved registers and return
    lw $s0, 0($sp)
    lw $ra, 4($sp)
    
    
    addi $sp, $sp, 8
    
    
    jr $ra
    
