extends Node2D

## Genera una sala rectangular vía RoomBuilder y la adapta según la raza
## elegida en la creación de personaje: tono de color, peligro (nº de
## enemigos) y densidad de vegetación/obstáculos. Todo reutiliza los mismos
## dos tiles — no hace falta arte nuevo por raza.

const ROOM_COLS := 32
const ROOM_ROWS := 20

const SLIME_SCENE := preload("res://actors/enemies/Slime.tscn")
const ANCIENT_TOME_SCENE := preload("res://world/objects/AncientTome.tscn")

const DEFAULT_BIOME := {
	"name": "Aldea Humana",
	"tint": Color(1.0, 0.97, 0.9),
	"danger": 0.15,
	"vegetation": 0.03,
}

# Indexado por CharacterRace.RaceType. Todas usan floor.png/wall.png: el
# "peligro" controla cuántos slimes aparecen, la "vegetación" cuántos tiles
# de pared se dispersan como obstáculos dentro del piso, y el tinte colorea
# la sala entera (CanvasModulate) para diferenciar cada raza sin arte nuevo.
const BIOMES := {
	0: {"name": "Aldea Humana",        "tint": Color(1.00, 0.97, 0.90), "danger": 0.15, "vegetation": 0.03},
	1: {"name": "Cripta Maldita",      "tint": Color(0.58, 0.62, 0.68), "danger": 0.85, "vegetation": 0.15},
	2: {"name": "Arboleda Élfica",     "tint": Color(0.78, 1.00, 0.85), "danger": 0.30, "vegetation": 0.55},
	3: {"name": "Fortaleza Orca",      "tint": Color(1.00, 0.78, 0.68), "danger": 0.90, "vegetation": 0.10},
	4: {"name": "Sabana Salvaje",      "tint": Color(1.00, 0.92, 0.62), "danger": 0.50, "vegetation": 0.35},
	5: {"name": "Pico del Dragón",     "tint": Color(1.00, 0.72, 0.58), "danger": 0.75, "vegetation": 0.06},
	6: {"name": "Reino Feérico",       "tint": Color(1.00, 0.86, 0.98), "danger": 0.20, "vegetation": 0.60},
	7: {"name": "Llanuras Infernales", "tint": Color(1.00, 0.55, 0.55), "danger": 1.00, "vegetation": 0.02},
}

var _biome: Dictionary = DEFAULT_BIOME
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_biome = _resolve_biome()
	_rng.randomize()
	_build_room()
	_apply_tint()
	_spawn_enemies()
	_maybe_place_ancient_tome()
	_configure_camera_limits()
	_show_wake_up_banner()


func _resolve_biome() -> Dictionary:
	var race_data: Dictionary = CharacterCreationManager.selected_race_data
	if race_data.is_empty():
		return DEFAULT_BIOME
	return BIOMES.get(race_data.get("type", 0), DEFAULT_BIOME)


func _build_room() -> void:
	var vegetation: float = _biome.get("vegetation", 0.0)
	RoomBuilder.build(self, ROOM_COLS, ROOM_ROWS, vegetation, _get_player_spawn_cell(), _rng)


func _get_player_spawn_cell() -> Vector2:
	if has_node("Player"):
		var p: Vector2 = $Player.position
		return Vector2(int(p.x / RoomBuilder.EFFECTIVE_TILE), int(p.y / RoomBuilder.EFFECTIVE_TILE))
	return Vector2(ROOM_COLS / 2.0, ROOM_ROWS / 2.0)


func _apply_tint() -> void:
	if not has_node("BiomeTint"):
		return
	$BiomeTint.color = _biome.get("tint", Color.WHITE)


func _spawn_enemies() -> void:
	var danger: float = _biome.get("danger", 0.15)
	var count := int(round(lerp(1.0, 7.0, clamp(danger, 0.0, 1.0))))
	var player_pos := _get_player_spawn_cell() * RoomBuilder.EFFECTIVE_TILE

	var enemy_layer := Node2D.new()
	enemy_layer.name = "Enemies"
	add_child(enemy_layer)

	var placed := 0
	var attempts := 0
	while placed < count and attempts < count * 20:
		attempts += 1
		var col := _rng.randi_range(2, ROOM_COLS - 3)
		var row := _rng.randi_range(2, ROOM_ROWS - 3)
		var pos := Vector2(col, row) * RoomBuilder.EFFECTIVE_TILE + Vector2.ONE * RoomBuilder.EFFECTIVE_TILE / 2.0
		if pos.distance_to(player_pos) < RoomBuilder.EFFECTIVE_TILE * 4.0:
			continue
		var enemy := SLIME_SCENE.instantiate()
		enemy.position = pos
		enemy_layer.add_child(enemy)
		placed += 1


func _maybe_place_ancient_tome() -> void:
	if not RareSpellManager.is_location(RareSpellManager.HOME_ID):
		return
	var player_pos := _get_player_spawn_cell() * RoomBuilder.EFFECTIVE_TILE
	var attempts := 0
	while attempts < 40:
		attempts += 1
		var col := _rng.randi_range(2, ROOM_COLS - 3)
		var row := _rng.randi_range(2, ROOM_ROWS - 3)
		var pos := Vector2(col, row) * RoomBuilder.EFFECTIVE_TILE + Vector2.ONE * RoomBuilder.EFFECTIVE_TILE / 2.0
		if pos.distance_to(player_pos) < RoomBuilder.EFFECTIVE_TILE * 3.0:
			continue
		var tome := ANCIENT_TOME_SCENE.instantiate()
		tome.position = pos
		add_child(tome)
		return


func _configure_camera_limits() -> void:
	if not has_node("Player/Camera2D"):
		return
	RoomBuilder.configure_camera_limits($Player/Camera2D, ROOM_COLS, ROOM_ROWS)


func _show_wake_up_banner() -> void:
	if not has_node("WakeLayer/WakeLabel"):
		return
	var label: Label = $WakeLayer/WakeLabel
	label.text = "Despiertas en %s." % _biome.get("name", "un lugar desconocido")
	label.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(label, "modulate:a", 1.0, 0.6)
	tw.tween_interval(1.8)
	tw.tween_property(label, "modulate:a", 0.0, 0.8)
