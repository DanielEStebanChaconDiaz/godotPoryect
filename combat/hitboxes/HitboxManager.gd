class_name HitboxManager
extends Node2D

## Gestiona las hitboxes de ataque según la dirección del jugador.
## Árbol esperado:
##   HitboxManager (Node2D)
##   ├── HitboxUp    (Area2D) + CollisionShape2D
##   ├── HitboxDown  (Area2D) + CollisionShape2D
##   ├── HitboxLeft  (Area2D) + CollisionShape2D
##   └── HitboxRight (Area2D) + CollisionShape2D

var _damage: int = 0
var _active_hitbox: Area2D = null

# Mapa dirección → nombre del nodo hitbox
const DIRECTION_MAP := {
	Vector2.UP:    "HitboxUp",
	Vector2.DOWN:  "HitboxDown",
	Vector2.LEFT:  "HitboxLeft",
	Vector2.RIGHT: "HitboxRight",
}


func _ready() -> void:
	# Desactivar todas al inicio
	_set_all_monitoring(false)


func activate_hitbox(direction: Vector2, damage: int) -> void:
	deactivate_hitbox()
	_damage = damage
	
	# Normalizar la dirección al eje dominante
	var cardinal := _to_cardinal(direction)
	var node_name: String = DIRECTION_MAP.get(cardinal, "HitboxDown")
	
	if has_node(node_name):
		_active_hitbox = get_node(node_name)
		_active_hitbox.monitoring = true
		_active_hitbox.area_entered.connect(_on_hit, CONNECT_ONE_SHOT)


func deactivate_hitbox() -> void:
	if _active_hitbox != null:
		_active_hitbox.monitoring = false
		_active_hitbox = null
	_damage = 0


func get_damage() -> int:
	return _damage


# ─────────────────────────────────────────────
#  Privados
# ─────────────────────────────────────────────
func _on_hit(area: Area2D) -> void:
	var parent := area.get_parent()
	if parent.has_method("take_damage"):
		parent.take_damage(_damage)


func _set_all_monitoring(value: bool) -> void:
	for child in get_children():
		if child is Area2D:
			child.monitoring = value


func _to_cardinal(dir: Vector2) -> Vector2:
	"""Convierte una dirección libre al Vector2 cardinal más cercano."""
	if abs(dir.x) >= abs(dir.y):
		return Vector2.RIGHT if dir.x >= 0 else Vector2.LEFT
	else:
		return Vector2.DOWN if dir.y >= 0 else Vector2.UP
