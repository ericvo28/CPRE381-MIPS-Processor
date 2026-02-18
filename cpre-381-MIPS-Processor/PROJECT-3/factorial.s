# factorial_no_mul.s
# Compute factorial of a number stored in memory and store the result back

.data
num: .word 12
res: .word 0

.text
.globl main
main:
    la $t0, num      # Load address of num
    #lui $at, 4097
    #ori $t0, $at, 0
    lw $t1, 0($t0)   # t1 = n

    la $t2, res      # t2 = address of res
    #lui $at, 4097
    #ori $t2, $at, 0
    addi $t3, $zero, 1  # result = 1

loop:
    beq $t1, $zero, done   # if n == 0, jump to done
    # Emulate multiplication: result *= n
    addi $t4, $zero, 0     # t4 = 0 (temporary result accumulator)
    add $t5, $t1, $zero    # t5 = n (counter for addition loop)

mul_loop:
    beq $t5, $zero, end_mul_loop  # if counter == 0, end multiplication loop
    add $t4, $t4, $t3             # t4 += result
    addi $t5, $t5, -1             # counter--
    j mul_loop

end_mul_loop:
    add $t3, $t4, $zero           # result = t4

    addi $t1, $t1, -1             # n--
    j loop
done:
    sw $t3, 0($t2)  # Store result in res
    halt


