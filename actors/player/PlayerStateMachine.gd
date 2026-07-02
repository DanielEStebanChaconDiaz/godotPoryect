class_name PlayerStateMachine
extends Node

## Máquina de estados finita (FSM) para el jugador.
## Cada estado es un objeto independiente fácil de extender.

enum State {
	IDLE,
	MOVING,
	ATTACKING,
	ROLLING,  # dodge roll
	HURT,
	DEAD,
	INTERACTING,
}

var current_state: State = State.IDLE
var previous_state: State = State.IDLE

# Referencia al jugador que contiene esta FSM
var player: Node


func _init(p_player: Node) -> void:
	player = p_player


func transition_to(new_state: State) -> void:
	if new_state == current_state:
		return
	previous_state = current_state
	_exit_state(current_state)
	current_state = new_state
	_enter_state(new_state)


func _enter_state(state: State) -> void:
	match state:
		State.IDLE:
			pass
		State.MOVING:
			pass
		State.ATTACKING:
			player._start_attack()
		State.ROLLING:
			player._start_roll()
		State.HURT:
			player._play_hurt()
		State.DEAD:
			player._play_death()
		State.INTERACTING:
			pass


func _exit_state(state: State) -> void:
	match state:
		State.ATTACKING:
			player._end_attack()
		State.ROLLING:
			player._end_roll()
		_:
			pass


func get_state_name() -> String:
	return State.keys()[current_state]
