class_name SkillDatabase
extends Node

## Singleton — registrar en Autoload como "SkillDatabase"
## Ruta autoload: res://systems/skills/SkillDatabase.gd

var _skills: Dictionary = {}

func _ready() -> void:
    _register_all_skills()

func _register_all_skills() -> void:
    # ── ESPADACHÍN ──────────────────────────────
    _add({
        "id": "slash", "name": "Tajo", "type": "active",
        "damage_type": "physical", "mana": 5, "cd": 0.8,
        "damage": 15, "desc": "Un corte rápido que golpea al frente."
    })
    _add({
        "id": "counter", "name": "Contraataque", "type": "active",
        "damage_type": "physical", "mana": 10, "cd": 3.0,
        "damage": 25, "desc": "Devuelve el próximo golpe recibido con daño doble."
    })
    _add({
        "id": "whirlwind", "name": "Torbellino", "type": "active",
        "damage_type": "physical", "mana": 20, "cd": 6.0,
        "damage": 20, "desc": "Giras atacando a todos los enemigos cercanos."
    })
    # ── ARQUERO ─────────────────────────────────
    _add({
        "id": "arrow_shot", "name": "Flecha Precisa", "type": "active",
        "damage_type": "physical", "mana": 5, "cd": 0.6,
        "damage": 18, "desc": "Dispara una flecha de alta precisión."
    })
    _add({
        "id": "multishot", "name": "Multidisparo", "type": "active",
        "damage_type": "physical", "mana": 15, "cd": 4.0,
        "damage": 12, "desc": "Lanza 3 flechas en abanico simultáneamente."
    })
    _add({
        "id": "poison_arrow", "name": "Flecha Venenosa", "type": "active",
        "damage_type": "physical", "mana": 12, "cd": 5.0,
        "damage": 8, "desc": "Envenena al objetivo causando daño por tiempo."
    })
    # ── MAGO ────────────────────────────────────
    _add({
        "id": "fireball", "name": "Bola de Fuego", "type": "active",
        "damage_type": "magical", "mana": 20, "cd": 2.0,
        "damage": 30, "desc": "Proyectil de fuego que explota al impactar."
    })
    _add({
        "id": "frost_nova", "name": "Nova de Hielo", "type": "active",
        "damage_type": "magical", "mana": 25, "cd": 7.0,
        "damage": 20, "desc": "Congela brevemente a todos los enemigos cercanos."
    })
    _add({
        "id": "arcane_shield", "name": "Escudo Arcano", "type": "active",
        "damage_type": "magical", "mana": 30, "cd": 12.0,
        "damage": 0, "heal": 0, "buff": "defense", "buff_val": 20.0,
        "buff_dur": 5.0, "desc": "Barrera mágica que aumenta la defensa."
    })
    # ── TANQUE ──────────────────────────────────
    _add({
        "id": "shield_bash", "name": "Golpe de Escudo", "type": "active",
        "damage_type": "physical", "mana": 10, "cd": 3.0,
        "damage": 10, "desc": "Aturde al enemigo con el escudo."
    })
    _add({
        "id": "taunt", "name": "Provocación", "type": "active",
        "damage_type": "physical", "mana": 8, "cd": 8.0,
        "damage": 0, "desc": "Fuerza a los enemigos cercanos a atacarte a ti."
    })
    _add({
        "id": "iron_will", "name": "Voluntad de Hierro", "type": "passive",
        "damage_type": "physical", "mana": 0, "cd": 0.0,
        "damage": 0, "buff": "defense", "buff_val": 10.0,
        "desc": "Pasivo: aumenta la defensa permanentemente."
    })
    # ── UNIVERSALES ─────────────────────────────
    _add({
        "id": "heal_self", "name": "Sanar", "type": "active",
        "damage_type": "physical", "mana": 15, "cd": 10.0,
        "damage": 0, "heal": 30, "desc": "Recupera puntos de vida."
    })
    _add({
        "id": "sprint", "name": "Esprintar", "type": "active",
        "damage_type": "physical", "mana": 5, "cd": 5.0,
        "damage": 0, "buff": "speed", "buff_val": 50.0, "buff_dur": 3.0,
        "desc": "Aumenta la velocidad por unos segundos."
    })

func _add(d: Dictionary) -> void:
    var skill := SkillData.new()
    skill.id = d.get("id", "")
    skill.display_name = d.get("name", "")
    skill.description = d.get("desc", "")
    skill.mana_cost = d.get("mana", 0)
    skill.cooldown = d.get("cd", 1.0)
    skill.base_damage = d.get("damage", 0)
    skill.heal_amount = d.get("heal", 0)
    skill.buff_stat = d.get("buff", "")
    skill.buff_amount = d.get("buff_val", 0.0)
    skill.buff_duration = d.get("buff_dur", 0.0)
    _skills[skill.id] = skill

func get_skill(id: String) -> SkillData:
    return _skills.get(id, null)

func get_all_skills() -> Array:
    return _skills.values()