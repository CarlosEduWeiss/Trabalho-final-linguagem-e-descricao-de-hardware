
.eqv PLAYER_X_LBOUND	2
.eqv PLAYER_X_UBOUND	57
.eqv PLAYER_Y_LBOUND	46
.eqv PLAYER_Y_UBOUND	52


.data
ENEMY_MOVEMENT_SPEED: .word 15
enemy_direction: .word 1
enemy_last_moved: .word 0

.text
move_player:
enter
	jal input_get_keys

	and $t0, $v0, KEY_L
	and $t1, $v0, KEY_R
	and $t2, $v0, KEY_U
	and $t3, $v0, KEY_D

	_check_key_l_pressed:
	bne $t0, KEY_L, _check_key_r_pressed
	jal move_player_left
	_check_key_r_pressed:
	bne $t1, KEY_R, _check_key_u_pressed
	jal move_player_right
	_check_key_u_pressed:
	bne $t2, KEY_U, _check_key_d_pressed
	jal move_player_up
	_check_key_d_pressed:
	bne $t3, KEY_D, _finish_check_move_player
	jal move_player_down

	_finish_check_move_player:

	jal check_player_in_bounds
leave

move_player_left:
enter
	lw $t0, player_x
	dec $t0
	sw $t0, player_x
leave

move_player_right:
enter
	lw $t0, player_x
	inc $t0
	sw $t0, player_x
leave

move_player_down:
enter
	lw $t0, player_y
	inc $t0
	sw $t0, player_y
leave

move_player_up:
enter
	lw $t0, player_y
	dec $t0
	sw $t0, player_y
leave

check_player_in_bounds:
enter
	lw $t0, player_x
	lw $t1, player_y

	li $t2, PLAYER_X_LBOUND
	li $t3, PLAYER_X_UBOUND
	li $t4, PLAYER_Y_LBOUND
	li $t5, PLAYER_Y_UBOUND

	_check_x_l_bound:
	bgt $t0, PLAYER_X_LBOUND, _check_x_u_bound
	sw $t2, player_x
	b _check_y_l_bound
	_check_x_u_bound:
	blt $t0 PLAYER_X_UBOUND _check_y_l_bound
	sw $t3, player_x

	_check_y_l_bound:
	bgt $t1, PLAYER_Y_LBOUND, _check_y_u_bound
	sw $t4, player_y
	b _finish
	_check_y_u_bound:
	blt $t1, PLAYER_Y_UBOUND, _finish
	sw $t5, player_y

	_finish:
leave


move_enemies:
enter



	lw $t3 enemy_last_moved
	lw $t4 frame_counter
	sub $t3 $t4 $t3

	lw $t9 ENEMY_MOVEMENT_SPEED
	blt $t3 $t9, _dont_move_enemies
	sw $t4 enemy_last_moved


	lw $t0 enemy_x

	li $t1 ENEMY_PER_ROW
	dec $t1
	muli $t1, $t1, ENEMY_COL_SPACING
	add $t1 $t1 $t0
	lw $t2 enemy_direction

	bne $t2 1 _check_if_enemy_touching_left_side
	bgt $t1 PLAYER_X_UBOUND, _move_e_down
	_check_if_enemy_touching_left_side:
	bne $t2 -1 _skip_enemy_side_check
	blt $t0 PLAYER_X_LBOUND, _move_e_down

	_skip_enemy_side_check:

	beq $t2, 1, _move_e_right
	_move_e_left:
	dec $t0
	b _finish_move_e

	_move_e_right:
	inc $t0

	_finish_move_e:
	sw $t0 enemy_x
	b _dont_move_enemies

	_move_e_down:


	lw $t0 enemy_y
	li $t1, ENEMY_PER_ROW
	dec $t1
	muli $t1, $t1, ENEMY_ROW_SPACING
	add $t1, $t1, 5
	add $t1 $t1 $t0

	bgt $t1 PLAYER_Y_UBOUND _its_not_okay_to_move_enemy_down

	_its_okay_to_move_enemy_down:
	inc $t0
	sw $t0 enemy_y
	_its_not_okay_to_move_enemy_down:
	muli $t2, $t2, -1
	sw $t2 enemy_direction

	_dont_move_enemies:
leave
