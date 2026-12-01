
.eqv PLAYER_BULLET_COUNT 10
.eqv PLAYER_SHOT_WAIT_TIME 10
.eqv BULLET_MOVEMENT_SPEED 1

.eqv ENEMY_BULLET_COUNT 5

.eqv ENEMY_COUNT 20
.eqv ENEMY_PER_ROW 5
.eqv ENEMY_PER_COL 4
.eqv ENEMY_COL_SPACING 10
.eqv ENEMY_ROW_SPACING 7

.data
bullet_x: 		.byte 0:PLAYER_BULLET_COUNT
bullet_y: 		.byte 0:PLAYER_BULLET_COUNT
bullet_active: 	.byte 0:PLAYER_BULLET_COUNT

enemy_last_shot: .word 0
enemy_bullet_active: .byte 0:ENEMY_BULLET_COUNT
enemy_bullet_x: .byte 0:ENEMY_BULLET_COUNT
enemy_bullet_y: .byte 0:ENEMY_BULLET_COUNT

ENEMY_SHOT_WAIT_TIME: .word 90

.text
check_if_enemy_firing:
enter
	lw $t0, enemy_last_shot
	lw $t1, frame_counter
	sub $t0 $t1 $t0

	lw $t9 ENEMY_SHOT_WAIT_TIME
	blt $t0, $t9, _finish_check_if_enemy_firing
	sw $t1, enemy_last_shot

	jal fire_enemy_bullet

	_finish_check_if_enemy_firing:
leave

fire_enemy_bullet:
enter $s0
	la $a0 enemy_bullet_active
	li $a1 ENEMY_BULLET_COUNT
	jal find_active_bullet

	move $s0 $v0

	bge $s0 ENEMY_BULLET_COUNT _end_fire_e_bullet

	lw $t0 enemy_kill_count
	li $t1 ENEMY_COUNT
	sub $t0 $t1 $t0
	ble $t0 0 _end_fire_e_bullet

	jal get_rand_alive_enemy

	lw $t0 enemy_x
	lw $t1 enemy_y


	muli $t5, $v1, ENEMY_COL_SPACING
	muli $t6, $v0, ENEMY_ROW_SPACING
	add $t0 $t0 $t5
	add $t1 $t1 $t6

	add $t0 $t0 2
	add $t1 $t1 5

	sb $t0 enemy_bullet_x($s0)
	sb $t1 enemy_bullet_y($s0)

	li $t0 1
	sb $t0, enemy_bullet_active($s0)

	_end_fire_e_bullet:
leave $s0

get_rand_alive_enemy:
enter $s0, $s1
	_get_rand_alive_enemy_loop_top:

	li $a1 ENEMY_PER_ROW
	rand_range
	move $s0 $a0

	li $a1 ENEMY_PER_COL
	rand_range
	move $s1 $a0

	muli $t0, $s0, ENEMY_PER_COL
	add $t0 $t0 $s1

	lbu $t7 enemy_active($t0)
	bne $t7 1 _get_rand_alive_enemy_loop_top
	_get_rand_alive_enemy_loop_finish:
	move $v0 $s1
	move $v1 $s0
leave $s0, $s1




check_if_firing:
enter
	jal input_get_keys
	and $t0, $v0, KEY_B

	bne $t0, KEY_B, _finish_check_if_firing

	lw $t0, player_bullet_last_fired
	lw $t1, frame_counter
	sub $t0 $t1 $t0

	blt $t0, PLAYER_SHOT_WAIT_TIME, _finish_check_if_firing
	sw $t1, player_bullet_last_fired

	jal fire_player_bullet

	_finish_check_if_firing:
leave


fire_player_bullet:
enter $s0
	la $a0 bullet_active
	li $a1 PLAYER_BULLET_COUNT
	jal find_active_bullet
	move $s0 $v0

	bge $s0 PLAYER_BULLET_COUNT _end_firebullet

	lw $t0 player_x
	lw $t1 player_y

	la $t2 bullet_x
	add $t2, $t2, $s0

	add $t0, $t0, 2
	sb $t0, ($t2)

	la $t2 bullet_y
	add $t2, $t2, $s0
	sb $t1, ($t2)

	li $t0 1
	la $t1 bullet_active
	add $t1, $t1, $s0
	sb $t0 ($t1)

	lw $t1 player_bullets_left
	dec $t1
	sw $t1 player_bullets_left

	bgt $t1, 0, _end_firebullet
	jal game_over

	_end_firebullet:
leave $s0

find_active_bullet:
enter
	li $t0 0
	_main_loop_findactivebullet:
		bgt $t0, $a1 _end_findactivebullet
	_loop_findactivebullet:
		move $t1, $a0
		add $t1, $t1, $t0
		lbu $t2, ($t1)

		beq $t2, 0, _end_findactivebullet

		inc $t0
		b _main_loop_findactivebullet
	_end_findactivebullet:
		move $v0, $t0
leave

move_enemy_bullets:
enter $s0
	li $s0 0
	_main_loop_move_e_bullets:
		bge $s0, ENEMY_BULLET_COUNT _end_move_e_bullets
	_loop_move_e_bullets:
		lbu $t0 enemy_bullet_active($s0)

		bne $t0 0, _move_bullet_down
		inc $s0
		b _main_loop_move_e_bullets

		_move_bullet_down:
		lbu $t1 enemy_bullet_y($s0)
		add $t1 $t1 BULLET_MOVEMENT_SPEED

		bge $t1 64 _delete_e_bullet
		sb $t1 enemy_bullet_y($s0)

		lbu $a0 enemy_bullet_x($s0)
		move $a1 $t1
		move $a2 $s0
		jal check_if_enemy_bullet_hit_player

		b _do_not_delete_e_bullet

		_delete_e_bullet:
		sb $zero enemy_bullet_active($s0)

		_do_not_delete_e_bullet:
		inc $s0
		b _main_loop_move_e_bullets


	_end_move_e_bullets:
leave $s0

move_player_bullets:
enter $s0
	li $s0 0
	_main_loop_movebullets:
		bge $s0, PLAYER_BULLET_COUNT _end_movebullets
	_loop_movebullets:
		lbu $t0 bullet_active($s0)

		bne $t0 0, _move_bullet_up
		inc $s0
		b _main_loop_movebullets

		_move_bullet_up:
		lbu $t1 bullet_y($s0)
		sub $t1 $t1 BULLET_MOVEMENT_SPEED

		blt $t1 0 _delete_bullet
		sb $t1 bullet_y($s0)

		lbu $a0 bullet_x($s0)
		move $a1 $t1
		move $a3 $s0
		jal check_if_bullet_hit_enemy

		b _do_not_delete_bullet

		_delete_bullet:
		sb $zero bullet_active($s0)

		_do_not_delete_bullet:
		inc $s0
		b _main_loop_movebullets


	_end_movebullets:
leave $s0
