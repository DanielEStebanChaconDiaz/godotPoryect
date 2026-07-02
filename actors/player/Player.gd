class_name Player
extends BaseActor

## ╔══════════════════════════════════════════╗
## ║           PLAYER CONTROLLER              ║
## ║  Top-down 2D · Combate en tiempo real    ║
## ╚══════════════════════════════════════════╝
##
## Árbol de nodos esperado:
##   Player (CharacterBody2D)
##   ├── CollisionShape2D
##   ├── AnimationPlayer          ← anima sprites
##   ├── HitboxManager            ← hijo con las hitboxes de ataque
##   ├── HurtBox (Area2D)         ← recibe daño
##   ├── InteractionArea (Area2D) ← detecta interactuables
##   └── PlayerStateMachine (Node)

# ─────────────────────────────────────────────
#  SEÑALES
# ─────────────────────────────────────────────
signal interacted(target: Node)

# ─────────────────────────────────────────────
#  PARÁMETROS EXPORTADOS
# ─────────────────────────────────────────────
@export_group("Movement")
@export var roll_speed_multiplier: float = 2.2
@export var roll_duration: float = 0.35

@export_group("Combat")
@export var attack_cooldown: float = 0.45
@export var attack_damage: int = 0  ## 0 = usa stats.attack

# ─────────────────────────────────────────────
#  NODOS HIJOS  (se asignan en _ready)
# ─────────────────────────────────────────────
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hitbox_manager: Node2D = $HitboxManager
@onready var interaction_area: Area2D = $InteractionArea
# state_machine se crea programáticamente en _ready() porque requiere pasar
# la referencia al jugador vía _init(player).
var state_machine: PlayerStateMachine

# ─────────────────────────────────────────────
#  ESTADO INTERNO
# ─────────────────────────────────────────────
var _input_vector: Vector2 = Vector2.ZERO
var _attack_timer: float = 0.0
var _can_attack: bool = true
var _is_rolling: bool = false
var _roll_timer: float = 0.0
var _roll_direction: Vector2 = Vector2.DOWN
var _interactable_in_range: Node = null


# ══════════════════════════════════════════════
#  GODOT CALLBACKS
# ══════════════════════════════════════════════
func _ready() -> void:
	super()  # Inicializa stats desde BaseActor
	stats = stats.duplicate()  # nunca mutar el CharacterStats.tres compartido de la escena
	GameManager.register_player(self)
	state_machine = PlayerStateMachine.new(self)
	add_child(state_machine)

	# Conectar hurtbox si existe
	if has_node("HurtBox"):
		$HurtBox.area_entered.connect(_on_hurtbox_hit)

	# Conectar área de interacción si existe
	if has_node("InteractionArea"):
		$InteractionArea.area_entered.connect(_on_interactable_entered)
		$InteractionArea.area_exited.connect(_on_interactable_exited)

	# Sistema de skills
	var skill_system = PlayerSkillSystem.new()
	skill_system.init(stats)
	add_child(skill_system)

	# Sistema de inventario
	var inventory_system = InventorySystem.new()
	inventory_system.init(self)
	add_child(inventory_system)

	# Si venimos de otra escena (ej. viajar a asediar un castillo y volver),
	# restauramos el progreso guardado por _exit_tree(). Si no, es la entrada
	# inicial al mundo tras la creación de personaje.
	if GameManager.has_player_snapshot():
		GameManager.restore_player_snapshot(self)
	else:
		CharacterCreationManager.apply_creation_to_player(self)
		inventory_system.add_item(ItemDatabase.get_item("health_potion"), 3)
		inventory_system.add_item(ItemDatabase.get_item("mana_potion"), 2)

		# Cambiar de escena de forma diferida para no destruir el árbol de
		# nodos mientras _ready() todavía está ejecutándose. Solo aplica en
		# la entrada inicial: viajar entre mapas después no debe redirigir
		# de vuelta a WorldMap.
		var spawn := CharacterCreationManager.get_spawn_for_selected_race()
		var current_path := get_tree().current_scene.scene_file_path if get_tree().current_scene else ""
		if spawn["map"] != current_path:
			GameManager.change_scene.call_deferred(spawn["map"])
	# Luego en la nueva escena: player.global_position = spawn["position"]

	_apply_race_tint()


func _exit_tree() -> void:
	GameManager.save_player_snapshot(self)

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	
	_handle_timers(delta)
	
	match state_machine.current_state:
		PlayerStateMachine.State.IDLE, PlayerStateMachine.State.MOVING:
			_process_movement()
			_process_attack_input()
			_process_roll_input()
			_process_interaction_input()
		PlayerStateMachine.State.ROLLING:
			_process_roll(delta)
		PlayerStateMachine.State.ATTACKING:
			# Permite micro-movimiento durante el ataque (50% velocidad)
			_move_with_multiplier(0.5)
		_:
			pass
	
	move_and_slide()
	_update_state_from_velocity()
	_update_animation()


# ══════════════════════════════════════════════
#  MOVIMIENTO
# ══════════════════════════════════════════════
func _process_movement() -> void:
	_input_vector = Input.get_vector(
		"move_left", "move_right", "move_up", "move_down"
	).normalized()
	
	if _input_vector != Vector2.ZERO:
		facing_direction = _input_vector
		velocity = _input_vector * stats.speed
	else:
		velocity = velocity.move_toward(Vector2.ZERO, stats.speed * 0.2)


func _move_with_multiplier(mult: float) -> void:
	_input_vector = Input.get_vector(
		"move_left", "move_right", "move_up", "move_down"
	).normalized()
	velocity = _input_vector * stats.speed * mult


func _update_state_from_velocity() -> void:
	var in_roll := state_machine.current_state == PlayerStateMachine.State.ROLLING
	var in_attack := state_machine.current_state == PlayerStateMachine.State.ATTACKING
	if in_roll or in_attack:
		return
	
	if velocity.length() > 5.0:
		state_machine.transition_to(PlayerStateMachine.State.MOVING)
	else:
		state_machine.transition_to(PlayerStateMachine.State.IDLE)


# ══════════════════════════════════════════════
#  ANIMACIÓN
# ══════════════════════════════════════════════
func _update_animation() -> void:
	var dir := _cardinal_suffix(facing_direction)
	match state_machine.current_state:
		PlayerStateMachine.State.IDLE:
			sprite.play("idle_%s" % dir)
		PlayerStateMachine.State.MOVING, PlayerStateMachine.State.ROLLING:
			sprite.play("walk_%s" % dir)
		PlayerStateMachine.State.ATTACKING:
			sprite.play("slash_%s" % dir)
		PlayerStateMachine.State.HURT:
			sprite.play("hurt")
		PlayerStateMachine.State.DEAD:
			sprite.stop()
		_:
			pass


func _cardinal_suffix(dir: Vector2) -> String:
	if abs(dir.x) >= abs(dir.y):
		return "right" if dir.x >= 0 else "left"
	else:
		return "down" if dir.y >= 0 else "up"


func _apply_race_tint() -> void:
	var race_data: Dictionary = CharacterCreationManager.selected_race_data
	if race_data.is_empty():
		return
	sprite.modulate = CharacterRace.get_tint(race_data.get("type", CharacterRace.RaceType.HUMAN))


# ══════════════════════════════════════════════
#  DODGE ROLL
# ══════════════════════════════════════════════
func _process_roll_input() -> void:
	# El roll es independiente del cooldown de ataque; solo requiere estar
	# en IDLE/MOVING (garantizado por el match de _physics_process).
	if Input.is_action_just_pressed("roll"):
		_roll_direction = facing_direction if _input_vector == Vector2.ZERO else _input_vector
		state_machine.transition_to(PlayerStateMachine.State.ROLLING)


func _process_roll(delta: float) -> void:
	_roll_timer -= delta
	velocity = _roll_direction * stats.speed * roll_speed_multiplier
	if _roll_timer <= 0.0:
		state_machine.transition_to(PlayerStateMachine.State.IDLE)


func _start_roll() -> void:
	_is_rolling = true
	_roll_timer = roll_duration
	# Aquí puedes activar i-frames (invincibilidad temporal)
	# $HurtBox.set_deferred("monitoring", false)

func _end_roll() -> void:
	_is_rolling = false
	# $HurtBox.set_deferred("monitoring", true)


# ══════════════════════════════════════════════
#  COMBATE — ATAQUE
# ══════════════════════════════════════════════
func _process_attack_input() -> void:
	if Input.is_action_just_pressed("attack") and _can_attack:
		state_machine.transition_to(PlayerStateMachine.State.ATTACKING)


func _start_attack() -> void:
	_can_attack = false
	_attack_timer = attack_cooldown
	var dmg := attack_damage if attack_damage > 0 else stats.attack
	
	# Notificar al HitboxManager qué dirección activar
	if hitbox_manager and hitbox_manager.has_method("activate_hitbox"):
		hitbox_manager.activate_hitbox(facing_direction, dmg)
	
	# La animación termina → el AnimationPlayer llama _end_attack() por señal
	# O puedes usar un timer; aquí usamos el timer manual de _attack_timer.


func _end_attack() -> void:
	# Solo limpia el hitbox. La transición de estado la maneja el llamador
	# para evitar recursión infinita con _exit_state(ATTACKING).
	if hitbox_manager and hitbox_manager.has_method("deactivate_hitbox"):
		hitbox_manager.deactivate_hitbox()


func _handle_timers(delta: float) -> void:
	if not _can_attack:
		_attack_timer -= delta
		if _attack_timer <= 0.0:
			_can_attack = true
			# Si seguimos en ATTACKING, la transición a IDLE llama
			# _exit_state(ATTACKING) → _end_attack() internamente.
			if state_machine.current_state == PlayerStateMachine.State.ATTACKING:
				state_machine.transition_to(PlayerStateMachine.State.IDLE)


# ══════════════════════════════════════════════
#  DAÑO RECIBIDO
# ══════════════════════════════════════════════
func _on_hurtbox_hit(area: Area2D) -> void:
	if _is_rolling:
		return  # i-frames durante el roll
	if area.has_method("get_damage"):
		take_damage(area.get_damage())
		state_machine.transition_to(PlayerStateMachine.State.HURT)


func _play_hurt() -> void:
	# Reproducir animación/sonido de daño
	# Tras un breve tiempo, volver a IDLE automáticamente
	await get_tree().create_timer(0.3).timeout
	if is_alive() and state_machine.current_state == PlayerStateMachine.State.HURT:
		state_machine.transition_to(PlayerStateMachine.State.IDLE)


func _play_death() -> void:
	# Reproducir animación de muerte
	set_physics_process(false)
	# Emitir señal global si tienes un GameManager
	# GameManager.player_died()


# ══════════════════════════════════════════════
#  INTERACCIÓN
# ══════════════════════════════════════════════
func _process_interaction_input() -> void:
	if Input.is_action_just_pressed("interact") and _interactable_in_range != null:
		state_machine.transition_to(PlayerStateMachine.State.INTERACTING)
		interacted.emit(_interactable_in_range)
		if _interactable_in_range.has_method("interact"):
			_interactable_in_range.interact(self)


func _on_interactable_entered(area: Area2D) -> void:
	_interactable_in_range = area.get_parent()


func _on_interactable_exited(area: Area2D) -> void:
	if _interactable_in_range == area.get_parent():
		_interactable_in_range = null
		if state_machine.current_state == PlayerStateMachine.State.INTERACTING:
			state_machine.transition_to(PlayerStateMachine.State.IDLE)


# ══════════════════════════════════════════════
#  OVERRIDE BaseActor
# ══════════════════════════════════════════════
func _die() -> void:
	super()
	state_machine.transition_to(PlayerStateMachine.State.DEAD)
