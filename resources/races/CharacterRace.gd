class_name CharacterRace
extends Resource

enum RaceType {
    HUMAN,
    UNDEAD,
    SEMIHUMAN_ELF,
    SEMIHUMAN_ORC,
    SEMIHUMAN_BEASTKIN,
    SEMIHUMAN_DRACONIAN,
    SEMIHUMAN_FAIRY,
    DEMON
}

# Tinte aplicado al sprite LPC del jugador (y a la vista previa de creación
# de personaje) hasta que existan spritesheets propios por raza. Reutiliza
# el mismo sprite base — no requiere arte nuevo.
const TINT_BY_TYPE := {
    RaceType.HUMAN: Color(1.0, 1.0, 1.0),
    RaceType.UNDEAD: Color(0.55, 0.62, 0.6),
    RaceType.SEMIHUMAN_ELF: Color(0.75, 1.0, 0.82),
    RaceType.SEMIHUMAN_ORC: Color(0.65, 0.85, 0.55),
    RaceType.SEMIHUMAN_BEASTKIN: Color(1.0, 0.86, 0.6),
    RaceType.SEMIHUMAN_DRACONIAN: Color(1.0, 0.62, 0.5),
    RaceType.SEMIHUMAN_FAIRY: Color(1.0, 0.82, 0.95),
    RaceType.DEMON: Color(0.85, 0.35, 0.35),
}

static func get_tint(race_type_value: int) -> Color:
    return TINT_BY_TYPE.get(race_type_value, Color(1.0, 1.0, 1.0))

@export var race_type: RaceType = RaceType.HUMAN
@export var display_name: String = "Humano"
@export var description: String = ""

# Posición de spawn en el mundo (nombre de mapa + coordenada)
@export_group("Spawn")
@export var spawn_map: String = "res://world/maps/WorldMap.tscn"
@export var spawn_position: Vector2 = Vector2(640, 360)

# Bonificaciones pasivas de raza
@export_group("Racial Bonuses")
@export var bonus_max_health: int = 0
@export var bonus_max_mana: int = 0
@export var bonus_attack: int = 0
@export var bonus_defense: int = 0
@export var bonus_speed: float = 0.0
@export var bonus_experience_mult: float = 1.0  # Multiplicador de EXP

static func get_all_races() -> Array[Dictionary]:
    return [
        {
            "type": RaceType.HUMAN,
            "name": "Humano",
            "description": "Versátiles y adaptables. Obtienen +10% de experiencia.",
            "spawn_map": "res://world/maps/WorldMap.tscn",
            "spawn_pos": Vector2(512, 320),
            "health": 0, "mana": 0, "attack": 0, "defense": 0,
            "speed": 0.0, "exp_mult": 1.1, "max_level": 30
        },
        {
            "type": RaceType.UNDEAD,
            "name": "No Muerto",
            "description": "Resistentes y oscuros. Alta defensa, regeneran lentamente.",
            "spawn_map": "res://world/maps/WorldMap.tscn",
            "spawn_pos": Vector2(512, 320),
            "health": 20, "mana": 0, "attack": 0, "defense": 10,
            "speed": -15.0, "exp_mult": 1.0, "max_level": 40
        },
        {
            "type": RaceType.SEMIHUMAN_ELF,
            "name": "Semihumano — Élfico",
            "description": "Gracia y magia ancestral. Alto maná y velocidad.",
            "spawn_map": "res://world/maps/WorldMap.tscn",
            "spawn_pos": Vector2(512, 320),
            "health": -10, "mana": 40, "attack": 0, "defense": 0,
            "speed": 15.0, "exp_mult": 1.0, "max_level": 35
        },
        {
            "type": RaceType.SEMIHUMAN_ORC,
            "name": "Semihumano — Orco",
            "description": "Fuerza bruta implacable. Gran ataque y HP, lento.",
            "spawn_map": "res://world/maps/WorldMap.tscn",
            "spawn_pos": Vector2(512, 320),
            "health": 40, "mana": -20, "attack": 10, "defense": 5,
            "speed": -20.0, "exp_mult": 1.0, "max_level": 28
        },
        {
            "type": RaceType.SEMIHUMAN_BEASTKIN,
            "name": "Semihumano — Bestia",
            "description": "Instintos afilados. Máxima velocidad y olfato de combate.",
            "spawn_map": "res://world/maps/WorldMap.tscn",
            "spawn_pos": Vector2(512, 320),
            "health": 10, "mana": 0, "attack": 5, "defense": 0,
            "speed": 30.0, "exp_mult": 1.0, "max_level": 25
        },
        {
            "type": RaceType.SEMIHUMAN_DRACONIAN,
            "name": "Semihumano — Dracónido",
            "description": "Sangre de dragón. Resistencia al fuego, alto ataque.",
            "spawn_map": "res://world/maps/WorldMap.tscn",
            "spawn_pos": Vector2(512, 320),
            "health": 20, "mana": 10, "attack": 8, "defense": 8,
            "speed": -5.0, "exp_mult": 0.95, "max_level": 38
        },
        {
            "type": RaceType.SEMIHUMAN_FAIRY,
            "name": "Semihumano — Feérico",
            "description": "Magia pura en forma diminuta. Alto maná, muy frágiles.",
            "spawn_map": "res://world/maps/WorldMap.tscn",
            "spawn_pos": Vector2(512, 320),
            "health": -30, "mana": 80, "attack": 0, "defense": -5,
            "speed": 20.0, "exp_mult": 1.05, "max_level": 22
        },
        {
            "type": RaceType.DEMON,
            "name": "Demonio",
            "description": "Poder infernal sin igual. Todas las stats altas, pero rechazado en tierras sagradas.",
            "spawn_map": "res://world/maps/WorldMap.tscn",
            "spawn_pos": Vector2(512, 320),
            "health": 30, "mana": 30, "attack": 15, "defense": 10,
            "speed": 10.0, "exp_mult": 0.9, "max_level": 45
        }
    ]

func apply_to_stats(stats: CharacterStats) -> void:
    stats.max_health += bonus_max_health
    stats.max_mana += bonus_max_mana
    stats.attack += bonus_attack
    stats.defense += bonus_defense
    stats.speed += bonus_speed