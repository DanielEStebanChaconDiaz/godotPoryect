class_name AncientTome
extends Node2D

## El hechizo rarísimo que rompe el tope de nivel de la raza. Solo aparece
## en la sala que RareSpellManager eligió al azar al arrancar la partida.
## Interactuable: mismo protocolo que Castle/Princess.

@onready var status_label: Label = $StatusLabel
@onready var glow: Polygon2D = $Glow
var _collected: bool = false


func _ready() -> void:
	var tw := create_tween().set_loops()
	tw.tween_property(glow, "modulate:a", 0.25, 0.9)
	tw.tween_property(glow, "modulate:a", 0.7, 0.9)


func interact(_player: Player) -> void:
	if _collected:
		return
	_collected = true
	RareSpellManager.collect()
	status_label.text = "¡Has aprendido el hechizo prohibido!\nTu límite de nivel ya no existe."
	glow.visible = false
