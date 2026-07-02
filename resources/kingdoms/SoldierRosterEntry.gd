class_name SoldierRosterEntry
extends Resource

## Un escolta nombrado del roster de un reino (tope 12, ver
## KingdomManager.escort_roster). Sube de nivel individualmente y más rápido
## que la tropa genérica del ejército — así se vuelve un "comandante".

@export var custom_name: String = ""
@export var level: int = 1
@export var experience: int = 0
@export var experience_to_next: int = 4


func display_name() -> String:
	return custom_name if custom_name != "" else "Sin nombre"
