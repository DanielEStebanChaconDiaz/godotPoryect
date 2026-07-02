extends CanvasLayer

## Lista de reinos (K para abrir/cerrar): estado de cada uno y botón
## "Viajar" para ir a asediarlo en CastleGrounds.tscn. Mismo patrón que
## InventoryMenu.gd — CanvasLayer persistente, filas generadas en runtime.

@onready var panel: PanelContainer = $Center/Panel
@onready var list: VBoxContainer = $Center/Panel/Margin/VBox/List


func _ready() -> void:
	panel.visible = false
	KingdomManager.kingdom_conquered.connect(_on_kingdom_changed)
	KingdomManager.army_damaged.connect(_on_kingdom_changed)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("open_kingdoms"):
		panel.visible = not panel.visible
		if panel.visible:
			_refresh_list()


func _on_kingdom_changed(_a = null, _b = null) -> void:
	if panel.visible:
		_refresh_list()


func _refresh_list() -> void:
	for child in list.get_children():
		child.queue_free()

	for kingdom in KingdomDatabase.get_top_level_kingdoms():
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)

		var label := Label.new()
		if kingdom.tier == KingdomData.Tier.UNCLAIMED and not kingdom.is_claimed:
			label.text = "%s (Tierra sin reclamar)" % kingdom.display_name
		else:
			label.text = "%s (%s) — Ejército %d/%d" % [
				kingdom.display_name, _tier_name(kingdom.tier), kingdom.army_current, kingdom.army_max
			]
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(label)

		var status := Label.new()
		status.text = _status_text(kingdom)
		row.add_child(status)

		var travel_btn := Button.new()
		travel_btn.text = "Viajar"
		travel_btn.pressed.connect(_on_travel_pressed.bind(kingdom.id))
		row.add_child(travel_btn)

		list.add_child(row)


func _status_text(kingdom: KingdomData) -> String:
	if KingdomManager.player_kingdom_ids.has(kingdom.id):
		return "Tuyo"
	if kingdom.tier == KingdomData.Tier.UNCLAIMED:
		return "Libre"
	if kingdom.is_conquerable():
		return "¡Conquistable!"
	return ""


func _tier_name(tier: int) -> String:
	match tier:
		KingdomData.Tier.VILLAGE:
			return "Aldea"
		KingdomData.Tier.TOWN:
			return "Pueblo"
		KingdomData.Tier.KINGDOM:
			return "Reino"
		KingdomData.Tier.EMPIRE:
			return "Imperio"
		KingdomData.Tier.UNCLAIMED:
			return "Sin reclamar"
	return "?"


func _on_travel_pressed(kingdom_id: String) -> void:
	panel.visible = false
	KingdomManager.travel_target_kingdom_id = kingdom_id
	GameManager.change_scene("res://world/maps/CastleGrounds.tscn")
