extends CanvasLayer

@onready var panel: PanelContainer = $Center/Panel
@onready var list: VBoxContainer = $Center/Panel/Margin/VBox/List

var _inventory: InventorySystem = null


func _ready() -> void:
	if GameManager.player != null:
		_bind_player(GameManager.player)
	else:
		GameManager.player_registered.connect(_bind_player)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("open_inventory"):
		panel.visible = not panel.visible
		if panel.visible:
			_refresh_list()


func _bind_player(player: Player) -> void:
	_inventory = player.get_node("InventorySystem")
	_inventory.inventory_changed.connect(_refresh_list)


func _refresh_list() -> void:
	for child in list.get_children():
		child.queue_free()
	if _inventory == null:
		return
	for entry in _inventory.get_all_entries():
		var item: ItemData = entry["item"]
		var row := HBoxContainer.new()

		var label := Label.new()
		label.text = "%s  x%d" % [item.display_name, entry["quantity"]]
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(label)

		if item.is_usable():
			var use_button := Button.new()
			use_button.text = "Usar"
			use_button.pressed.connect(_on_use_pressed.bind(item.id))
			row.add_child(use_button)

		list.add_child(row)


func _on_use_pressed(item_id: String) -> void:
	_inventory.use_item(item_id)
