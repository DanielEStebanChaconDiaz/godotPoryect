extends Control

@onready var restart_button: Button = $CenterContainer/VBox/RestartButton


func _ready() -> void:
	restart_button.pressed.connect(_on_restart_pressed)


func _on_restart_pressed() -> void:
	get_tree().paused = false
	GameManager.change_scene("res://world/maps/WorldMap.tscn")
