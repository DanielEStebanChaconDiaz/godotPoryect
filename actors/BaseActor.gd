class_name BaseActor
extends CharacterBody2D

## Clase base para TODOS los actores del juego.
## Jugador, enemigos y NPCs heredan de aquí.

# --- Señales ---
signal health_changed(current: int, maximum: int)
signal died()

# --- Stats ---
@export var stats: CharacterStats

# --- Estado interno ---
var current_health: int
var current_mana: int
var is_dead: bool = false

# Dirección a la que mira el actor (para sprites y hitboxes)
var facing_direction: Vector2 = Vector2.DOWN


func _ready() -> void:
	if stats == null:
		push_warning("%s no tiene CharacterStats asignado." % name)
		return
	current_health = stats.max_health
	current_mana = stats.max_mana


# ─────────────────────────────────────────────
#  SALUD
# ─────────────────────────────────────────────
func take_damage(amount: int) -> void:
	if is_dead:
		return
	var actual := max(0, amount - stats.defense)

	# Aplicar modificador de habilidad de nacimiento si existe
	var birth_skill: BirthSkillData = BirthSkillSystem.player_birth_skill
	if birth_skill != null and self is Player:
		var mult := 1.0 + birth_skill.mod_damage_taken_mult
		actual = int(actual * max(0.0, mult))

	current_health = max(0, current_health - actual)
	health_changed.emit(current_health, stats.max_health)
	if current_health == 0:
		_die()

func heal(amount: int) -> void:
	current_health = min(stats.max_health, current_health + amount)
	health_changed.emit(current_health, stats.max_health)

func _die() -> void:
	is_dead = true
	died.emit()


# ─────────────────────────────────────────────
#  MANÁ
# ─────────────────────────────────────────────
func use_mana(amount: int) -> bool:
	"""Devuelve false si no hay maná suficiente."""
	if current_mana < amount:
		return false
	current_mana -= amount
	return true

func restore_mana(amount: int) -> void:
	current_mana = min(stats.max_mana, current_mana + amount)


# ─────────────────────────────────────────────
#  UTILIDADES
# ─────────────────────────────────────────────
func is_alive() -> bool:
	return not is_dead

func get_health_percent() -> float:
	if stats == null:
		return 0.0
	return float(current_health) / float(stats.max_health)
