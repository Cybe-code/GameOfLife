.data
steps:  .word 5
seed:   .word 0x000, 0x000, 0x755, 0x054
        .word 0x040, 0x400, 0x505, 0x602
gsa_a:  .space 32
gsa_b:  .space 32
result: .space 32

.text
main:
    la $s0, gsa_a
    la $s1, gsa_b
    la $t0, steps
    lw $s2, 0($t0)
    la $t0, seed
    add $t5, $s0, $zero
    li $t2, 0
    li $t9, 8
copySeed:
    lw $t3, 0($t0)
    sw $t3, 0($t5)
    addi $t0, $t0, 4
    addi $t5, $t5, 4
    addi $t2, $t2, 1
    slt $t4, $t2, $t9
    bne $t4, $zero, copySeed
    li $t1, 0

loopOfSteps:
    beq $t1, $s2, endGame
    li $t2, 0
    li $t3, 0

getCell:
    li $t4, 12
    beq $t2, $t4, addY

    li $t4, 8
    beq $t3, $t4, endStep

isAlive:
    li $t5, 4
    mul $t5, $t3, $t5
    add $t5, $t5, $s0
    lw $t5, 0($t5)

    li $t6, 1
    sllv $t6, $t6, $t2
    and $t6, $t6, $t5
    srlv $s7, $t6, $t2

    jal countNeighbors
    add $t7, $v0, $zero
    li $t8, 0

    bne $s7, $zero, alive_case
    li $t9, 3
    beq $t7, $t9, set_alive
    j write_to_next

alive_case:
    li $t9, 2
    beq $t7, $t9, set_alive
    li $t9, 3
    beq $t7, $t9, set_alive
    j write_to_next

set_alive:
    li $t8, 1

write_to_next:
    li $t9, 4
    mul $t9, $t3, $t9
    add $t9, $t9, $s1
    lw $t5, 0($t9)

    li $t6, 1
    sllv $t6, $t6, $t2
    nor $t6, $t6, $zero
    and $t5, $t5, $t6

    sllv $t8, $t8, $t2
    or $t5, $t5, $t8
    sw $t5, 0($t9)

    addi $t2, $t2, 1
    j getCell

addY:
    addi $t3, $t3, 1
    li $t2, 0
    j getCell

endStep:
    add $t0, $s0, $zero
    add $s0, $s1, $zero
    add $s1, $t0, $zero

    addi $t1, $t1, 1
    j loopOfSteps

countNeighbors:
    li $v0, 0
    li $t4, -1

loop_dy:
    li $t5, -1

loop_dx:
    beq $t4, $zero, check_dx
    j process

check_dx:
    beq $t5, $zero, skip

process:
    add $t6, $t2, $t5
    li $t7, 12
    bltz $t6, fix_x
    slt $t9, $t6, $t7
    beq $t9, $zero, fix_x_over

cont_x:
    add $t8, $t3, $t4
    li $t7, 8
    bltz $t8, fix_y
    slt $t9, $t8, $t7
    beq $t9, $zero, fix_y_over

cont_y:
    li $t9, 4
    mul $t9, $t8, $t9
    add $t9, $s0, $t9
    lw $s3, 0($t9)

    li $s4, 1
    sllv $s4, $s4, $t6
    and $s4, $s4, $s3
    srlv $s4, $s4, $t6
    add $v0, $v0, $s4

skip:
    addi $t5, $t5, 1
    li $t7, 2
    bne $t5, $t7, loop_dx

    addi $t4, $t4, 1
    li $t7, 2
    bne $t4, $t7, loop_dy

    jr $ra

fix_x:
    li $t6, 11
    j cont_x

fix_x_over:
    li $t6, 0
    j cont_x

fix_y:
    li $t8, 7
    j cont_y

fix_y_over:
    li $t8, 0
    j cont_y

endGame:
    la $t0, result
    add $t5, $s0, $zero
    li $t2, 0
    li $t9, 8
copyResult:
    lw $t3, 0($t5)
    sw $t3, 0($t0)
    addi $t5, $t5, 4
    addi $t0, $t0, 4
    addi $t2, $t2, 1
    slt $t4, $t2, $t9
    bne $t4, $zero, copyResult

    jal printGSA

    li $v0, 10
    syscall

printGSA:
    li $t3, 0

print_row:
    li $t2, 0
    sll $t4, $t3, 2

    add $t4, $t4, $s0
    lw $t5, 0($t4)

print_bit:
    srlv $t6, $t5, $t2
    andi $t6, $t6, 1

    li $a0, 46
    beq $t6, $zero, put_char
    li $a0, 35

put_char:
    li $v0, 11
    syscall

    addi $t2, $t2, 1
    li $t9, 12
    slt $t4, $t2, $t9
    bne $t4, $zero, print_bit

    li $a0, 10
    li $v0, 11
    syscall

    addi $t3, $t3, 1
    li $t9, 8
    slt $t4, $t3, $t9
    bne $t4, $zero, print_row

    jr $ra
