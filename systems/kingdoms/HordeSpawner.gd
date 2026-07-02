class_name HordeSpawner
extends Node

## Utilidad compartida por asedios en solitario y guerras: dado un total de
## unidades, mantiene un máximo de unidades vivas simultáneas (una "oleada")
## y va reponiendo desde el remanente según mueren, hasta agotar el total.
## No es autoload — se instancia como hijo de quien la necesite.

signal wave_spawned(count: int)
signal exhausted()  ## se acabó el total: no quedan por spawnear ni vivas

const MAX_CONCURRENT := 14

var _scene: PackedScene = preload("res://actors/soldiers/Soldier.tscn")
var _remaining: int = 0
var _faction: int = Soldier.Faction.ENEMY
var _owner_kingdom_id: String = ""
var _army_level: int = 1
var _spawn_area: Rect2
var _target_parent: Node
var _active: Array[Soldier] = []
var _rng := RandomNumberGenerator.new()


func start(total: int, faction: int, kingdom_id: String, army_level: int, spawn_area: Rect2, target_parent: Node) -> void:
	_remaining = total
	_faction = faction
	_owner_kingdom_id = kingdom_id
	_army_level = army_level
	_spawn_area = spawn_area
	_target_parent = target_parent
	_rng.randomize()
	_fill_wave()


func _process(_delta: float) -> void:
	_active = _active.filter(func(s): return is_instance_valid(s) and not s.is_dead)
	if _remaining <= 0 and _active.is_empty():
		set_process(false)
		exhausted.emit()
		return
	if _active.size() < MAX_CONCURRENT and _remaining > 0:
		_fill_wave()


func _fill_wave() -> void:
	var spawned := 0
	while _active.size() < MAX_CONCURRENT and _remaining > 0:
		_spawn_one()
		_remaining -= 1
		spawned += 1
	if spawned > 0:
		wave_spawned.emit(spawned)


func _spawn_one() -> void:
	var soldier: Soldier = _scene.instantiate()
	soldier.configure(_faction, _owner_kingdom_id, _army_level)
	soldier.position = Vector2(
		_rng.randf_range(_spawn_area.position.x, _spawn_area.position.x + _spawn_area.size.x),
		_rng.randf_range(_spawn_area.position.y, _spawn_area.position.y + _spawn_area.size.y)
	)
	_target_parent.add_child(soldier)
	_active.append(soldier)
