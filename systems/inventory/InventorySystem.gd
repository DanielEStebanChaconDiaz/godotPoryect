class_name InventorySystem
extends Node

## Añadir como hijo de Player:
##   Player
##   └── InventorySystem  (este script)

signal inventory_changed()

# item_id → {"item": ItemData, "quantity": int}
var _slots: Dictionary = {}

var _owner_actor: BaseActor = null


func init(actor: BaseActor) -> void:
	_owner_actor = actor


## Para persistir el inventario entre cambios de escena (ej. viajar a
## asediar un castillo y volver) — ver GameManager.save_player_snapshot().
func get_slots_snapshot() -> Dictionary:
	return _slots.duplicate(true)


func load_slots_snapshot(data: Dictionary) -> void:
	_slots = data.duplicate(true)
	inventory_changed.emit()


# ─────────────────────────────────────────────
#  GESTIÓN DE SLOTS
# ─────────────────────────────────────────────
func add_item(item: ItemData, amount: int = 1) -> void:
	if item == null or amount <= 0:
		return
	var entry: Dictionary = _slots.get(item.id, {"item": item, "quantity": 0})
	entry["quantity"] = min(item.max_stack, entry["quantity"] + amount)
	_slots[item.id] = entry
	inventory_changed.emit()


func remove_item(item_id: String, amount: int = 1) -> bool:
	if not _slots.has(item_id):
		return false
	var entry: Dictionary = _slots[item_id]
	if entry["quantity"] < amount:
		return false
	entry["quantity"] -= amount
	if entry["quantity"] <= 0:
		_slots.erase(item_id)
	else:
		_slots[item_id] = entry
	inventory_changed.emit()
	return true


func has_item(item_id: String, amount: int = 1) -> bool:
	return _slots.has(item_id) and _slots[item_id]["quantity"] >= amount


func get_quantity(item_id: String) -> int:
	return _slots[item_id]["quantity"] if _slots.has(item_id) else 0


func get_all_entries() -> Array:
	return _slots.values()


# ─────────────────────────────────────────────
#  USO
# ─────────────────────────────────────────────
func use_item(item_id: String) -> bool:
	if not _slots.has(item_id) or _owner_actor == null:
		return false
	var item: ItemData = _slots[item_id]["item"]
	if not item.is_usable():
		return false
	if item.heal_amount > 0:
		_owner_actor.heal(item.heal_amount)
	if item.mana_amount > 0:
		_owner_actor.restore_mana(item.mana_amount)
	remove_item(item_id, 1)
	return true
