extends CanvasLayer

## Panel de gestión de reino (tecla L; solo funciona si ya gobiernas algo
## — ver KingdomManager.is_player_king()). Si gobiernas más de un
## asentamiento (ej. un reino conquistado y tu propia fortaleza), un
## selector simple elige cuál administrar. Incluye el roster de hasta 12
## escoltas nombrables ("comandantes") y la guerra contra un rival.
##
## Nota de diseño: tanto la escolta como la guerra cuestan de verdad ahora
## — cualquier Soldier aliado que muere resta permanentemente del ejército
## de su reino (ver Soldier._die() → KingdomManager.weaken_player_army()).
## "Reclutar" solo crea un espacio nombrable en el roster; no cuesta
## ejército por sí solo, el costo llega si ese comandante muere en combate.

const ESCORT_SCENE := preload("res://actors/soldiers/Soldier.tscn")
const WAR_ARMY_COMMIT := 20

@onready var panel: PanelContainer = $Center/Panel
@onready var kingdom_selector: OptionButton = $Center/Panel/Margin/VBox/KingdomSelector
@onready var kingdom_label: Label = $Center/Panel/Margin/VBox/KingdomLabel
@onready var territory_list: VBoxContainer = $Center/Panel/Margin/VBox/TerritoryList
@onready var roster_list: VBoxContainer = $Center/Panel/Margin/VBox/RosterList
@onready var recruit_button: Button = $Center/Panel/Margin/VBox/RecruitRow/RecruitButton
@onready var war_button: Button = $Center/Panel/Margin/VBox/ButtonsRow/WarButton
@onready var rival_list: VBoxContainer = $Center/Panel/Margin/VBox/RivalList

var _selected_kingdom_id: String = ""
var _called_soldiers: Dictionary = {}  # "kingdom_id:index" -> Soldier


func _ready() -> void:
	panel.visible = false
	rival_list.visible = false
	kingdom_selector.item_selected.connect(_on_kingdom_selected)
	recruit_button.pressed.connect(_on_recruit_pressed)
	war_button.pressed.connect(_on_war_toggle_pressed)
	KingdomManager.army_damaged.connect(_on_kingdom_changed)
	KingdomManager.army_leveled_up.connect(_on_kingdom_changed)
	KingdomManager.roster_changed.connect(_on_kingdom_changed)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("open_kingdom_overview"):
		if not KingdomManager.is_player_king():
			return
		panel.visible = not panel.visible
		if panel.visible:
			_refresh_selector()
			_refresh()


func _on_kingdom_changed(_a = null, _b = null) -> void:
	if panel.visible:
		_refresh()


func _refresh_selector() -> void:
	var kingdoms: Array = KingdomManager.get_player_kingdoms()
	kingdom_selector.visible = kingdoms.size() > 1
	kingdom_selector.clear()
	var still_valid := false
	for k in kingdoms:
		kingdom_selector.add_item(k.display_name)
		if k.id == _selected_kingdom_id:
			still_valid = true
	if not kingdoms.is_empty() and not still_valid:
		_selected_kingdom_id = kingdoms[0].id


func _on_kingdom_selected(index: int) -> void:
	var kingdoms: Array = KingdomManager.get_player_kingdoms()
	if index >= 0 and index < kingdoms.size():
		_selected_kingdom_id = kingdoms[index].id
		_refresh()


func _current_kingdom() -> KingdomData:
	if _selected_kingdom_id == "":
		var kingdoms: Array = KingdomManager.get_player_kingdoms()
		if kingdoms.is_empty():
			return null
		_selected_kingdom_id = kingdoms[0].id
	return KingdomDatabase.get_kingdom(_selected_kingdom_id)


func _refresh() -> void:
	var kingdom := _current_kingdom()
	if kingdom == null:
		panel.visible = false
		return

	kingdom_label.text = "%s — Nv. de ejército %d\nEjército: %d / %d" % [
		kingdom.display_name, kingdom.army_level, kingdom.army_current, kingdom.army_max
	]

	for child in territory_list.get_children():
		child.queue_free()
	var territories: Array = KingdomManager.get_territories(kingdom.id)
	if territories.is_empty():
		var lbl := Label.new()
		lbl.text = "Sin aldeas registradas todavía."
		territory_list.add_child(lbl)
	else:
		for t in territories:
			var lbl := Label.new()
			lbl.text = "• %s" % t.display_name
			territory_list.add_child(lbl)

	_refresh_roster(kingdom)


# ─────────────────────────────────────────────
#  ROSTER DE ESCOLTA NOMBRABLE (comandantes)
# ─────────────────────────────────────────────
func _refresh_roster(kingdom: KingdomData) -> void:
	for child in roster_list.get_children():
		child.queue_free()

	var roster: Array = KingdomManager.get_roster(kingdom.id)
	for i in range(roster.size()):
		var entry: SoldierRosterEntry = roster[i]
		roster_list.add_child(_build_roster_row(kingdom.id, i, entry))

	recruit_button.disabled = roster.size() >= KingdomManager.ROSTER_LIMIT
	recruit_button.text = "Reclutar (%d/%d)" % [roster.size(), KingdomManager.ROSTER_LIMIT]


func _build_roster_row(kingdom_id: String, index: int, entry: SoldierRosterEntry) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)

	var level_label := Label.new()
	level_label.text = "Nv.%d" % entry.level
	level_label.custom_minimum_size = Vector2(40, 0)
	row.add_child(level_label)

	var name_edit := LineEdit.new()
	name_edit.text = entry.custom_name
	name_edit.placeholder_text = "Sin nombre"
	name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_edit.text_submitted.connect(func(new_text: String):
		KingdomManager.rename_roster_entry(kingdom_id, index, new_text)
	)
	row.add_child(name_edit)

	var save_btn := Button.new()
	save_btn.text = "Guardar"
	save_btn.pressed.connect(func():
		KingdomManager.rename_roster_entry(kingdom_id, index, name_edit.text)
	)
	row.add_child(save_btn)

	var call_key := "%s:%d" % [kingdom_id, index]
	var call_btn := Button.new()
	call_btn.text = "Despedir" if _called_soldiers.has(call_key) else "Llamar"
	call_btn.pressed.connect(_on_call_toggle_pressed.bind(kingdom_id, index))
	row.add_child(call_btn)

	return row


func _on_recruit_pressed() -> void:
	var kingdom := _current_kingdom()
	if kingdom == null:
		return
	KingdomManager.recruit_to_roster(kingdom.id)


func _on_call_toggle_pressed(kingdom_id: String, index: int) -> void:
	var call_key := "%s:%d" % [kingdom_id, index]
	if _called_soldiers.has(call_key):
		var soldier: Soldier = _called_soldiers[call_key]
		if is_instance_valid(soldier):
			soldier.queue_free()
		_called_soldiers.erase(call_key)
		_refresh()
		return

	if GameManager.player == null:
		return
	var kingdom := KingdomDatabase.get_kingdom(kingdom_id)
	var roster: Array = KingdomManager.get_roster(kingdom_id)
	if kingdom == null or index < 0 or index >= roster.size():
		return
	var entry: SoldierRosterEntry = roster[index]

	var soldier: Soldier = ESCORT_SCENE.instantiate()
	soldier.configure(Soldier.Faction.PLAYER_ALLY, kingdom_id, kingdom.army_level, index, entry.level)
	soldier.position = GameManager.player.global_position + Vector2(30, 0)
	GameManager.player.get_parent().add_child(soldier)
	soldier.soldier_died.connect(func(_s): _called_soldiers.erase(call_key))
	_called_soldiers[call_key] = soldier
	_refresh()


# ─────────────────────────────────────────────
#  GUERRA
# ─────────────────────────────────────────────
func _on_war_toggle_pressed() -> void:
	rival_list.visible = not rival_list.visible
	if rival_list.visible:
		_refresh_rivals()


func _refresh_rivals() -> void:
	for child in rival_list.get_children():
		child.queue_free()
	for kingdom in KingdomDatabase.get_top_level_kingdoms():
		if kingdom.tier == KingdomData.Tier.UNCLAIMED:
			continue
		if KingdomManager.player_kingdom_ids.has(kingdom.id):
			continue
		var row := HBoxContainer.new()
		var lbl := Label.new()
		lbl.text = "%s (%d/%d)" % [kingdom.display_name, kingdom.army_current, kingdom.army_max]
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(lbl)
		var btn := Button.new()
		btn.text = "Declarar guerra"
		btn.disabled = kingdom.army_current <= 0
		btn.pressed.connect(_on_declare_war.bind(kingdom.id))
		row.add_child(btn)
		rival_list.add_child(row)


func _on_declare_war(rival_id: String) -> void:
	var own_kingdom := _current_kingdom()
	var rival: KingdomData = KingdomDatabase.get_kingdom(rival_id)
	if own_kingdom == null or rival == null or GameManager.player == null:
		return

	var parent := GameManager.player.get_parent()
	var center := GameManager.player.global_position

	var own_commit := min(WAR_ARMY_COMMIT, own_kingdom.army_current)
	var rival_commit := min(WAR_ARMY_COMMIT, rival.army_current)

	var ally_spawner := HordeSpawner.new()
	parent.add_child(ally_spawner)
	ally_spawner.start(
		own_commit, Soldier.Faction.PLAYER_ALLY, own_kingdom.id, own_kingdom.army_level,
		Rect2(center + Vector2(-200, -160), Vector2(140, 320)), parent
	)

	var enemy_spawner := HordeSpawner.new()
	parent.add_child(enemy_spawner)
	enemy_spawner.start(
		rival_commit, Soldier.Faction.ENEMY, rival.id, rival.army_level,
		Rect2(center + Vector2(60, -160), Vector2(140, 320)), parent
	)

	panel.visible = false
	rival_list.visible = false
