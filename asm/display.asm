
.eqv DISPLAY_CTRL 0xFFFF0000
.eqv DISPLAY_KEYS 0xFFFF0004
.eqv DISPLAY_BASE 0xFFFF0008

.eqv DISPLAY_W       64
.eqv DISPLAY_H       64
.eqv DISPLAY_W_SHIFT 6

.eqv COLOR_BLACK   0
.eqv COLOR_RED     1
.eqv COLOR_ORANGE  2
.eqv COLOR_YELLOW  3
.eqv COLOR_GREEN   4
.eqv COLOR_BLUE    5
.eqv COLOR_MAGENTA 6
.eqv COLOR_WHITE   7
.eqv COLOR_DARK    8
.eqv COLOR_NONE    0xFF

.eqv KEY_NONE 0x00
.eqv KEY_U    0x01
.eqv KEY_D    0x02
.eqv KEY_L    0x04
.eqv KEY_R    0x08
.eqv KEY_B    0x10

.data
pat_bang:   .byte 0 0 7 0 0  0 0 7 0 0  0 0 7 0 0  0 0 0 0 0  0 0 7 0 0
pat_quote:  .byte 0 7 0 7 0  0 7 0 7 0  0 0 0 0 0  0 0 0 0 0  0 0 0 0 0
pat_pound:  .byte 0 7 0 7 0  7 7 7 7 7  0 7 0 7 0  7 7 7 7 7  0 7 0 7 0
pat_dollar: .byte 0 7 7 7 0  7 0 7 0 0  0 7 7 7 0  0 0 7 0 7  0 7 7 7 0
pat_percent:.byte 7 0 0 0 7  0 0 0 7 0  0 0 7 0 0  0 7 0 0 0  7 0 0 0 7
pat_and:    .byte 0 7 0 0 0  7 0 7 0 0  0 7 0 0 0  7 0 7 0 7  0 7 0 7 0
pat_apos:   .byte 0 0 7 0 0  0 0 7 0 0  0 0 0 0 0  0 0 0 0 0  0 0 0 0 0
pat_lpar:   .byte 0 0 0 7 0  0 0 7 0 0  0 0 7 0 0  0 0 7 0 0  0 0 0 7 0
pat_rpar:   .byte 0 7 0 0 0  0 0 7 0 0  0 0 7 0 0  0 0 7 0 0  0 7 0 0 0
pat_star:   .byte 0 0 7 0 0  7 0 7 0 7  0 7 7 7 0  0 7 0 7 0  7 0 0 0 7
pat_plus:   .byte 0 0 0 0 0  0 0 7 0 0  0 7 7 7 0  0 0 7 0 0  0 0 0 0 0
pat_comma:  .byte 0 0 0 0 0  0 0 0 0 0  0 0 0 0 0  0 7 0 0 0  7 0 0 0 0
pat_dash:   .byte 0 0 0 0 0  0 0 0 0 0  0 7 7 7 0  0 0 0 0 0  0 0 0 0 0
pat_dot:    .byte 0 0 0 0 0  0 0 0 0 0  0 0 0 0 0  0 0 0 0 0  7 0 0 0 0
pat_fsl:    .byte 0 0 0 0 7  0 0 0 7 0  0 0 7 0 0  0 7 0 0 0  7 0 0 0 0
pat_colon:  .byte 0 0 0 0 0  0 7 0 0 0  0 0 0 0 0  0 7 0 0 0  0 0 0 0 0
pat_semi:   .byte 0 0 0 0 0  0 7 0 0 0  0 0 0 0 0  0 7 0 0 0  7 0 0 0 0
pat_lt:     .byte 0 0 0 7 7  0 7 7 0 0  7 0 0 0 0  0 7 7 0 0  0 0 0 7 7
pat_eq:     .byte 0 0 0 0 0  0 7 7 7 0  0 0 0 0 0  0 7 7 7 0  0 0 0 0 0
pat_gt:     .byte 7 7 0 0 0  0 0 7 7 0  0 0 0 0 7  0 0 7 7 0  7 7 0 0 0
pat_ques:   .byte 0 7 7 7 0  7 0 0 0 7  0 0 0 7 0  0 0 0 0 0  0 0 0 7 0
pat_lsq:    .byte 0 7 7 7 0  0 7 0 0 0  0 7 0 0 0  0 7 0 0 0  0 7 7 7 0
pat_bsl:    .byte 7 0 0 0 0  0 7 0 0 0  0 0 7 0 0  0 0 0 7 0  0 0 0 0 7
pat_rsq:    .byte 0 7 7 7 0  0 0 0 7 0  0 0 0 7 0  0 0 0 7 0  0 7 7 7 0
pat_caret:  .byte 0 0 7 0 0  0 7 0 7 0  0 0 0 0 0  0 0 0 0 0  0 0 0 0 0
pat_under:  .byte 0 0 0 0 0  0 0 0 0 0  0 0 0 0 0  0 0 0 0 0  7 7 7 7 7
pat_lbra:   .byte 0 0 7 7 0  0 0 7 0 0  0 7 0 0 0  0 0 7 0 0  0 0 7 7 0
pat_or:     .byte 0 0 7 0 0  0 0 7 0 0  0 0 7 0 0  0 0 7 0 0  0 0 7 0 0
pat_rbra:   .byte 0 7 7 0 0  0 0 7 0 0  0 0 0 7 0  0 0 7 0 0  0 7 7 0 0
pat_tilde:  .byte 0 7 0 7 0  7 0 7 0 0  0 0 0 0 0  0 0 0 0 0  0 0 0 0 0
pat_at:     .byte 0 7 7 7 0  7 0 0 0 7  7 0 7 7 7  7 0 0 0 0  0 7 7 7 0
pat_back:   .byte 0 7 0 0 0  0 0 7 0 0  0 0 0 7 0  0 0 0 0 0  0 0 0 0 0
pat_A:      .byte 0 7 7 7 0  7 0 0 0 7  7 7 7 7 7  7 0 0 0 7  7 0 0 0 7
pat_B:      .byte 7 7 7 7 0  7 0 0 0 7  7 7 7 7 0  7 0 0 0 7  7 7 7 7 0
pat_C:      .byte 0 7 7 7 0  7 0 0 0 0  7 0 0 0 0  7 0 0 0 0  0 7 7 7 0
pat_D:      .byte 7 7 7 7 0  7 0 0 0 7  7 0 0 0 7  7 0 0 0 7  7 7 7 7 0
pat_E:      .byte 7 7 7 7 7  7 0 0 0 0  7 7 7 0 0  7 0 0 0 0  7 7 7 7 7
pat_F:      .byte 7 7 7 7 7  7 0 0 0 0  7 7 7 0 0  7 0 0 0 0  7 0 0 0 0
pat_G:      .byte 0 7 7 7 0  7 0 0 0 0  7 0 0 7 7  7 0 0 0 7  0 7 7 7 0
pat_H:      .byte 7 0 0 0 7  7 0 0 0 7  7 7 7 7 7  7 0 0 0 7  7 0 0 0 7
pat_I:      .byte 0 7 7 7 0  0 0 7 0 0  0 0 7 0 0  0 0 7 0 0  0 7 7 7 0
pat_J:      .byte 0 7 7 7 0  0 0 7 0 0  0 0 7 0 0  7 0 7 0 0  0 7 0 0 0
pat_K:      .byte 7 0 0 7 0  7 0 7 0 0  7 7 0 0 0  7 0 7 0 0  7 0 0 7 0
pat_L:      .byte 7 0 0 0 0  7 0 0 0 0  7 0 0 0 0  7 0 0 0 0  7 7 7 7 7
pat_M:      .byte 7 0 0 0 7  7 7 0 7 7  7 0 7 0 7  7 0 0 0 7  7 0 0 0 7
pat_N:      .byte 7 0 0 0 7  7 7 0 0 7  7 0 7 0 7  7 0 0 7 7  7 0 0 0 7
pat_O:      .byte 0 7 7 7 0  7 0 0 0 7  7 0 0 0 7  7 0 0 0 7  0 7 7 7 0
pat_P:      .byte 7 7 7 7 0  7 0 0 0 7  7 7 7 7 7  7 0 0 0 0  7 0 0 0 0
pat_Q:      .byte 0 7 7 7 0  7 0 0 0 7  7 0 7 0 7  7 0 0 7 7  0 7 7 7 7
pat_R:      .byte 7 7 7 7 0  7 0 0 0 7  7 7 7 7 7  7 0 0 7 0  7 0 0 0 7
pat_S:      .byte 7 7 7 7 7  7 0 0 0 0  7 7 7 7 7  0 0 0 0 7  7 7 7 7 7
pat_T:      .byte 7 7 7 7 7  0 0 7 0 0  0 0 7 0 0  0 0 7 0 0  0 0 7 0 0
pat_U:      .byte 7 0 0 0 7  7 0 0 0 7  7 0 0 0 7  7 0 0 0 7  0 7 7 7 0
pat_V:      .byte 7 0 0 0 7  7 0 0 0 7  0 7 0 7 0  0 7 0 7 0  0 0 7 0 0
pat_W:      .byte 7 0 0 0 7  7 0 0 0 7  7 0 7 0 7  7 7 0 7 7  7 0 0 0 7
pat_X:      .byte 7 0 0 0 7  0 7 0 7 0  0 0 7 0 0  0 7 0 7 0  7 0 0 0 7
pat_Y:      .byte 7 0 0 0 7  0 7 0 7 0  0 0 7 0 0  0 0 7 0 0  0 0 7 0 0
pat_Z:      .byte 7 7 7 7 7  0 0 0 7 0  0 0 7 0 0  0 7 0 0 0  7 7 7 7 7
pat_0:      .byte 0 7 7 7 0  7 0 0 7 7  7 0 7 0 7  7 7 0 0 7  0 7 7 7 0
pat_1:      .byte 0 0 7 0 0  0 7 7 0 0  0 0 7 0 0  0 0 7 0 0  0 7 7 7 0
pat_2:      .byte 7 7 7 7 7  0 0 0 0 7  7 7 7 7 7  7 0 0 0 0  7 7 7 7 7
pat_3:      .byte 7 7 7 7 0  0 0 0 0 7  0 0 7 7 0  0 0 0 0 7  7 7 7 7 0
pat_4:      .byte 7 0 0 0 7  7 0 0 0 7  7 7 7 7 7  0 0 0 0 7  0 0 0 0 7
pat_5:      .byte 7 7 7 7 7  7 0 0 0 0  7 7 7 7 0  0 0 0 0 7  7 7 7 7 0
pat_6:      .byte 0 7 7 7 0  7 0 0 0 0  7 7 7 7 0  7 0 0 0 7  0 7 7 7 0
pat_7:      .byte 7 7 7 7 7  0 0 0 0 7  0 0 0 7 0  0 0 7 0 0  0 7 0 0 0
pat_8:      .byte 0 7 7 7 0  7 0 0 0 7  0 7 7 7 0  7 0 0 0 7  0 7 7 7 0
pat_9:      .byte 0 7 7 7 0  7 0 0 0 7  0 7 7 7 7  0 0 0 0 7  0 7 7 7 0

ASCII_patterns: .word
	0	 pat_bang pat_quote pat_pound pat_dollar pat_percent pat_and   pat_apos
	pat_lpar pat_rpar pat_star  pat_plus  pat_comma  pat_dash    pat_dot   pat_fsl
Digit_patterns:  .word
	pat_0    pat_1    pat_2     pat_3     pat_4      pat_5       pat_6     pat_7
	pat_8    pat_9    pat_colon pat_semi  pat_lt     pat_eq      pat_gt    pat_ques
	pat_at   pat_A    pat_B     pat_C     pat_D      pat_E       pat_F     pat_G
	pat_H    pat_I    pat_J     pat_K     pat_L      pat_M       pat_N     pat_O
	pat_P    pat_Q    pat_R     pat_S     pat_T      pat_U       pat_V     pat_W
	pat_X    pat_Y    pat_Z     pat_lsq   pat_bsl    pat_rsq     pat_caret pat_under
	pat_back pat_A    pat_B     pat_C     pat_D      pat_E       pat_F     pat_G
	pat_H    pat_I    pat_J     pat_K     pat_L      pat_M       pat_N     pat_O
	pat_P    pat_Q    pat_R     pat_S     pat_T      pat_U       pat_V     pat_W
	pat_X    pat_Y    pat_Z     pat_lbra  pat_or     pat_rbra    pat_tilde 0

.text
.text

input_get_keys:
	lw	$v0, DISPLAY_KEYS
	jr	$ra

display_update_and_clear:
	li	$t0, 1
	sw	$t0, DISPLAY_CTRL
_display_wait_copy:
	lw	$t0, DISPLAY_CTRL
	bne	$t0, $zero, _display_wait_copy
	jr	$ra

display_set_pixel:
	sll	$t0, $a1, DISPLAY_W_SHIFT
	addu	$t0, $t0, $a0
	la	$t1, DISPLAY_BASE
	addu	$t0, $t0, $t1
	sb	$a2, ($t0)
	jr	$ra


display_draw_text:
	sub	$sp, $sp, 16
	sw	$ra, 0($sp)
	sw	$s0, 4($sp)
	sw	$s1, 8($sp)
	sw	$s2, 12($sp)
	move	$s0, $a0
	move	$s1, $a1
	move	$s2, $a2

_draw_text_loop:
	lbu	$t0, ($s2)
	beqz	$t0, _draw_text_exit
	ble	$t0, 32, _draw_text_next
	bge	$t0, 127, _draw_text_next
	sub	$t0, $t0, 32

	la	$t1, ASCII_patterns
	sll	$t0, $t0, 2
	add	$t0, $t0, $t1
	lw	$a2, ($t0)
	beqz	$a2, _draw_text_next

	move	$a0, $s0
	move	$a1, $s1
	jal	display_blit_5x5

_draw_text_next:
	add	$s0, $s0, 6
	inc	$s2
	b	_draw_text_loop

_draw_text_exit:
	lw	$ra, 0($sp)
	lw	$s0, 4($sp)
	lw	$s1, 8($sp)
	lw	$s2, 12($sp)
	add	$sp, $sp, 16
	jr	$ra

display_draw_int:
	addiu	$sp, $sp, -16
	sw	$ra, 0($sp)
	sw	$s0, 4($sp)
	sw	$s1, 8($sp)
	sw	$s2, 12($sp)

	move	$s0, $a0
	move	$s1, $a1
	move	$s2, $a2
	li	$t3, 1
	li	$t4, 10
_draw_int_len:
	divu	$s2, $t3
	mflo	$t1
	sltu	$t2, $t1, $t4
	bne	$t2, $zero, _draw_int_go
	multu	$t3, $t4
	mflo	$t3
	j	_draw_int_len
_draw_int_go:
	addiu	$sp, $sp, -4
	sw	$t3, 0($sp)
_draw_int_loop:
	lw	$t3, 0($sp)
	divu	$s2, $t3
	mfhi	$s2
	mflo	$a2
	la	$t0, Digit_patterns
	sll	$a2, $a2, 2
	addu	$a2, $a2, $t0
	lw	$a2, ($a2)
	move	$a0, $s0
	move	$a1, $s1
	jal	display_blit_5x5
	addiu	$s0, $s0, 6
	lw	$t3, 0($sp)
	li	$t4, 10
	divu	$t3, $t4
	mflo	$t3
	sw	$t3, 0($sp)
	bne	$t3, $zero, _draw_int_loop

	addiu	$sp, $sp, 4
	lw	$ra, 0($sp)
	lw	$s0, 4($sp)
	lw	$s1, 8($sp)
	lw	$s2, 12($sp)
	addiu	$sp, $sp, 16
	jr	$ra


display_blit_5x5:
	sll	$a1, $a1, DISPLAY_W_SHIFT
	add	$a1, $a1, DISPLAY_BASE
	add	$a1, $a1, $a0

	lbu	$t0, 0($a2)
	sb	$t0, 0($a1)
	lbu	$t0, 1($a2)
	sb	$t0, 1($a1)
	lbu	$t0, 2($a2)
	sb	$t0, 2($a1)
	lbu	$t0, 3($a2)
	sb	$t0, 3($a1)
	lbu	$t0, 4($a2)
	sb	$t0, 4($a1)

	lbu	$t0, 5($a2)
	sb	$t0, 64($a1)
	lbu	$t0, 6($a2)
	sb	$t0, 65($a1)
	lbu	$t0, 7($a2)
	sb	$t0, 66($a1)
	lbu	$t0, 8($a2)
	sb	$t0, 67($a1)
	lbu	$t0, 9($a2)
	sb	$t0, 68($a1)

	lbu	$t0, 10($a2)
	sb	$t0, 128($a1)
	lbu	$t0, 11($a2)
	sb	$t0, 129($a1)
	lbu	$t0, 12($a2)
	sb	$t0, 130($a1)
	lbu	$t0, 13($a2)
	sb	$t0, 131($a1)
	lbu	$t0, 14($a2)
	sb	$t0, 132($a1)

	lbu	$t0, 15($a2)
	sb	$t0, 192($a1)
	lbu	$t0, 16($a2)
	sb	$t0, 193($a1)
	lbu	$t0, 17($a2)
	sb	$t0, 194($a1)
	lbu	$t0, 18($a2)
	sb	$t0, 195($a1)
	lbu	$t0, 19($a2)
	sb	$t0, 196($a1)

	lbu	$t0, 20($a2)
	sb	$t0, 256($a1)
	lbu	$t0, 21($a2)
	sb	$t0, 257($a1)
	lbu	$t0, 22($a2)
	sb	$t0, 258($a1)
	lbu	$t0, 23($a2)
	sb	$t0, 259($a1)
	lbu	$t0, 24($a2)
	sb	$t0, 260($a1)

	jr	$ra
