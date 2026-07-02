extends Control

## Pantalla de personalización: elegir raza + clase. La vista previa reusa
## el mismo sprite del jugador (idle mirando abajo) con un tinte de color
## por raza — no depende de tener spritesheets distintos por raza todavía.

@onready var race_list: VBoxContainer = $Margin/VBoxRoot/HBox/RacePanel/RaceMargin/RaceVBox/RaceList
@onready var class_list: VBoxContainer = $Margin/VBoxRoot/HBox/ClassPanel/ClassMargin/ClassVBox/ClassList
@onready var preview_texture: TextureRect = $Margin/VBoxRoot/HBox/PreviewPanel/PreviewMargin/PreviewVBox/PreviewTexture
@onready var preview_name: Label = $Margin/VBoxRoot/HBox/PreviewPanel/PreviewMargin/PreviewVBox/PreviewNameLabel
@onready var desc_label: Label = $Margin/VBoxRoot/HBox/PreviewPanel/PreviewMargin/PreviewVBox/DescLabel
@onready var confirm_button: Button = $Margin/VBoxRoot/ConfirmButton

var _races: Array[Dictionary] = CharacterRace.get_all_races()
var _classes: Array[Dictionary] = CharacterClass.get_all_classes()
var _selected_race: Dictionary = {}
var _selected_class: Dictionary = {}

var _race_btn_group := ButtonGroup.new()
var _class_btn_group := ButtonGroup.new()


func _ready() -> void:
	var idle_atlas := AtlasTexture.new()
	idle_atlas.atlas = preload("res://assets/characters/player/idle.png")
	idle_atlas.region = Rect2(0, 128, 64, 64)
	preview_texture.texture = idle_atlas

	for race in _races:
		var btn := Button.new()
		btn.text = String(race["name"])
		btn.toggle_mode = true
		btn.button_group = _race_btn_group
		btn.pressed.connect(_on_race_selected.bind(race))
		race_list.add_child(btn)

	for cls in _classes:
		var btn := Button.new()
		btn.text = String(cls["name"])
		btn.toggle_mode = true
		btn.button_group = _class_btn_group
		btn.pressed.connect(_on_class_selected.bind(cls))
		class_list.add_child(btn)

	confirm_button.disabled = true
	confirm_button.pressed.connect(_on_confirm)


func _on_race_selected(race: Dictionary) -> void:
	_selected_race = race
	preview_texture.modulate = CharacterRace.get_tint(race.get("type", CharacterRace.RaceType.HUMAN))
	_refresh_preview()
	_refresh_confirm()


func _on_class_selected(cls: Dictionary) -> void:
	_selected_class = cls
	_refresh_preview()
	_refresh_confirm()


func _refresh_preview() -> void:
	var header := ""
	if not _selected_race.is_empty():
		header = String(_selected_race["name"])
	if not _selected_class.is_empty():
		header += (" — " if header != "" else "") + String(_selected_class["name"])
	preview_name.text = header

	var lines: Array[String] = []
	if not _selected_race.is_empty():
		lines.append(String(_selected_race["description"]))
	if not _selected_class.is_empty():
		lines.append(String(_selected_class["description"]))
	desc_label.text = "\n\n".join(lines)


func _refresh_confirm() -> void:
	confirm_button.disabled = _selected_race.is_empty() or _selected_class.is_empty()


func _on_confirm() -> void:
	CharacterCreationManager.select_race(_selected_race)
	CharacterCreationManager.select_class(_selected_class)
	GameManager.change_scene("res://ui/menus/BirthSkillReveal.tscn")
