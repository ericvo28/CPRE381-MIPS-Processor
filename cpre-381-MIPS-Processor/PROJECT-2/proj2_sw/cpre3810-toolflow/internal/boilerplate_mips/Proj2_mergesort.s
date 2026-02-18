# Proj2_mergesort.s
#
# Application that sorts an array with N elements using the Mergesort algorithm.
#
#Rand Roman

.data
array:  .word 5, 2, 8, 4, 1, 9, 0, 6, 3, 7  # Array of 10 elements
N:      .word 10                            # Number of elements in the array
temp:   .space 40                           # Temporary array for merging (10 elements * 4 bytes)

.text
.globl main

main:	
	#la $a0, array		# load address of array to $a0 as an argument
	lui $at, 4097
	nop
	nop
	ori $a0, $at, 0
	addi $a1, $zero, 0 	# $a1 = low	
	#la $a2, N
	lui $at 4097
	nop
	nop
	ori $a2, $at, 40
	nop
	nop
	lw $a2, 0($a2)
	nop
	nop 
	addi $a2, $a2, -1	# $a2 = high
	lui $at, 32767
    	nop
    	nop
    	ori $sp, $at, 65532    # initialize $sp for stack opperations
    	nop
    	nop
	jal mergesort		# Go to MergeSort 
	nop
	
	li  $v0, 10		# Done
	nop
	nop
	syscall
	
mergesort: 
	slt $t0, $a1, $a2 	# if low < high then $t0 = 1 else $t0 = 0  
	nop
    	nop
	beq $t0, $zero, return	# if $t0 = 0, go to Return
	nop
	addi, $sp, $sp, -16 	# Make space on stack for 4 items
	nop
    	nop
	sw, $ra, 12($sp)	# save return address
	sw, $a1, 8($sp)	       	# save value of low in $a1
	sw, $a2, 4($sp)        	# save value of high in $a2
	nop
    	nop
	add $s0, $a1, $a2	# mid = low + high
	nop
    	nop
	sra $s0, $s0, 1		# mid = (low + high) / 2
	nop
    	nop
	sw $s0, 0($sp) 		# save value of mid in $s0
	nop
    	nop			
	add $a2, $s0, $zero 	# make high = mid to sort the first half of array
	jal mergesort		# recursive call to MergeSort
	nop
	lw $s0, 0($sp)		# load value of mid that's saved in stack 
	nop
    	nop
	addi $s1, $s0, 1	# store value of mid + 1 in $s1
	nop
    	nop
	add $a1, $s1, $zero 	# make low = mid + 1 to sort the second half of array
	lw $a2, 4($sp) 		# load value of high that's saved in stack
	jal mergesort 		# recursive call to MergeSort
	nop
	lw, $a1, 8($sp) 	# load value of low that's saved in stack
	lw, $a2, 4($sp)  	# load value of high that's saved in stack
	lw, $a3, 0($sp) 	# load value of mid that's saved in stack and pass it to $a3 as an argument for Merge
	jal merge		# Go to Merge 	
	nop
	lw $ra, 12($sp)		# restore $ra from the stack
	nop
	addi $sp, $sp, 16 	# restore stack pointer
	jr  $ra
	nop

return:
	jr $ra 			# return to calling routine
	nop
merge:
	add  $s0, $a1, $zero 	# $s0 = i; i = low
	add  $s1, $a1, $zero 	# $s1 = k; k = low
	addi $s2, $a3, 1  	# $s2 = j; j = mid + 1

while1: 
	#blt  $a3,  $s0, while2	# if mid < i then go to next While loop
	slt $at, $a3, $s0
	nop
	nop
	bne $at, $zero, while2
	nop
	#blt  $a2,  $s2, while2	# if high < j then go to next While loop
	slt $at, $a2, $s2
	nop
	nop
	bne $at, $zero, while2
	nop
	j  if			# if i <= mid && j <=high
	nop
if:
	sll  $t0, $s0, 2	# $t0 = i*4
	nop
    	nop
	add  $t0, $t0, $a0	# add offset to the address of a[0]; now $t2 = address of a[i]
	nop
    	nop
	lw   $t1, 0($t0)	# load the value at a[i] into $t1
	sll  $t2, $s2, 2	# $t1 = j*4
	nop
    	nop
	add  $t2, $t2, $a0	# add offset to the address of a[0]; now $t2 = address of a[j]
	nop
    	nop
	lw   $t3, 0($t2)	# load the value of a[j] into $t3
	nop
    	nop	
	#blt  $t3, $t1, else	# if a[j] < a[i], go to Else
	slt $at, $t3, $t1
	nop
	nop
	bne $at, $zero, else
	nop
	#la   $t4, temp		# Get start address of temp
	lui $at, 4097
	nop
	nop
	ori $t4, $at, 44
	sll  $t5, $s1, 2	# k*4
	nop
    	nop
	add  $t4, $t4, $t5	# $t4 = c[k]; $t4 is address of c[k]
	nop
    	nop
	sw   $t1, 0($t4)	# c[k] = a[i]
	addi $s1, $s1, 1	# k++
	addi $s0, $s0, 1	# i++
	j    while1		# Go to next iteration
	nop
	
else:
	sll  $t2, $s2, 2	# $t1 = j*4
	nop
    	nop
	add  $t2, $t2, $a0	# add offset to the address of a[0]; now $t2 = address of a[j]
	nop
    	nop
	lw   $t3, 0($t2)	# $t3 = whatever is in a[j]	
	#la   $t4, temp		# Get start address of temp
	lui $at, 4097
	nop
	nop
	ori $t4, $at, 44
	sll  $t5, $s1, 2	# k*4
	nop
    	nop
	add  $t4, $t4, $t5	# $t4 = c[k]; $t4 is address of c[k]
	nop
    	nop
	sw   $t3, 0($t4)	# c[k] = a[j]
	addi $s1, $s1, 1	# k++
	addi $s2, $s2, 1	# j++
	j    while1		# Go to next iteration
	nop
while2:
	#blt  $a3, $s0, while3 	# if mid < i
	slt $at, $a3, $s0
	nop
	nop
	bne $at, $zero, while3
	nop
	sll $t0, $s0, 2		# # $t6 = i*4
	nop
    	nop
	add $t0, $a0, $t0	# add offset to the address of a[0]; now $t6 = address of a[i]
	nop
    	nop
	lw $t1, 0($t0)		# load value of a[i] into $t7
	#la  $t2, temp		# Get start address of temp
	lui $at, 4097
	nop
	nop
	ori $t4, $at, 44
	sll $t3, $s1, 2         # k*4
	nop
    	nop
	add $t3, $t3, $t2	# $t5 = c[k]; $t4 is address of c[k]
	nop
    	nop
	sw $t1, 0($t3) 		# saving $t7 (value of a[i]) into address of $t5, which is c[k]
	addi $s1, $s1, 1   	# k++
	addi $s0, $s0, 1   	# i++
	j while2		# Go to next iteration
	nop
	

while3:
	#blt  $a2,  $s1, for_initializer	#if high < j then go to For loop
	slt $at, $a2, $s2
	nop
	nop
	bne $at, $zero, for_initializer
	nop
	sll $t2, $s2, 2    	# $t6 = j*4
	nop
    	nop
	add $t2, $t2, $a0  	# add offset to the address of a[0]; now $t6 = address of a[j]
	nop
    	nop	
	lw $t3, 0($t2)     	# $t7 = value in a[j]
	#la  $t4, temp		# Get start address of temp
	lui $at, 4097
	nop
	nop
	ori $t4, $at, 44
	sll $t5, $s1, 2	   	# k*4
	nop
    	nop
	add $t4, $t4, $t5  	# $t5 = c[k]; $t4 is address of c[k]
	nop
    	nop
	sw $t3, 0($t4)     	# $t4 = c[k]; $t4 is address of c[k]
	addi $s1, $s1, 1   	# k++
	addi $s2, $s2, 1   	# j++
	j while3		# Go to next iteration
	nop
	
for_initializer:
	add  $t0, $a1, $zero	# initialize $s5 to low for For loop
	addi $t1, $a2, 1 	# initialize $t3 to high+1 for For loop
	#la   $t4, temp		# load the address of temp array
	lui $at, 4097
	nop
	nop
	ori $t4, $at, 44	
	j    for
	nop
for:
	slt $t7, $t0, $t1  	# $t7 = 1 if $s5 < $s2
	nop
    	nop
	beq $t7, $zero, sort_end# if $t7 = 0, go to sortEnd
	nop
	sll $t2, $t0, 2   	# $s5 * 4 to get the offset
	nop
    	nop
	add $t3, $t2, $a0	# add the offset to the address of a => a[$t3]
	add $t5, $t2, $t4	# add the offset to the address of temp => temp[$t5]
	nop
    	nop
	lw  $t6, 0($t5)		# loads value of c[i] into $t6
	nop
    	nop
	sw $t6, 0($t3)   	# save the value at c[$t0] to a[$t0]; a[i] = c[i]
	addi $t0, $t0, 1 	# increment $t0 by 1 for the i++ part of For loop
	j for 			# Go to next iteration
	nop

sort_end:
	jr $ra			# return to calling routine	
	nop

# Subroutine to print the array
# Arguments:
#   $a0 - base address of the array
#   $a1 - size of the array
print_array:
    addi $sp, $sp, -12
    sw $ra, 0($sp)        # Save return address
    sw $s0, 4($sp)        # Save $s0
    nop
    nop	

    move $s0, $a0         # $s0 = base address of array
    move $t0, $a1         # $t0 = size
    li $t1, 0             # i = 0
    nop
    nop

print_loop:
    # if i >= size, exit loop

    slt $at,$t1,$t0
    nop
    nop
    beq $at, $zero, print_end
    nop

    # Load array[i] into $a0
    sll $t2, $t1, 2       # $t2 = i * 4
    nop
    nop
    add $t3, $s0, $t2     # $t3 = address of array[i]
    nop
    nop
    lw $a0, 0($t3)        # $a0 = array[i]
    nop
    nop

    # Print integer
    li $v0, 1             # syscall 1: print integer
    nop
    nop
    nop
    syscall

    # Print space
    li $a0, 32            # ASCII code for space ' '
    li $v0, 11            # syscall 11: print character
    nop
    nop
    nop
    syscall

    # Increment i
    addi $t1, $t1, 1
    nop
    nop
    j print_loop
    nop

print_end:
    # Print newline
    li $a0, 10            # ASCII code for newline '\n'
    li $v0, 11            # syscall 11: print character
    nop
    nop
    nop
    syscall

    # Restore saved registers and return
    lw $s0, 4($sp)
    lw $ra, 0($sp)
    nop
    nop
    addi $sp, $sp, 12
    nop
    nop
    jr $ra
    nop

