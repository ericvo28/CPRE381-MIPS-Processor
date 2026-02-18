
main:
	addi $t0, $0, 0
	addi $t1, $0, 0
	addi $t2, $0, 2
	#Start test
	beq $t1, $t2, exit 
	add $t1, $t1, $t1 
	beq $t0 $t1, exit 
	add $t1, $t1, $t1 
exit:
	halt
