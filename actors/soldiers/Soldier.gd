class_name Soldier
extends BaseActor

## Unidad de ejército reutilizable para escoltas, asedios y guerras.
## Mismo esqueleto de IA que BaseEnemy (idle→chase→attack), pero el objetivo
## se decide por bando (Faction) en vez de perseguir siempre al Player.
##
## Árbol de nodos esperado (igual que BaseEnemy/Slime):
##   Soldier (CharacterBody2D)
##   ├── CollisionShape2D
##   ├── Sprite2D
##   ├── DetectionArea (Area2D)
##   └── HurtBox (Area2D)

enum Faction { PLAYER_ALLY, ENEMY }
enum SoldierState { IDLE, CHASE, ATTACK, DEAD }

signal soldier_died(soldier: Soldier)

@export_group("Bando")
@export var faction: Faction = Faction.ENEMY

@export_group("AI")
@export var detection_radius: float = 160.0
@export var attack_range: float = 28.0
@export var attack_cooldown: float = 1.0
@export var experience_reward: int = 4

## Reino al que pertenece este soldado (para reportar bajas al bando
## correcto). Lo asigna HordeSpawner o el llamado de escolta al instanciar.
var owner_kingdom_id: String = ""

## Índice dentro de KingdomManager.escort_roster si este soldado es un
## "comandante" nombrado (-1 = tropa genérica, la más común).
var roster_index: int = -1

var _state: SoldierState = SoldierState.IDLE
var _target: Node = null
var _attack_timer: float = 0.0
var _sprite: Sprite2D = null


const ALLY_TINT := Color(0.45, 0.6, 1.0)
const ENEMY_TINT := Color(0.8, 0.25, 0.25)


func _ready() -> void:
	super()
	if has_node("DetectionArea"):
		$DetectionArea.body_entered.connect(_on_body_entered_detection)
		$DetectionArea.body_exited.connect(_on_body_exited_detection)
	if has_node("Sprite2D"):
		_sprite = $Sprite2D
		# faction ya viene asignado por configure() (se llama antes de
		# add_child); si no, usa el valor por defecto del @export.
		_sprite.modulate = ALLY_TINT if faction == Faction.PLAYER_ALLY else ENEMY_TINT

	# Solo los soldados ENEMY deben ser golpeables por el HitboxManager del
	# jugador (mismo layer que usa el HurtBox del slime). Los PLAYER_ALLY no
	# exponen HurtBox — evita fuego amigo por error.
	if has_node("HurtBox"):
		var hurtbox: Area2D = $HurtBox
		if faction == Faction.ENEMY:
			hurtbox.collision_layer = 4
			hurtbox.monitorable = true
		else:
			hurtbox.collision_layer = 0
			hurtbox.monitorable = false


## Debe llamarse ANTES de add_child(), para que los stats escalados ya
## estén listos cuando BaseActor._ready() inicialice current_health.
## Si p_roster_index >= 0, este soldado es un "comandante" del roster: sus
## stats escalan con roster_level (su propio nivel individual) en vez del
## army_level agregado del reino.
func configure(p_faction: Faction, kingdom_id: String, army_level: int,
		p_roster_index: int = -1, roster_level: int = 1) -> void:
	faction = p_faction
	owner_kingdom_id = kingdom_id
	roster_index = p_roster_index
	if stats != null:
		stats = stats.duplicate()  # nunca mutar el CharacterStats compartido de la escena
		var effective_level := roster_level if p_roster_index >= 0 else army_level
		var bonus := max(0, effective_level - 1)
		stats.max_health += bonus * 6
		stats.attack += bonus * 2
		stats.defense += bonus


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	_attack_timer = max(0.0, _attack_timer - delta)

	match _state:
		SoldierState.IDLE:
			velocity = velocity.move_toward(Vector2.ZERO, stats.speed * 0.1)
			_scan_for_target()
		SoldierState.CHASE:
			_chase_target()
		SoldierState.ATTACK:
			_try_attack()
		SoldierState.DEAD:
			pass

	move_and_slide()
	if _sprite != null and abs(velocity.x) > 1.0:
		_sprite.flip_h = velocity.x < 0


# ─────────────────────────────────────────────
#  DETECCIÓN POR BANDO
# ─────────────────────────────────────────────
func _is_hostile(body: Node) -> bool:
	if body == self or not (body is BaseActor):
		return false
	if body is Soldier:
		# Los caballeros de un mismo reino nunca se atacan entre sí, sin
		# importar el bando (por si algún día conviven dos grupos del mismo
		# reino en la misma escena).
		if owner_kingdom_id != "" and body.owner_kingdom_id == owner_kingdom_id:
			return false
	if faction == Faction.ENEMY:
		return (body is Player) or (body is Soldier and body.faction == Faction.PLAYER_ALLY)
	else:
		if body is Soldier:
			return body.faction == Faction.ENEMY
		# Los aliados también combaten monstruos (ej. slimes), no solo
		# otros soldados — así el ejército puede levelear peleando contra
		# cualquiera de los dos.
		return body is BaseEnemy


func _scan_for_target() -> void:
	if not has_node("DetectionArea"):
		return
	for body in $DetectionArea.get_overlapping_bodies():
		if _is_hostile(body):
			_target = body
			_set_state(SoldierState.CHASE)
			return


func _on_body_entered_detection(body: Node) -> void:
	if _target == null and _is_hostile(body):
		_target = body
		_set_state(SoldierState.CHASE)


func _on_body_exited_detection(body: Node) -> void:
	if body == _target:
		_target = null
		_set_state(SoldierState.IDLE)


# ─────────────────────────────────────────────
#  IA
# ─────────────────────────────────────────────
func _chase_target() -> void:
	if _target == null or not is_instance_valid(_target):
		_target = null
		_set_state(SoldierState.IDLE)
		return

	var distance := global_position.distance_to(_target.global_position)
	if distance <= attack_range:
		_set_state(SoldierState.ATTACK)
		return

	var dir := global_position.direction_to(_target.global_position)
	velocity = dir * stats.speed
	facing_direction = dir


func _try_attack() -> void:
	if _target == null or not is_instance_valid(_target):
		_target = null
		_set_state(SoldierState.IDLE)
		return

	var distance := global_position.distance_to(_target.global_position)
	if distance > attack_range * 1.2:
		_set_state(SoldierState.CHASE)
		return

	velocity = Vector2.ZERO
	if _attack_timer <= 0.0:
		_attack_timer = attack_cooldown
		if _target.has_method("take_damage"):
			_target.take_damage(stats.attack)
			# Baja confirmada por un soldado aliado → experiencia (contra
			# monstruos o contra otros soldados). Los "comandantes" del
			# roster suben individualmente y más rápido; la tropa genérica
			# aporta al poder agregado del ejército.
			if faction == Faction.PLAYER_ALLY and owner_kingdom_id != "" and _target.is_dead:
				if roster_index >= 0:
					KingdomManager.roster_gain_experience(owner_kingdom_id, roster_index, 1)
				else:
					KingdomManager.register_army_experience(owner_kingdom_id, 1)


func _set_state(new_state: SoldierState) -> void:
	_state = new_state


# ─────────────────────────────────────────────
#  OVERRIDE BaseActor
# ─────────────────────────────────────────────
func _die() -> void:
	super()
	_set_state(SoldierState.DEAD)
	soldier_died.emit(self)

	if owner_kingdom_id != "":
		if faction == Faction.ENEMY:
			KingdomManager.register_kill(owner_kingdom_id, 1)
		else:
			KingdomManager.weaken_player_army(owner_kingdom_id, 1)

	if faction == Faction.ENEMY and GameManager.player != null:
		GameManager.player.stats.gain_experience(experience_reward)

	queue_free()
