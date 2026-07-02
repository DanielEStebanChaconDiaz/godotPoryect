class_name Princess
extends Node2D

## NPC interactuable: propone matrimonio. Casarse conquista el reino al
## instante, pero solo se puede tener UNA princesa en toda la partida — de
## ahí la confirmación explícita, es una decisión irreversible.

var kingdom_id: String = ""
var princess_name: String = "Princesa"

@onready var status_label: Label = $StatusLabel
@onready var confirm_panel: PanelContainer = $ConfirmPanel
@onready var yes_button: Button = $ConfirmPanel/Margin/VBox/ButtonsRow/YesButton
@onready var no_button: Button = $ConfirmPanel/Margin/VBox/ButtonsRow/NoButton


func _ready() -> void:
	confirm_panel.visible = false
	yes_button.pressed.connect(_on_confirm_yes)
	no_button.pressed.connect(_on_confirm_no)
	_refresh_label()


func interact(_player: Player) -> void:
	if KingdomManager.player_kingdom_ids.has(kingdom_id):
		status_label.text = "%s: \"Ya gobernamos juntos este reino.\"" % princess_name
		return

	if not KingdomManager.can_marry(kingdom_id):
		if KingdomManager.player_princess_kingdom_id != "":
			status_label.text = "%s: \"Ya has jurado tu corazón a otra corona.\"" % princess_name
		else:
			status_label.text = "%s te observa en silencio." % princess_name
		return

	confirm_panel.visible = true


func _on_confirm_yes() -> void:
	confirm_panel.visible = false
	if KingdomManager.marry_princess(kingdom_id):
		status_label.text = "%s: \"Acepto. A partir de hoy, gobernamos juntos.\"" % princess_name


func _on_confirm_no() -> void:
	confirm_panel.visible = false
	status_label.text = "%s asiente en silencio." % princess_name


func _refresh_label() -> void:
	status_label.text = princess_name
