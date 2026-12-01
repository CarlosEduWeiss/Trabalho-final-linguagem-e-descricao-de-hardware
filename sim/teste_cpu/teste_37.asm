        .data
buf:    .word 0x11223344, 0x8899AABB, 0, 0
res:    .space 400
        .text
main:   lui   $s0, 0x1001
        ori   $s0, $s0, 0x0010
        lui   $t0, 0xDEAD
        ori   $t0, $t0, 0xBEEF
        lui   $t1, 0x1234
        ori   $t1, $t1, 0x5678
        addiu $t2, $zero, -7
        addiu $t3, $zero, 13
        addu  $t4, $t0, $t1
        sw    $t4, 0($s0)
        subu  $t4, $t1, $t0
        sw    $t4, 4($s0)
        and   $t4, $t0, $t1
        sw    $t4, 8($s0)
        or    $t4, $t0, $t1
        sw    $t4, 12($s0)
        xor   $t4, $t0, $t1
        sw    $t4, 16($s0)
        nor   $t4, $t0, $t1
        sw    $t4, 20($s0)
        andi  $t4, $t0, 0xF0F0
        sw    $t4, 24($s0)
        ori   $t4, $t2, 0x8000
        sw    $t4, 28($s0)
        xori  $t4, $t0, 0xFFFF
        sw    $t4, 32($s0)
        sll   $t4, $t0, 7
        sw    $t4, 36($s0)
        srl   $t4, $t0, 9
        sw    $t4, 40($s0)
        sra   $t4, $t0, 9
        sw    $t4, 44($s0)
        sllv  $t4, $t1, $t3
        sw    $t4, 48($s0)
        srlv  $t4, $t0, $t3
        sw    $t4, 52($s0)
        srav  $t4, $t0, $t3
        sw    $t4, 56($s0)
        slt   $t4, $t2, $t3
        sw    $t4, 60($s0)
        sltu  $t4, $t2, $t3
        sw    $t4, 64($s0)
        slti  $t4, $t2, -3
        sw    $t4, 68($s0)
        sltiu $t4, $t3, -1
        sw    $t4, 72($s0)
        multu $t0, $t1
        mfhi  $t4
        sw    $t4, 76($s0)
        mflo  $t4
        sw    $t4, 80($s0)
        multu $t2, $t3
        mfhi  $t4
        sw    $t4, 84($s0)
        mflo  $t4
        sw    $t4, 88($s0)
        divu  $t0, $t3
        mflo  $t4
        sw    $t4, 92($s0)
        mfhi  $t4
        sw    $t4, 96($s0)
        divu  $t0, $t1
        mflo  $t4
        sw    $t4, 100($s0)
        mfhi  $t4
        sw    $t4, 104($s0)
        lui   $s1, 0x1001
        lbu   $t4, 1($s1)
        sw    $t4, 108($s0)
        lbu   $t4, 7($s1)
        sw    $t4, 112($s0)
        lw    $t4, 4($s1)
        sw    $t4, 116($s0)
        sb    $t0, 9($s1)
        lw    $t4, 8($s1)
        sw    $t4, 120($s0)
        addiu $t5, $zero, 0
        beq   $t3, $t3, b1
        addiu $t5, $t5, 100
b1:     addiu $t5, $t5, 1
        bne   $t3, $t3, b2
        addiu $t5, $t5, 2
b2:     bgez  $t2, b3
        addiu $t5, $t5, 4
b3:     bgez  $zero, b4
        addiu $t5, $t5, 200
b4:     blez  $t2, b5
        addiu $t5, $t5, 300
b5:     blez  $t3, b6
        addiu $t5, $t5, 8
b6:     sw    $t5, 124($s0)
        jal   sub1
        sw    $v0, 128($s0)
        la    $t6, sub2
        jalr  $t6
        sw    $v0, 132($s0)
        j     fim
        addiu $t5, $t5, 1000
sub1:   addiu $v0, $zero, 0x77
        jr    $ra
sub2:   addiu $v0, $ra, 0
        jr    $ra
fim:    sw    $t5, 136($s0)
aqui:   j     aqui
