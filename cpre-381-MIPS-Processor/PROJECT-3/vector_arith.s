# vector_arith_no_mul.s
# Add two arrays and then compute some dependent arithmetic without using 'mul'

.data
N: .word 100
A: .word 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47,48,49,50,51,52,53,54,55,56,57,58,59,60,61,62,63,64,65,66,67,68,69,70,71,72,73,74,75,76,77,78,79,80,81,82,83,84,85,86,87,88,89,90,91,92,93,94,95,96,97,98,99,100
B: .word 5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5
C: .space 400

.text
.globl main
main:
    la $t0, N
    lw $t1, 0($t0)  # t1 = N

    la $s0, A       # base of A
    la $s1, B       # base of B
    la $s2, C       # base of C

    addi $t2, $zero, 0

loop:
    slt $at, $t2, $t1
    beq $at, $zero, done

    lw $t3, 0($s0)  # load A[i]
    lw $t4, 0($s1)  # load B[i]

    add $t5, $t3, $t4  # C[i] = A[i] + B[i]
    nop
    nop
    sw $t5, 0($s2)
    nop
    nop

    # Some extra arithmetic to test hardware hazard resolution
    addi $t6, $t5, 10

    # Emulate multiplication: $t7 = $t6 * $t3
    addi $t7, $zero, 0    # Initialize product accumulator
    add $t8, $t3, $zero   # Counter = $t3
mul_loop:
    beq $t8, $zero, end_mul  # Exit when counter reaches zero
    add $t7, $t7, $t6        # Accumulate product
    addi $t8, $t8, -1        # Decrement counter
    j mul_loop
end_mul:

    sub $t8, $t7, $t4  # $t8 = $t7 - $t4

    # Move to next iteration
    addi $s0, $s0, 4
    addi $s1, $s1, 4
    addi $s2, $s2, 4
    addi $t2, $t2, 1
    j loop

done:
    halt


