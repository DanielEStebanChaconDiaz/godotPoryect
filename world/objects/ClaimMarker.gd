class_name ClaimMarker
extends Node2D

## Marca de tierra sin reclamar: interactuar la funda como fortaleza propia
## al instante (sin ejército que reducir, a diferencia de Castle). Mismo
## protocolo interact(player) que Castle/Princess.

var kingdom_id: String = ""

@onready var status_label: Label = $StatusLabel


func _ready() -> void:
	_refresh_label()


func interact(_player: Player) -> void:
	var kingdom: KingdomData = KingdomDatabase.get_kingdom(kingdom_id)
	if kingdom == null:
		return

	if KingdomManager.player_kingdom_ids.has(kingdom_id):
		status_label.text = "%s\nYa es tu fortaleza." % kingdom.display_name
		return

	if KingdomManager.claim_land(kingdom_id):
		status_label.text = "¡Has fundado tu fortaleza en %s!" % kingdom.display_name
	else:
		status_label.text = "%s\nEstas tierras ya no están libres." % kingdom.display_name


func _refresh_label() -> void:
	var kingdom: KingdomData = KingdomDatabase.get_kingdom(kingdom_id)
	if kingdom == null:
		return
	status_label.text = "%s\nTierra sin reclamar." % kingdom.display_name
