# Proj2_mergesort.s
#
# Application that sorts an array with N elements using the Mergesort algorithm.
#

.data
array:  .word 5, 2, 8, 4, 1, 9, 0, 6, 3, 7  # Array of 10 elements
N:      .word 10                            # Number of elements in the array
temp:   .space 40                           # Temporary array for merging (10 elements * 4 bytes)

.text
.globl main

main:
    # Load array size into $t0
    lui $t0, %hi(N)
    nop                     # $t0
    ori $t0, $t0, %lo(N)
    nop                     # $t0
    lw $t0, 0($t0)          # $t0 = N
    nop                     # lw
    nop

    # Load base address of the array into $a0
    lui $a0, %hi(array)
    nop                     # $a0
    ori $a0, $a0, %lo(array)
    nop

    # Load base address of temp array into $a1
    lui $a1, %hi(temp)
    nop                     # $a1
    ori $a1, $a1, %lo(temp)
    nop

    # Call Mergesort
    addi $a2, $zero, 0      # left = 0
    nop                     # immediate
    addi $a3, $t0, -1       # right = N - 1
    nop                     # $t0
    nop
    jal mergesort

    # Print sorted array
    lui $a0, %hi(array)
    nop                     # Data hazard: $a0 is not ready
    ori $a0, $a0, %lo(array)
    nop
    li $a1, 10              # $a1
    nop                     # immediate 
    jal print_array

    # Exit program
    li $v0, 10              # syscall 10: exit
    nop                     # immediate
    syscall

# Mergesort subroutine
# Arguments:
#   $a0 - base address of the array
#   $a1 - base address of the temp array
#   $a2 - left index
#   $a3 - right index
mergesort:
    # Base case: if left >= right, return
    bge $a2, $a3, merge_exit

    # Calculate middle index
    add $t0, $a2, $a3       # $t0 = left + right
    nop                     # $t0
    sra $t0, $t0, 1         # $t0 = (left + right) / 2
    nop                     # $t0

    # Recursively sort left half
    addi $a3, $t0, 0        # right = middle
    nop                     # $t0
    jal mergesort

    # Recursively sort right half
    addi $a2, $t0, 1        # left = middle + 1
    nop                     # $t0
    jal mergesort

    # Merge two halves
    add $a2, $zero, $t0     # left = original left
    nop                     # $t0
    add $a3, $zero, $t0     # middle
    nop                     # $t0
    addi $t1, $t0, 1        # right half start
    nop                     # $t0 
    jal merge

merge_exit:
    jr $ra

# Merge subroutine
# Arguments:
#   $a0 - base address of the array
#   $a1 - base address of the temp array
#   $a2 - left index
#   $a3 - middle index
#   $t1 - start of the right half
merge:
    # Initialize indices
    move $t2, $a2           # i = left
    nop                     # $t2
    move $t3, $t1           # j = right half start
    nop                     # $t3
    add $t4, $a2, $zero     # k = left (for temp array)
    nop                     # $t4

merge_loop:
    # Compare elements from the two halves
    bge $t2, $a3, right_remaining
    nop                     # branch delay
    bge $t3, $t1, left_remaining
    nop                     # branch delay

    # Load array[i] into $t5
    sll $t6, $t2, 2         # $t6 = i * 4 (word size)
    nop                     # $t6
    add $t6, $t6, $a0       # $t6 = address of array[i]
    nop                     # $t6
    lw $t5, 0($t6)          # $t5 = array[i]
    nop                     # lw
    nop

    # Load array[j] into $t7
    sll $t8, $t3, 2         # $t8 = j * 4
    nop                     # $t8
    add $t8, $t8, $a0       # $t8 = address of array[j]
    nop                     # $t8
    lw $t7, 0($t8)          # $t7 = array[j]
    nop                     # lw
    nop

    # If array[i] <= array[j]
    ble $t5, $t7, copy_left
    nop                     # branch delay

    # Copy array[j] to temp[k]
    sll $t9, $t4, 2         # $t9 = k * 4
    nop                     # $t9
    add $t9, $t9, $a1       # $t9 = address of temp[k]
    nop                     # $t9
    sw $t7, 0($t9)          # temp[k] = array[j]
    nop                     # store after dependent
    addi $t3, $t3, 1        # j++
    nop                     # $t3
    j merge_continue
    nop                     # branch delay

copy_left:
    # Copy array[i] to temp[k]
    sll $t9, $t4, 2         # $t9 = k * 4
    nop                     # $t9
    add $t9, $t9, $a1       # $t9 = address of temp[k]
    nop                     # $t9
    sw $t5, 0($t9)          # temp[k] = array[i]
    nop                     # store after dependent
    addi $t2, $t2, 1        # i++
    nop                     # $t2

merge_continue:
    addi $t4, $t4, 1        # k++
    nop                     # $t4
    j merge_loop
    nop                     # branch delay

left_remaining:
    # Copy remaining elements from the left half
    sll $t9, $t4, 2
    nop                     # $t9
    add $t9, $t9, $a1
    nop                     # $t9
    sw $t5, 0($t9)
    nop                     # Data hazard: store after dependent instruction
    addi $t2, $t2, 1
    nop                     # $t2
    addi $t4, $t4, 1
    nop                     # $t4
    blt $t2, $a3, left_remaining
    nop                     # branch delay

right_remaining:
    # Copy remaining elements from the right half
    sll $t9, $t4, 2
    nop                     # $t9
    add $t9, $t9, $a1
    nop                     # $t9
    sw $t7, 0($t9)
    nop                     # store after dependent
    addi $t3, $t3, 1
    nop                     # $t3
    addi $t4, $t4, 1
    nop                     # $t4
    blt $t3, $t1, right_remaining
    nop                     # branch delay

    jr $ra
