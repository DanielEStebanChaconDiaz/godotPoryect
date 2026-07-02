extends Node
## Autoload: KingdomManager
## Ruta: res://systems/kingdoms/KingdomManager.gd
##
## Estado de partida sobre los reinos de KingdomDatabase: quién los gobierna
## (puede ser más de uno: un reino conquistado Y tu propia fortaleza), la
## regla de "una sola princesa en toda la partida", el progreso de
## asedios/guerras, y el roster de escoltas nombrables.

signal army_damaged(kingdom_id: String, army_current: int)
signal kingdom_conquered(kingdom_id: String, method: String)  # method: "army" | "marriage" | "claim"
signal army_leveled_up(kingdom_id: String, new_level: int)
signal roster_changed(kingdom_id: String)

## Puede haber más de un asentamiento propio: un reino conquistado y, aparte,
## una fortaleza fundada en tierra libre.
var player_kingdom_ids: Array[String] = []
var player_princess_kingdom_id: String = ""

## Reino que CastleGrounds.tscn debe cargar al entrar — lo fija
## KingdomsListMenu (o la declaración de guerra) justo antes de change_scene.
var travel_target_kingdom_id: String = ""


# ─────────────────────────────────────────────
#  CONQUISTA POR EJÉRCITO
# ─────────────────────────────────────────────
func register_kill(kingdom_id: String, amount: int = 1) -> void:
	var k: KingdomData = KingdomDatabase.get_kingdom(kingdom_id)
	if k == null:
		return
	k.army_current = max(0, k.army_current - amount)
	army_damaged.emit(kingdom_id, k.army_current)


func can_conquer(kingdom_id: String) -> bool:
	var k: KingdomData = KingdomDatabase.get_kingdom(kingdom_id)
	return k != null and k.is_conquerable()


func conquer(kingdom_id: String) -> bool:
	if not can_conquer(kingdom_id):
		return false
	_crown_player(kingdom_id)
	kingdom_conquered.emit(kingdom_id, "army")
	return true


# ─────────────────────────────────────────────
#  CONQUISTA POR MATRIMONIO (una sola vez en toda la partida)
# ─────────────────────────────────────────────
func can_marry(kingdom_id: String) -> bool:
	if player_princess_kingdom_id != "":
		return false  # ya tiene princesa en otro reino
	var k: KingdomData = KingdomDatabase.get_kingdom(kingdom_id)
	return k != null and k.has_princess


func marry_princess(kingdom_id: String) -> bool:
	if not can_marry(kingdom_id):
		return false
	player_princess_kingdom_id = kingdom_id
	_crown_player(kingdom_id)
	kingdom_conquered.emit(kingdom_id, "marriage")
	return true


# ─────────────────────────────────────────────
#  TIERRAS LIBRES → FORTALEZA PROPIA
# ─────────────────────────────────────────────
func can_claim(kingdom_id: String) -> bool:
	var k: KingdomData = KingdomDatabase.get_kingdom(kingdom_id)
	return k != null and k.tier == KingdomData.Tier.UNCLAIMED and not k.is_claimed


func claim_land(kingdom_id: String) -> bool:
	if not can_claim(kingdom_id):
		return false
	var k: KingdomData = KingdomDatabase.get_kingdom(kingdom_id)
	k.is_claimed = true
	k.army_max = 30
	k.army_current = 30
	_crown_player(kingdom_id)
	kingdom_conquered.emit(kingdom_id, "claim")
	return true


# ─────────────────────────────────────────────
#  TERRITORIOS Y EJÉRCITO PROPIO
# ─────────────────────────────────────────────
func get_territories(kingdom_id: String) -> Array:
	return KingdomDatabase.get_territories(kingdom_id)


func is_player_king() -> bool:
	return not player_kingdom_ids.is_empty()


func get_player_kingdoms() -> Array:
	var result: Array = []
	for id in player_kingdom_ids:
		var k: KingdomData = KingdomDatabase.get_kingdom(id)
		if k != null:
			result.append(k)
	return result


## Restar bajas del propio ejército (guerra o escolta) — ambas tienen costo
## real, no son gratis.
func weaken_player_army(kingdom_id: String, amount: int) -> void:
	var k: KingdomData = KingdomDatabase.get_kingdom(kingdom_id)
	if k == null or not player_kingdom_ids.has(kingdom_id):
		return
	k.army_current = max(0, k.army_current - amount)
	army_damaged.emit(kingdom_id, k.army_current)


func _crown_player(kingdom_id: String) -> void:
	if not player_kingdom_ids.has(kingdom_id):
		player_kingdom_ids.append(kingdom_id)


# ─────────────────────────────────────────────
#  NIVEL DE EJÉRCITO (poder agregado)
# ─────────────────────────────────────────────
const ARMY_KILLS_PER_LEVEL := 10  ## bajas confirmadas por soldados aliados para subir un nivel
const FORTRESS_GROWTH_PER_LEVEL := 10  ## solo fortalezas propias (is_claimed): crecen con el nivel

var _army_kill_progress: Dictionary = {}  # kingdom_id -> bajas acumuladas desde el último nivel

## Un soldado PLAYER_ALLY genérico (no roster) remató a un monstruo u otro
## soldado.
func register_army_experience(kingdom_id: String, amount: int = 1) -> void:
	var k: KingdomData = KingdomDatabase.get_kingdom(kingdom_id)
	if k == null:
		return
	_army_kill_progress[kingdom_id] = _army_kill_progress.get(kingdom_id, 0) + amount
	while _army_kill_progress[kingdom_id] >= ARMY_KILLS_PER_LEVEL:
		_army_kill_progress[kingdom_id] -= ARMY_KILLS_PER_LEVEL
		k.army_level += 1
		if k.is_claimed:
			k.army_max += FORTRESS_GROWTH_PER_LEVEL
		army_leveled_up.emit(kingdom_id, k.army_level)


# ─────────────────────────────────────────────
#  ROSTER DE ESCOLTA NOMBRABLE (tope 12, "comandantes")
# ─────────────────────────────────────────────
const ROSTER_LIMIT := 12
const ROSTER_KILLS_PER_LEVEL := 4  ## sube más rápido que la tropa genérica

var escort_roster: Dictionary = {}  # kingdom_id -> Array[SoldierRosterEntry]


func get_roster(kingdom_id: String) -> Array:
	return escort_roster.get(kingdom_id, [])


func recruit_to_roster(kingdom_id: String) -> SoldierRosterEntry:
	var roster: Array = escort_roster.get(kingdom_id, [])
	if roster.size() >= ROSTER_LIMIT:
		return null
	var entry := SoldierRosterEntry.new()
	roster.append(entry)
	escort_roster[kingdom_id] = roster
	roster_changed.emit(kingdom_id)
	return entry


func rename_roster_entry(kingdom_id: String, index: int, new_name: String) -> void:
	var roster: Array = escort_roster.get(kingdom_id, [])
	if index < 0 or index >= roster.size():
		return
	roster[index].custom_name = new_name
	roster_changed.emit(kingdom_id)


func roster_gain_experience(kingdom_id: String, index: int, amount: int = 1) -> void:
	var roster: Array = escort_roster.get(kingdom_id, [])
	if index < 0 or index >= roster.size():
		return
	var entry: SoldierRosterEntry = roster[index]
	entry.experience += amount
	while entry.experience >= entry.experience_to_next:
		entry.experience -= entry.experience_to_next
		entry.level += 1
		entry.experience_to_next = int(entry.experience_to_next * 1.3)
	roster_changed.emit(kingdom_id)
