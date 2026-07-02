class_name ReturnPortal
extends Node2D

## Interactuable simple: vuelve al mundo abierto. Mismo protocolo que
## Castle/Princess (Player.InteractionArea → interact(player)).

@export var target_scene: String = "res://world/maps/WorldMap.tscn"


func interact(_player: Player) -> void:
	GameManager.change_scene(target_scene)
