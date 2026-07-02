class_name BaseEnemy
extends BaseActor

## Clase base para TODOS los enemigos.
## Implementa un comportamiento simple de perseguir → atacar.
##
## Árbol de nodos esperado:
##   Enemy (CharacterBody2D)
##   ├── CollisionShape2D
##   ├── AnimationPlayer
##   ├── DetectionArea (Area2D)   ← agro range
##   ├── AttackArea (Area2D)      ← rango de ataque
##   └── NavigationAgent2D       ← pathfinding

# ─────────────────────────────────────────────
#  SEÑALES
# ─────────────────────────────────────────────
signal enemy_died(position: Vector2, experience_value: int)

# ─────────────────────────────────────────────
#  PARÁMETROS
# ─────────────────────────────────────────────
@export_group("AI")
@export var detection_radius: float = 150.0
@export var attack_range: float = 30.0
@export var attack_cooldown: float = 1.0
@export var experience_reward: int = 20

# ─────────────────────────────────────────────
#  ESTADO INTERNO
# ─────────────────────────────────────────────
enum EnemyState { IDLE, CHASE, ATTACK, HURT, DEAD }

var _state: EnemyState = EnemyState.IDLE
var _target: Node = null
var _attack_timer: float = 0.0
var _nav_agent: NavigationAgent2D = null
var _sprite: Sprite2D = null


func _ready() -> void:
	super()
	if has_node("NavigationAgent2D"):
		_nav_agent = $NavigationAgent2D
	if has_node("DetectionArea"):
		$DetectionArea.body_entered.connect(_on_body_entered_detection)
		$DetectionArea.body_exited.connect(_on_body_exited_detection)
	if has_node("Sprite2D"):
		_sprite = $Sprite2D


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	_attack_timer = max(0.0, _attack_timer - delta)

	match _state:
		EnemyState.IDLE:
			velocity = velocity.move_toward(Vector2.ZERO, stats.speed * 0.1)
		EnemyState.CHASE:
			_chase_target()
		EnemyState.ATTACK:
			_try_attack()
		EnemyState.HURT:
			pass

	move_and_slide()
	# El sprite base mira a la derecha; se voltea al moverse a la izquierda.
	if _sprite != null and abs(velocity.x) > 1.0:
		_sprite.flip_h = velocity.x < 0


# ─────────────────────────────────────────────
#  IA
# ─────────────────────────────────────────────
func _chase_target() -> void:
	if _target == null or not is_instance_valid(_target):
		_set_state(EnemyState.IDLE)
		return
	
	var distance := global_position.distance_to(_target.global_position)
	
	if distance <= attack_range:
		_set_state(EnemyState.ATTACK)
		return
	
	# Mover hacia el objetivo (con o sin NavigationAgent)
	if _nav_agent != null:
		_nav_agent.target_position = _target.global_position
		var next_pos := _nav_agent.get_next_path_position()
		var dir := (next_pos - global_position).normalized()
		velocity = dir * stats.speed
		facing_direction = dir
	else:
		var dir := (global_position.direction_to(_target.global_position))
		velocity = dir * stats.speed
		facing_direction = dir


func _try_attack() -> void:
	if _target == null or not is_instance_valid(_target):
		_set_state(EnemyState.IDLE)
		return
	
	var distance := global_position.distance_to(_target.global_position)
	if distance > attack_range * 1.2:
		_set_state(EnemyState.CHASE)
		return
	
	velocity = Vector2.ZERO
	
	if _attack_timer <= 0.0:
		_attack_timer = attack_cooldown
		_do_attack()


func _do_attack() -> void:
	"""Sobrescribir en subclases para ataques especiales."""
	if _target and _target.has_method("take_damage"):
		_target.take_damage(stats.attack)


# ─────────────────────────────────────────────
#  DETECCIÓN
# ─────────────────────────────────────────────
func _on_body_entered_detection(body: Node) -> void:
	if body is Player and _target == null:
		_target = body
		_set_state(EnemyState.CHASE)


func _on_body_exited_detection(body: Node) -> void:
	if body == _target:
		_target = null
		_set_state(EnemyState.IDLE)


# ─────────────────────────────────────────────
#  ESTADO
# ─────────────────────────────────────────────
func _set_state(new_state: EnemyState) -> void:
	_state = new_state


# ─────────────────────────────────────────────
#  OVERRIDE BaseActor
# ─────────────────────────────────────────────
func _die() -> void:
	super()
	_set_state(EnemyState.DEAD)
	enemy_died.emit(global_position, experience_reward)
	# Dar experiencia al jugador si existe referencia
	if GameManager.player != null:
		GameManager.player.stats.gain_experience(experience_reward)
	queue_free()
