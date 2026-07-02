extends Node

## ╔══════════════════════════════════════════╗
## ║            GAME MANAGER                  ║
## ║  Autoload · Singleton global             ║
## ╚══════════════════════════════════════════╝
##
## Registrar en Project → Project Settings → Autoload:
##   Ruta:   res://autoloads/GameManager.gd
##   Nombre: GameManager

# ─────────────────────────────────────────────
#  SEÑALES GLOBALES
# ─────────────────────────────────────────────
signal game_paused(is_paused: bool)
signal scene_changed(scene_name: String)
signal player_died()
signal player_registered(player: Player)

# ─────────────────────────────────────────────
#  REFERENCIAS
# ─────────────────────────────────────────────
var player: Player = null      ## Se asigna cuando el jugador entra en escena
var current_scene: Node = null

# ─────────────────────────────────────────────
#  PAUSA
# ─────────────────────────────────────────────
var _paused: bool = false

func toggle_pause() -> void:
	_paused = !_paused
	get_tree().paused = _paused
	game_paused.emit(_paused)

func is_paused() -> bool:
	return _paused


# ─────────────────────────────────────────────
#  CAMBIO DE ESCENA
# ─────────────────────────────────────────────
func change_scene(path: String) -> void:
	get_tree().change_scene_to_file(path)
	scene_changed.emit(path.get_file().get_basename())


# ─────────────────────────────────────────────
#  CALLBACKS DEL JUGADOR
# ─────────────────────────────────────────────
func on_player_died() -> void:
	player_died.emit()
	# Aquí puedes mostrar pantalla de Game Over,
	# cargar último guardado, etc.
	await get_tree().create_timer(1.5).timeout
	change_scene("res://ui/menus/GameOverMenu.tscn")


# ─────────────────────────────────────────────
#  UTILIDADES
# ─────────────────────────────────────────────
func register_player(p: Player) -> void:
	player = p
	player.died.connect(on_player_died)
	player_registered.emit(p)


# ─────────────────────────────────────────────
#  PERSISTENCIA DEL JUGADOR ENTRE ESCENAS
# ─────────────────────────────────────────────
## Viajar entre mapas (ej. WorldMap ↔ CastleGrounds) recrea al Player desde
## cero. Sin esto, cada viaje perdería nivel, vida e inventario. Solo se
## guarda si el jugador sigue vivo — al morir, GameOverMenu debe reiniciar
## limpio, no resucitar con la última instantánea.
var player_snapshot: Dictionary = {}

func save_player_snapshot(p: Player) -> void:
	if p.is_dead:
		return
	var inventory_slots: Dictionary = {}
	if p.has_node("InventorySystem"):
		inventory_slots = p.get_node("InventorySystem").get_slots_snapshot()
	player_snapshot = {
		"stats": p.stats,
		"current_health": p.current_health,
		"current_mana": p.current_mana,
		"inventory_slots": inventory_slots,
	}

func has_player_snapshot() -> bool:
	return not player_snapshot.is_empty()

func restore_player_snapshot(p: Player) -> void:
	if player_snapshot.is_empty():
		return
	p.stats = player_snapshot.get("stats", p.stats)
	p.current_health = player_snapshot.get("current_health", p.stats.max_health)
	p.current_mana = player_snapshot.get("current_mana", p.stats.max_mana)
	if p.has_node("InventorySystem"):
		p.get_node("InventorySystem").load_slots_snapshot(player_snapshot.get("inventory_slots", {}))
