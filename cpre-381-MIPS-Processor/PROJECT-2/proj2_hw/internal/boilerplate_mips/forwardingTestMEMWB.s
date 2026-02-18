.data
.text
.globl main
main:
    addi $1, $0, 1
    add $1, $1, $1  
    add $0, $0, $0
    add $2, $1, $1   
    add $0, $0, $0
    add $3, $2, $2 
    add $0, $0, $0
    add $4, $3, $3   
    add $0, $0, $0
    add $5, $4, $4  
    add $0, $0, $0
    add $6, $5, $5  
    add $0, $0, $0
    add $7, $6, $6
    add $0, $0, $0   
    add $8, $7, $7
    halt
