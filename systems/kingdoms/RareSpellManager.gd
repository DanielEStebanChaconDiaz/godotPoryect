extends Node
## Autoload: RareSpellManager
## Ruta: res://systems/kingdoms/RareSpellManager.gd
##
## El hechizo que rompe el tope de nivel de la raza. Solo existe UNO por
## partida, escondido al azar en el hogar del jugador o en el terreno de
## alguno de los reinos — se decide una vez al arrancar el juego, así cada
## partida nueva lo esconde en un sitio distinto.

const HOME_ID := "__home__"

var spell_location_kingdom_id: String = ""
var spell_found: bool = false


func _ready() -> void:
	_pick_random_location()


func _pick_random_location() -> void:
	var candidates: Array = [HOME_ID]
	for k in KingdomDatabase.get_top_level_kingdoms():
		if k.tier != KingdomData.Tier.UNCLAIMED:
			candidates.append(k.id)
	spell_location_kingdom_id = candidates[randi() % candidates.size()]


## `location_id` debe ser HOME_ID para WorldMap.gd o el id del reino para
## CastleGrounds.gd.
func is_location(location_id: String) -> bool:
	return not spell_found and spell_location_kingdom_id == location_id


func collect() -> void:
	if spell_found:
		return
	spell_found = true
	if GameManager.player != null:
		GameManager.player.stats.cap_broken = true
