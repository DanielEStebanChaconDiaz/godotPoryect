extends CanvasLayer

## HUD del jugador: vida, maná y nivel.
## Se conecta a GameManager.player_registered para no depender del orden
## en que los nodos entran al árbol de la escena.

@onready var health_bar: ProgressBar = $Margin/VBox/HealthBar
@onready var mana_bar: ProgressBar = $Margin/VBox/ManaBar
@onready var level_label: Label = $Margin/VBox/LevelLabel

var _player: Player = null


func _ready() -> void:
	if GameManager.player != null:
		_bind_player(GameManager.player)
	else:
		GameManager.player_registered.connect(_bind_player)


func _process(_delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		return
	# El maná no emite señal propia; se refresca por polling (barato).
	mana_bar.max_value = _player.stats.max_mana
	mana_bar.value = _player.current_mana


func _bind_player(player: Player) -> void:
	_player = player
	health_bar.max_value = player.stats.max_health
	health_bar.value = player.current_health
	mana_bar.max_value = player.stats.max_mana
	mana_bar.value = player.current_mana
	level_label.text = "Nv. %d" % player.stats.level

	player.health_changed.connect(_on_health_changed)
	player.stats.leveled_up.connect(_on_leveled_up)


func _on_health_changed(current: int, maximum: int) -> void:
	health_bar.max_value = maximum
	health_bar.value = current


func _on_leveled_up(new_level: int, _skill_points_gained: int) -> void:
	level_label.text = "Nv. %d" % new_level
