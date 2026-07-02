class_name KingdomDatabase
extends Node

## Singleton — registrar en Autoload como "KingdomDatabase"
## Ruta autoload: res://systems/kingdoms/KingdomDatabase.gd
##
## Catálogo semilla de reinos, reutilizando temáticamente los mismos 8
## biomas de WorldMap.gd (mismos nombres/tintes, coherencia con el mundo
## ya creado) más algunas aldeas de ejemplo para mostrar la jerarquía
## "aldea → reino central". KingdomData es un Resource mutable: esta clase
## guarda las instancias reales, así que KingdomManager modifica el mismo
## objeto que aquí se registra (no copias).

var _kingdoms: Dictionary = {}  # id -> KingdomData


func _ready() -> void:
	_register_all_kingdoms()


func _register_all_kingdoms() -> void:
	# ── Reinos / imperios (objetivos de conquista) ─────────────────────
	_add({
		"id": "human_kingdom", "name": "Reino Humano", "tier": KingdomData.Tier.KINGDOM,
		"ruler": "Rey Aldric", "army_max": 220,
		"princess": "Princesa Elara", "tint": Color(1.00, 0.97, 0.90)
	})
	_add({
		"id": "undead_crypt", "name": "Cripta Maldita", "tier": KingdomData.Tier.KINGDOM,
		"ruler": "Señor Liche Moroth", "army_max": 380,
		"tint": Color(0.58, 0.62, 0.68)
	})
	_add({
		"id": "elf_grove", "name": "Arboleda Élfica", "tier": KingdomData.Tier.KINGDOM,
		"ruler": "Reina Ithlwen", "army_max": 180,
		"princess": "Princesa Sylvaine", "tint": Color(0.78, 1.00, 0.85)
	})
	_add({
		"id": "orc_fortress", "name": "Fortaleza Orca", "tier": KingdomData.Tier.EMPIRE,
		"ruler": "Gran Jefe Grukthar", "army_max": 700,
		"tint": Color(1.00, 0.78, 0.68)
	})
	_add({
		"id": "beastkin_savanna", "name": "Sabana Salvaje", "tier": KingdomData.Tier.TOWN,
		"ruler": "Matriarca Kessa", "army_max": 90,
		"tint": Color(1.00, 0.92, 0.62)
	})
	_add({
		"id": "draconian_peak", "name": "Pico del Dragón", "tier": KingdomData.Tier.KINGDOM,
		"ruler": "Señor Dragón Vaelrith", "army_max": 310,
		"princess": "Princesa Ryu-Zhi", "tint": Color(1.00, 0.72, 0.58)
	})
	_add({
		"id": "fairy_realm", "name": "Reino Feérico", "tier": KingdomData.Tier.TOWN,
		"ruler": "Reina Titania", "army_max": 60,
		"princess": "Princesa Lirael", "tint": Color(1.00, 0.86, 0.98)
	})
	_add({
		"id": "infernal_plains", "name": "Llanuras Infernales", "tier": KingdomData.Tier.EMPIRE,
		"ruler": "Archidemonio Baalzeth", "army_max": 1200,
		"tint": Color(1.00, 0.55, 0.55)
	})

	# ── Aldeas: territorio, no objetivos de asedio independientes ──────
	_add({
		"id": "human_village_alba", "name": "Aldea del Alba", "tier": KingdomData.Tier.VILLAGE,
		"ruler": "Alcalde Tomas", "army_max": 0, "parent": "human_kingdom",
		"tint": Color(1.00, 0.97, 0.90)
	})
	_add({
		"id": "human_village_rio", "name": "Aldea del Río Claro", "tier": KingdomData.Tier.VILLAGE,
		"ruler": "Alcaldesa Iris", "army_max": 0, "parent": "human_kingdom",
		"tint": Color(1.00, 0.97, 0.90)
	})
	_add({
		"id": "orc_village_garra", "name": "Campamento Garra Roja", "tier": KingdomData.Tier.VILLAGE,
		"ruler": "Cacique Ug", "army_max": 0, "parent": "orc_fortress",
		"tint": Color(1.00, 0.78, 0.68)
	})
	_add({
		"id": "elf_village_luna", "name": "Claro de la Luna", "tier": KingdomData.Tier.VILLAGE,
		"ruler": "Guardián Faelan", "army_max": 0, "parent": "elf_grove",
		"tint": Color(0.78, 1.00, 0.85)
	})

	# ── Tierras sin reclamar: el jugador puede fundar su propia fortaleza ──
	_add({
		"id": "unclaimed_north", "name": "Tierras del Norte", "tier": KingdomData.Tier.UNCLAIMED,
		"ruler": "", "army_max": 0, "tint": Color(0.75, 0.78, 0.82)
	})
	_add({
		"id": "unclaimed_plains", "name": "Llanura Baldía", "tier": KingdomData.Tier.UNCLAIMED,
		"ruler": "", "army_max": 0, "tint": Color(0.85, 0.82, 0.68)
	})
	_add({
		"id": "unclaimed_coast", "name": "Costa Olvidada", "tier": KingdomData.Tier.UNCLAIMED,
		"ruler": "", "army_max": 0, "tint": Color(0.7, 0.85, 0.88)
	})


func _add(d: Dictionary) -> void:
	var k := KingdomData.new()
	k.id = d.get("id", "")
	k.display_name = d.get("name", "")
	k.tier = d.get("tier", KingdomData.Tier.VILLAGE)
	k.ruler_name = d.get("ruler", "")
	k.parent_kingdom_id = d.get("parent", "")
	k.army_max = d.get("army_max", 0)
	k.army_current = k.army_max
	k.army_level = 1
	k.has_princess = d.has("princess")
	k.princess_name = d.get("princess", "")
	k.tint = d.get("tint", Color(1.0, 1.0, 1.0))
	_kingdoms[k.id] = k


func get_kingdom(id: String) -> KingdomData:
	return _kingdoms.get(id, null)


func get_all_kingdoms() -> Array:
	return _kingdoms.values()


func get_top_level_kingdoms() -> Array:
	## Solo los reinos/imperios que se pueden asediar directamente.
	return _kingdoms.values().filter(func(k: KingdomData): return k.parent_kingdom_id == "")


func get_territories(kingdom_id: String) -> Array:
	return _kingdoms.values().filter(func(k: KingdomData): return k.parent_kingdom_id == kingdom_id)
