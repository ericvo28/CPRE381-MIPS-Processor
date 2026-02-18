.data
myArray: .word 2, 4, 6, 8, 10  # an array of integers #TA EDIT
.text
.globl main
main:
addi $t1, $t1, 0x7ffffe00 
lw $t2, 0($t1)
add $t1, $t1, $zero 
add $t2, $t1, $zero
sub $t3, $t2, $t1
halt

