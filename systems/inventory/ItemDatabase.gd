class_name ItemDatabase
extends Node

## Singleton — registrar en Autoload como "ItemDatabase"
## Ruta autoload: res://systems/inventory/ItemDatabase.gd

var _items: Dictionary = {}


func _ready() -> void:
	_register_all_items()


func _register_all_items() -> void:
	_add({
		"id": "health_potion", "name": "Poción de Vida",
		"type": ItemData.ItemType.CONSUMABLE,
		"desc": "Restaura 40 puntos de vida.", "heal": 40, "stack": 20
	})
	_add({
		"id": "mana_potion", "name": "Poción de Maná",
		"type": ItemData.ItemType.CONSUMABLE,
		"desc": "Restaura 30 puntos de maná.", "mana": 30, "stack": 20
	})
	_add({
		"id": "slime_gel", "name": "Gel de Slime",
		"type": ItemData.ItemType.MATERIAL,
		"desc": "Sustancia viscosa recogida de un slime derrotado.", "stack": 99
	})


func _add(d: Dictionary) -> void:
	var item := ItemData.new()
	item.id = d.get("id", "")
	item.display_name = d.get("name", "")
	item.description = d.get("desc", "")
	item.item_type = d.get("type", ItemData.ItemType.MATERIAL)
	item.heal_amount = d.get("heal", 0)
	item.mana_amount = d.get("mana", 0)
	item.max_stack = d.get("stack", 99)
	_items[item.id] = item


func get_item(id: String) -> ItemData:
	return _items.get(id, null)


func get_all_items() -> Array:
	return _items.values()
