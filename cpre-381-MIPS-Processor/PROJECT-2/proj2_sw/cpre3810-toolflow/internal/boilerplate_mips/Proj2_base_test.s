# fibonacci.s
#
# Application that calculates the Fibonacci sequence up to N terms.
# Uses all instructions supported by the pipeline and avoids all hazards.

.data
N:          .word 10              # Number of Fibonacci terms
fib_array:  .space 40             # Space for 10 integers (10 * 4 bytes)
result:     .word 0

.text
.globl main

main:
    # Load N into $s0
    la $t0, N                # Load address of N into $t0
    nop
    nop
    lw $s0, 0($t0)           # Load N into $s0
    nop                     # lw
    nop

    # Load base address of fib_array into $s1
    la $s1, fib_array        # Load address of fib_array into $s1
    nop
    nop

    # Initialize index i to 0 in $t1
    addi $t1, $zero, 0       # i = 0
    nop
    nop

    # Initialize first Fibonacci number fib_array[0] = 0
    addi $t2, $zero, 0       # $t2 = 0
    nop
    nop
    sw $t2, 0($s1)           # Store 0 at fib_array[0]
    nop
    nop

    # Initialize second Fibonacci number fib_array[1] = 1
    addi $t2, $zero, 1       # $t2 = 1
    nop
    nop
    sw $t2, 4($s1)           # Store 1 at fib_array[1]
    nop
    nop

    # Set i = 2
    addi $t1, $zero, 2       # i = 2
    nop
    nop

fib_loop:
    # if i >= N, exit loop
    slt $t3, $t1, $s0        # $t3 = 1 if i < N
    nop
    nop
    beq $t3, $zero, fib_exit
    nop                      # Branch delay slot

    # Load fib_array[i - 1] into $t4
    addi $t5, $t1, -1        # $t5 = i - 1
    nop
    nop
    sll $t6, $t5, 2          # $t6 = (i - 1) * 4
    nop
    nop
    add $t7, $s1, $t6        # $t7 = address of fib_array[i - 1]
    nop
    nop
    lw $t4, 0($t7)           # $t4 = fib_array[i - 1]
    nop                     # lw
    nop

    # Load fib_array[i - 2] into $t5
    addi $t5, $t1, -2        # $t5 = i - 2
    nop
    nop
    sll $t6, $t5, 2          # $t6 = (i - 2) * 4
    nop
    nop
    add $t7, $s1, $t6        # $t7 = address of fib_array[i - 2]
    nop
    nop
    lw $t5, 0($t7)           # $t5 = fib_array[i - 2]
    nop                     # lw
    nop

    # Compute fib_array[i] = fib_array[i - 1] + fib_array[i - 2]
    add $t8, $t4, $t5        # $t8 = fib_array[i - 1] + fib_array[i - 2]
    nop
    nop

    # Store fib_array[i] = $t8
    sll $t6, $t1, 2          # $t6 = i * 4
    nop
    nop
    add $t7, $s1, $t6        # $t7 = address of fib_array[i]
    nop
    nop
    sw $t8, 0($t7)           # Store $t8 at fib_array[i]
    nop
    nop

    # i = i + 1
    addi $t1, $t1, 1
    nop
    nop

    j fib_loop
    nop                      # Branch delay slot

fib_exit:
    # Use 'lui' and 'ori' to set $t9 = 0x12345678
    lui $t9, 0x1234          # Load upper immediate
    nop
    nop
    ori $t9, $t9, 0x5678     # Or immediate
    nop
    nop

    # Use 'sra' to shift $t9 right by 4 bits
    sra $t9, $t9, 4          # Shift right arithmetic by 4 bits
    nop
    nop

    # Store $t9 into 'result' in memory
    la $t0, result           # Load address of result
    nop
    nop
    sw $t9, 0($t0)           # Store $t9 at result
    nop
    nop

    # Load $t9 back from memory into $a0
    lw $a0, 0($t0)           # $a0 = result
    nop                     # lw
    nop

    # Print the result
    li $v0, 1                # syscall 1: print integer
    nop
    nop
    syscall

    # Print newline
    li $a0, 10               # ASCII code for newline '\n'
    nop
    nop
    li $v0, 11               # syscall 11: print character
    nop
    nop
    syscall

    # Initialize i = 0 for printing Fibonacci sequence
    addi $t1, $zero, 0       # i = 0
    nop
    nop

print_loop:
    # if i >= N, exit loop
    slt $t3, $t1, $s0        # $t3 = 1 if i < N
    nop
    nop
    beq $t3, $zero, print_exit
    nop                      # Branch delay slot

    # Load fib_array[i] into $a0
    sll $t6, $t1, 2          # $t6 = i * 4
    nop
    nop
    add $t7, $s1, $t6        # $t7 = address of fib_array[i]
    nop
    nop
    lw $a0, 0($t7)           # $a0 = fib_array[i]
    nop                     # lw
    nop

    # Print integer
    li $v0, 1                # syscall 1: print integer
    nop
    nop
    syscall

    # Print space
    li $a0, 32               # ASCII code for space ' '
    nop
    nop
    li $v0, 11               # syscall 11: print character
    nop
    nop
    syscall

    # i = i + 1
    addi $t1, $t1, 1
    nop
    nop

    j print_loop
    nop                      # Branch delay slot

print_exit:
    # Print newline
    li $a0, 10               # ASCII code for newline '\n'
    nop
    nop
    li $v0, 11               # syscall 11: print character
    nop
    nop
    syscall

    # Exit program
    li $v0, 10               # syscall 10: exit
    nop
    nop
    syscall
