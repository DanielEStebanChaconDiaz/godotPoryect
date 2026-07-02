class_name KingdomData
extends Resource

## Un asentamiento: desde una aldea pequeña hasta un imperio gigantesco.
## Las aldeas/pueblos declaran `parent_kingdom_id` apuntando al reino del
## que dependen; los reinos/imperios (objetivos de conquista) lo dejan vacío.

enum Tier { VILLAGE, TOWN, KINGDOM, EMPIRE, UNCLAIMED }

@export var id: String = ""
@export var display_name: String = ""
@export var tier: Tier = Tier.VILLAGE
@export var ruler_name: String = ""
@export var parent_kingdom_id: String = ""

## Solo tiene sentido para Tier.UNCLAIMED: si ya fue fundada por el jugador.
## Los reinos normales determinan "es tuyo" vía KingdomManager, no con esto.
@export var is_claimed: bool = false

@export_group("Ejército")
@export var army_max: int = 100
@export var army_current: int = 100
@export var army_level: int = 1  ## Poder agregado: sube con victorias, escala a TODOS sus soldados.

@export_group("Princesa")
@export var has_princess: bool = false
@export var princess_name: String = ""

@export_group("Presentación")
@export var tint: Color = Color(1.0, 1.0, 1.0)  ## Mismo mecanismo que WorldMap.BIOMES.


func conquest_threshold() -> int:
	return int(army_max * 0.7)


func is_conquerable() -> bool:
	return army_current < conquest_threshold() and army_current >= 0


func army_percent() -> float:
	if army_max <= 0:
		return 0.0
	return float(army_current) / float(army_max)
