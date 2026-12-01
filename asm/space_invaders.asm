
.text
	j	main

.include "convenience.asm"
.include "display.asm"
.include "sprites.asm"
.include "bullets.asm"
.include "movement.asm"
.include "drawing.asm"
.include "collision.asm"
.include "powerups.asm"
.include "player.asm"
.include "enemy.asm"
.include "game_manager.asm"


.eqv GAME_TICK_MS      16
.eqv FRAMES_TO_SHOW_ROUND_SCREEN 60

.data

sequence_no:	.word 0
game_paused: .word 0
game_start_frame: .word 0
game_over_frame: .word 0

last_frame_time:  .word 0
frame_counter:    .word 0

.text

.globl main
main:
	li	$sp, 0x10012000
	jal set_up_powerup_sprite_array
	jal set_up_powerup_fn_array

_main_loop:
	jal play_current_sequence

	jal display_update_and_clear
	jal	wait_for_next_frame
	b	_main_loop

game_over:
enter
	jal update_score
	li $t0 4
	sw $t0 sequence_no
	lw $t0 frame_counter
	sw $t0 game_over_frame
leave


wait_for_next_frame:
enter	$s0
	lw	$s0, last_frame_time
	_wait_next_frame_loop:
	lw	$a0, HW_FRAME_COUNT
	beq	$a0, $s0, _wait_next_frame_loop

	sw	$a0, last_frame_time

	lw	$t0, frame_counter
	inc	$t0
	sw	$t0, frame_counter
leave	$s0



play_current_sequence:
enter $s0
	lw $s0 sequence_no
	bgt $s0 0 _after_start_screen
		jal show_start_screen
		b _finish_play_current_sequence

	_after_start_screen:
	bgt $s0 1 _after_round_screen
		jal show_current_round_screen
		b _finish_play_current_sequence

	_after_round_screen:
	bgt $s0 3 _go_to_game_over_screen
		jal regular_game_functions
		bge $s0 3 _finish_play_current_sequence
		jal input_get_keys
		beq $v0 0 _finish_play_current_sequence
		li $s0 3
		sw $s0 sequence_no
		lw $t0 frame_counter
		sw $t0 game_start_frame
		b _finish_play_current_sequence

	_go_to_game_over_screen:
		jal show_game_over_screen

	_finish_play_current_sequence:
leave $s0

show_start_screen:
enter
	jal draw_start_screen
	jal input_get_keys
	and $t0, $v0, KEY_B

	bne $t0, KEY_B, _do_not_update_seq_no_to_1
	lw $t0 sequence_no
	inc $t0
	sw $t0 sequence_no

	lw $t1 frame_counter
	sw $t1 last_round_screen_frame

	_do_not_update_seq_no_to_1:
leave

show_current_round_screen:
enter $s0
	lw $t0 frame_counter
	lw $t1 last_round_screen_frame
	sub $t0 $t0 $t1
	move $s0 $t0

	jal draw_round_screen
	ble $s0 FRAMES_TO_SHOW_ROUND_SCREEN _do_not_update_seq_no_to_2

	lw $t0 sequence_no
	inc $t0
	sw $t0 sequence_no

	_do_not_update_seq_no_to_2:
leave $s0

show_game_over_screen:
enter
	jal draw_game_over_screen
	lw $t0 frame_counter
	lw $t1 game_over_frame
	subu $t0 $t0 $t1
	blt $t0 90 _do_not_restart_game
	jal input_get_keys
	and $t0, $v0, KEY_B

	bne $t0, KEY_B, _do_not_restart_game
	li $t0 0
	sw $t0 sequence_no
	jal reset_game
	_do_not_restart_game:
leave

regular_game_functions:
enter
	jal move_player
	jal check_if_firing

	lw $t0 sequence_no
	beq $t0 2 _skip_to_paused_mode

	jal move_player_bullets
	jal move_enemy_bullets
	jal move_enemies

	jal check_if_enemy_firing

	jal check_to_add_powerup
	jal check_if_touching_powerup

	jal check_player_modifications

	_skip_to_paused_mode:

	jal draw_powerup
	jal draw_player
	jal draw_player_lives
	jal draw_bullets_lefts
	jal draw_player_bullets
	jal draw_enemies
	jal draw_enemy_bullets

	jal check_if_won
leave
