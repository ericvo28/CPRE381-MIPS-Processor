.data
.text
.globl main
main:
    j Test1a
    addiu $t0, $0, 1
    Test1b:
    addiu $t0, $0, 1
    jr $ra
    addiu $t0, $0, 1
    Test1a:
    addiu $t0, $0, 1
    jal Test1b
    addiu $t0, $0, 1
    halt
