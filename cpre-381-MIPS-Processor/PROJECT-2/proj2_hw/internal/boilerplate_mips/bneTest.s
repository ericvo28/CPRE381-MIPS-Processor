
main:
	addi $t0, $0, 0
	addi $t1, $0, 0
	addi $t2, $0, 2
	bne $t0 $t1, exit 
	add $t1, $t1, $t1 
	bne $t1, $t2, exit
	add $t1, $t1, $t1 
exit:
	halt
