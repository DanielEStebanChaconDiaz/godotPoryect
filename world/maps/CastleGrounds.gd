extends Node2D

## Terreno de asedio: se carga al "Viajar" a un reino desde
## KingdomsListMenu. Reutiliza RoomBuilder (mismos tiles que WorldMap) y
## coloca el Castillo (+ Princesa, si el reino tiene una) más una horda del
## ejército del reino, generada en oleadas por HordeSpawner.

const ROOM_COLS := 28
const ROOM_ROWS := 18

const CASTLE_SCENE := preload("res://world/objects/Castle.tscn")
const CLAIM_MARKER_SCENE := preload("res://world/objects/ClaimMarker.tscn")
const PRINCESS_SCENE := preload("res://actors/npc/Princess.tscn")
const RETURN_PORTAL_SCENE := preload("res://world/objects/ReturnPortal.tscn")
const ANCIENT_TOME_SCENE := preload("res://world/objects/AncientTome.tscn")

var _kingdom: KingdomData
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_kingdom = KingdomDatabase.get_kingdom(KingdomManager.travel_target_kingdom_id)
	if _kingdom == null:
		var all: Array = KingdomDatabase.get_top_level_kingdoms()
		_kingdom = all[0] if not all.is_empty() else null
	if _kingdom == null:
		push_warning("CastleGrounds: no hay ningún reino registrado en KingdomDatabase.")
		return

	_rng.randomize()
	RoomBuilder.build(self, ROOM_COLS, ROOM_ROWS, 0.05, _get_player_spawn_cell(), _rng)
	_apply_tint()
	_configure_camera()
	_place_castle()
	_place_princess()
	_place_return_portal()
	_maybe_place_ancient_tome()
	_start_siege()
	_show_title_banner()


func _get_player_spawn_cell() -> Vector2:
	if has_node("Player"):
		var p: Vector2 = $Player.position
		return Vector2(int(p.x / RoomBuilder.EFFECTIVE_TILE), int(p.y / RoomBuilder.EFFECTIVE_TILE))
	return Vector2(4, ROOM_ROWS / 2.0)


func _apply_tint() -> void:
	if has_node("BiomeTint"):
		$BiomeTint.color = _kingdom.tint


func _configure_camera() -> void:
	if has_node("Player/Camera2D"):
		RoomBuilder.configure_camera_limits($Player/Camera2D, ROOM_COLS, ROOM_ROWS)


func _place_castle() -> void:
	var pos := Vector2((ROOM_COLS - 4) * RoomBuilder.EFFECTIVE_TILE, ROOM_ROWS * 0.5 * RoomBuilder.EFFECTIVE_TILE)
	if _kingdom.tier == KingdomData.Tier.UNCLAIMED and not _kingdom.is_claimed:
		var marker: ClaimMarker = CLAIM_MARKER_SCENE.instantiate()
		marker.kingdom_id = _kingdom.id
		marker.position = pos
		add_child(marker)
	else:
		var castle: Castle = CASTLE_SCENE.instantiate()
		castle.kingdom_id = _kingdom.id
		castle.position = pos
		add_child(castle)


func _place_princess() -> void:
	if not _kingdom.has_princess:
		return
	var princess: Princess = PRINCESS_SCENE.instantiate()
	princess.kingdom_id = _kingdom.id
	princess.princess_name = _kingdom.princess_name
	princess.position = Vector2((ROOM_COLS - 7) * RoomBuilder.EFFECTIVE_TILE, ROOM_ROWS * 0.5 * RoomBuilder.EFFECTIVE_TILE)
	add_child(princess)


func _place_return_portal() -> void:
	var portal := RETURN_PORTAL_SCENE.instantiate()
	portal.position = _get_player_spawn_cell() * RoomBuilder.EFFECTIVE_TILE + Vector2(RoomBuilder.EFFECTIVE_TILE * 1.5, 0)
	add_child(portal)


func _maybe_place_ancient_tome() -> void:
	if not RareSpellManager.is_location(_kingdom.id):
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


func _start_siege() -> void:
	if _kingdom.army_current <= 0:
		return
	var spawner := HordeSpawner.new()
	add_child(spawner)
	var spawn_area := Rect2(
		Vector2(RoomBuilder.EFFECTIVE_TILE * (ROOM_COLS * 0.45), RoomBuilder.EFFECTIVE_TILE * 2.0),
		Vector2(RoomBuilder.EFFECTIVE_TILE * (ROOM_COLS * 0.4), RoomBuilder.EFFECTIVE_TILE * (ROOM_ROWS - 4.0))
	)
	spawner.start(_kingdom.army_current, Soldier.Faction.ENEMY, _kingdom.id, _kingdom.army_level, spawn_area, self)


func _show_title_banner() -> void:
	if not has_node("WakeLayer/WakeLabel"):
		return
	var label: Label = $WakeLayer/WakeLabel
	if _kingdom.tier == KingdomData.Tier.UNCLAIMED and not _kingdom.is_claimed:
		label.text = "%s\nTierra sin reclamar." % _kingdom.display_name
	else:
		label.text = "%s\nEjército: %d / %d" % [_kingdom.display_name, _kingdom.army_current, _kingdom.army_max]
	label.modulate.a = 0.0
	var tw := create_tween()
	tw.tween_property(label, "modulate:a", 1.0, 0.6)
	tw.tween_interval(2.4)
	tw.tween_property(label, "modulate:a", 0.0, 0.8)
