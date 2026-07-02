class_name Castle
extends Node2D

## Punto de conquista de un reino. Interactuable: ver
## Player._process_interaction_input() / InteractionArea, que llama a
## interact(player) cuando el jugador está cerca y pulsa "interact".

var kingdom_id: String = ""

@onready var status_label: Label = $StatusLabel


func _ready() -> void:
	KingdomManager.army_damaged.connect(_on_army_damaged)
	_refresh_label()


func interact(_player: Player) -> void:
	var kingdom: KingdomData = KingdomDatabase.get_kingdom(kingdom_id)
	if kingdom == null:
		return

	if KingdomManager.player_kingdom_ids.has(kingdom_id):
		status_label.text = "%s\nYa gobiernas este reino." % kingdom.display_name
		return

	if KingdomManager.conquer(kingdom_id):
		status_label.text = "¡Has conquistado %s!" % kingdom.display_name
	else:
		var needed := kingdom.conquest_threshold()
		status_label.text = "%s\nEjército: %d / %d\nReduce a menos de %d para tomar el castillo." % [
			kingdom.display_name, kingdom.army_current, kingdom.army_max, needed
		]


func _on_army_damaged(id: String, _current: int) -> void:
	if id == kingdom_id:
		_refresh_label()


func _refresh_label() -> void:
	var kingdom: KingdomData = KingdomDatabase.get_kingdom(kingdom_id)
	if kingdom == null:
		return
	status_label.text = "%s\nEjército: %d / %d" % [kingdom.display_name, kingdom.army_current, kingdom.army_max]
