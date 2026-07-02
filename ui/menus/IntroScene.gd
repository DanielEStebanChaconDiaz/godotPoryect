extends Control

## Secuencia narrativa de apertura: un jugador cualquiera muere frente a su
## PC y despierta en otro mundo. Puramente texto + fundidos — no requiere
## sprites nuevos. Al terminar, pasa a la creación de personaje.

@onready var narrative_label: Label = $NarrativeLabel
@onready var screen_glow: ColorRect = $ScreenGlow
@onready var hint_label: Label = $SkipHint
@onready var fade: ColorRect = $FadeOverlay

var _beats := [
	{"text": "Otra noche cualquiera.", "glow": true},
	{"text": "El reloj marca las 3:47 a. m. La partida sigue abierta.", "glow": true},
	{"text": "Un dolor punzante te atraviesa el pecho.", "glow": true},
	{"text": "El teclado se aleja. La luz de la pantalla se apaga.", "glow": false},
	{"text": "Silencio.", "glow": false},
	{"text": "Cuando abres los ojos, ya no estás en tu cuarto.", "glow": false},
	{"text": "Una voz que no es una voz te pregunta quién quieres ser.", "glow": false},
]
var _index := -1
var _advancing := false


func _ready() -> void:
	fade.color.a = 0.0
	_next_beat()


func _unhandled_input(event: InputEvent) -> void:
	if _advancing:
		return
	if (event is InputEventKey and event.pressed) or (event is InputEventMouseButton and event.pressed):
		_next_beat()


func _next_beat() -> void:
	_index += 1
	if _index >= _beats.size():
		_finish()
		return

	_advancing = true
	var beat: Dictionary = _beats[_index]
	screen_glow.visible = beat["glow"]
	narrative_label.text = beat["text"]
	narrative_label.modulate.a = 0.0
	hint_label.visible = false

	var tw := create_tween()
	tw.tween_property(narrative_label, "modulate:a", 1.0, 0.5)
	tw.tween_interval(0.3)
	tw.tween_callback(_on_beat_ready)


func _on_beat_ready() -> void:
	hint_label.visible = true
	_advancing = false


func _finish() -> void:
	_advancing = true
	hint_label.visible = false
	var tw := create_tween()
	tw.tween_property(fade, "color:a", 1.0, 1.2)
	tw.tween_callback(_go_to_character_creation)


func _go_to_character_creation() -> void:
	GameManager.change_scene("res://ui/menus/CharacterCreationMenu.tscn")
