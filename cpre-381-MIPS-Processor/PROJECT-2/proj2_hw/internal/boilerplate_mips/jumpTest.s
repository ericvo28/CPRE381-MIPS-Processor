.data
.text
.globl main
main:
    start:
        addi $t0, $t0, 1
        j loop
        addi $t0, $t0, 1
        j end
    loop:
        addi $t0, $t0, 1
        j end
    end:
        addi $t0, $t0, 1
    halt
