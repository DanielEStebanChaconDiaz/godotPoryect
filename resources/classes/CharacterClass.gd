class_name CharacterClass
extends Resource

enum ClassType {
    SWORDSMAN,  # Espadachín
    ARCHER,     # Arquero
    MAGE,       # Mago
    TANK        # Tanque
}

@export var class_type: ClassType = ClassType.SWORDSMAN
@export var display_name: String = "Espadachín"
@export var description: String = ""

# Bonificaciones base que se suman al CharacterStats al crear personaje
@export_group("Stat Bonuses")
@export var bonus_max_health: int = 0
@export var bonus_max_mana: int = 0
@export var bonus_attack: int = 0
@export var bonus_defense: int = 0
@export var bonus_speed: float = 0.0

# Habilidades desbloqueables por esta clase (IDs referenciando SkillDatabase)
@export var learnable_skill_ids: Array[String] = []

static func get_all_classes() -> Array[Dictionary]:
    return [
        {
            "type": ClassType.SWORDSMAN,
            "name": "Espadachín",
            "description": "Guerrero cuerpo a cuerpo equilibrado. Alto ataque y defensa media.",
            "bonus_health": 30, "bonus_mana": 0, "bonus_attack": 8,
            "bonus_defense": 5, "bonus_speed": 0.0,
            "skills": ["slash", "counter", "whirlwind"]
        },
        {
            "type": ClassType.ARCHER,
            "name": "Arquero",
            "description": "Combatiente a distancia. Alta velocidad y ataque, baja defensa.",
            "bonus_health": 10, "bonus_mana": 10, "bonus_attack": 10,
            "bonus_defense": 0, "bonus_speed": 20.0,
            "skills": ["arrow_shot", "multishot", "poison_arrow"]
        },
        {
            "type": ClassType.MAGE,
            "name": "Mago",
            "description": "Lanzador de hechizos. Enorme maná, bajo HP y defensa.",
            "bonus_health": 0, "bonus_mana": 60, "bonus_attack": 12,
            "bonus_defense": 0, "bonus_speed": -10.0,
            "skills": ["fireball", "frost_nova", "arcane_shield"]
        },
        {
            "type": ClassType.TANK,
            "name": "Tanque",
            "description": "Bastión de defensa. HP y defensa máximos, velocidad reducida.",
            "bonus_health": 60, "bonus_mana": 0, "bonus_attack": 0,
            "bonus_defense": 15, "bonus_speed": -20.0,
            "skills": ["shield_bash", "taunt", "iron_will"]
        }
    ]

func apply_to_stats(stats: CharacterStats) -> void:
    stats.max_health += bonus_max_health
    stats.max_mana += bonus_max_mana
    stats.attack += bonus_attack
    stats.defense += bonus_defense
    stats.speed += bonus_speed