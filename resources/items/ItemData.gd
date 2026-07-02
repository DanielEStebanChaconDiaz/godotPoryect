class_name ItemData
extends Resource

enum ItemType { CONSUMABLE, MATERIAL }

@export var id: String = ""
@export var display_name: String = ""
@export var description: String = ""
@export var item_type: ItemType = ItemType.MATERIAL
@export var max_stack: int = 99
@export var heal_amount: int = 0
@export var mana_amount: int = 0


func is_usable() -> bool:
	return item_type == ItemType.CONSUMABLE and (heal_amount > 0 or mana_amount > 0)
