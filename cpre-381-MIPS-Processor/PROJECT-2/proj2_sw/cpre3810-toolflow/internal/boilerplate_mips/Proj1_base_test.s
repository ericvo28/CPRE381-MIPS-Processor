# Proj1_base_test.s
#
# Test program that uses every required arithmetic/logical instruction at least once.
#

.data
message: .asciiz "All tests completed.\n"
data: .word 0

.text
.globl main
main:
    # Load initial values into registers
    addi $t0, $zero, 5       # $t0 = 5
    addi $t1, $zero, 10      # $t1 = 10
    addi $t2, $zero, -15     # $t2 = -15
    addi $t3, $zero, 20      # $t3 = 20

    # Test add instruction
    add $t4, $t0, $t1        # $t4 = $t0 + $t1 = 15

    # Test sub instruction
    sub $t5, $t1, $t0        # $t5 = $t1 - $t0 = 5

    # Test addu (add unsigned)
    addu $t6, $t0, $t3       # $t6 = $t0 + $t3 = 25

    # Test subu (subtract unsigned)
    subu $t7, $t3, $t0       # $t7 = $t3 - $t0 = 15

    # Test addi (add immediate)
    addi $t8, $t0, 100       # $t8 = $t0 + 100 = 105

    # Test addiu (add immediate unsigned)
    addiu $t9, $t0, 100      # $t9 = $t0 + 100 = 105

    # Test and instruction
    and $s0, $t1, $t3        # $s0 = $t1 & $t3

    # Test andi instruction
    andi $s1, $t1, 0xF       # $s1 = $t1 & 0xF

    # Test or instruction
    or $s2, $t1, $t3         # $s2 = $t1 | $t3

    # Test ori instruction
    ori $s3, $t1, 0xF        # $s3 = $t1 | 0xF

    # Test xor instruction
    xor $s4, $t1, $t3        # $s4 = $t1 ^ $t3

    # Test xori instruction
    xori $s5, $t1, 0xF       # $s5 = $t1 ^ 0xF

    # Test nor instruction
    nor $s6, $t1, $t3        # $s6 = ~($t1 | $t3)

    # Test shift left logical (sll)
    sll $s7, $t0, 2          # $s7 = $t0 << 2

    # Test shift right logical (srl)
    srl $k0, $t3, 2          # $k0 = $t3 >> 2

    # Test shift right arithmetic (sra)
    sra $k1, $t2, 2          # $k1 = $t2 >> 2 (arithmetic shift)

    # Test set less than (slt)
    slt $t2, $t0, $t1        # $t2 = ($t0 < $t1) ? 1 : 0

    # Test set less than immediate (slti)
    slti $t3, $t0, 10        # $t3 = ($t0 < 10) ? 1 : 0

    # Test set less than unsigned (sltu)
    sltu $t4, $t0, $t1       # $t4 = ($t0 < $t1) ? 1 : 0 (unsigned)

    # Test set less than immediate unsigned (sltiu)
    sltiu $t5, $t0, 10       # $t5 = ($t0 < 10) ? 1 : 0 (unsigned)

    # Test branch equal (beq)
    beq $t0, $t0, label1     # Should branch
    nop
    # Code that should be skipped
    addi $t0, $zero, 123     # Should be skipped

label1:
    # Test branch not equal (bne)
    bne $t0, $t1, label2     # Should branch
    nop
    # Code that should be skipped
    addi $t0, $zero, 456     # Should be skipped

label2:
    # Test jump instruction
    j label3
    nop

    # Code that should be skipped
    addi $t0, $zero, 192021  # Should be skipped

label3:
    # Code after jump
    sll $zero, $zero, 0      # NOP

    # Test jump and link (jal)
    jal func1

    # Code after function call
    sll $zero, $zero, 0      # NOP

    # Test jump register (jr)
    jal func2
   
    # Should return here
    sll $zero, $zero, 0      # NOP

    # End of main function
    j end
    nop
func1:
    # Function code
    addi $v0, $zero, 1       # $v0 = 1
    jr $ra
    nop
func2:
    # Function code
    addi $v0, $zero, 2       # $v0 = 2
    jr $ra
    nop
end:
    # Test load word (lw) and store word (sw)
    lui $at, 4097
    nop
    nop
    ori $t0, $at, 24            # Load address of data
    nop
    nop
    sw $t1, 0($t0)           # Store $t1 at data
    lw $t2, 0($t0)           # Load from data into $t2

    # Test load upper immediate (lui)
    lui $t3, 0x1234          # $t3 = 0x12340000
    nop
    nop
    # Move instruction (using addu)
    addu $t4, $t3, $zero     # $t4 = $t3

    # End of tests
    halt                      # End the program
