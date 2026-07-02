class_name BirthSkillData
extends Resource

## Habilidad de nacimiento — se otorga UNA VEZ al iniciar partida.
## Sus efectos son PERMANENTES (pasivos) o desbloquean mecánicas especiales.

enum Rarity {
    F,   ## Maldición — hace la partida brutalmente difícil
    E,   ## Lastre — penalizaciones significativas
    D,   ## Común — sin penalización pero sin ventaja real
    C,   ## Decente — pequeña ventaja
    B,   ## Buena — ventaja clara
    A,   ## Rara — ventaja importante
    S,   ## Épica — cambia la forma de jugar
    SS   ## Legendaria — la partida en modo fácil
}

@export var id: String = ""
@export var display_name: String = ""
@export var lore: String = ""          # Descripción narrativa/lore
@export var rarity: Rarity = Rarity.D

## Modificadores permanentes sobre CharacterStats
@export_group("Stat Modifiers (permanent)")
@export var mod_max_health: int = 0
@export var mod_max_mana: int = 0
@export var mod_attack: int = 0
@export var mod_defense: int = 0
@export var mod_speed: float = 0.0
@export var mod_exp_multiplier: float = 0.0   # Suma al multiplicador base

## Modificadores sobre mecánicas de juego
@export_group("Mechanic Modifiers")
@export var mod_skill_points_per_level: int = 0   # Extra skill points por nivel
@export var mod_gold_multiplier: float = 0.0      # Bonus/penalización en oro
@export var mod_damage_taken_mult: float = 0.0    # + = más daño recibido
@export var mod_cooldown_reduction: float = 0.0   # Reducción % de cooldowns
@export var mod_mana_cost_reduction: float = 0.0  # Reducción % de coste de maná
@export var invincibility_frames: bool = false     # i-frames siempre activos
@export var double_xp: bool = false
@export var starts_with_all_skills: bool = false  # Desbloquea todas las skills al inicio

## Tag especial — usado por el sistema para efectos únicos
@export var special_tag: String = ""

static func rarity_name(r: Rarity) -> String:
    match r:
        Rarity.F:  return "F"
        Rarity.E:  return "E"
        Rarity.D:  return "D"
        Rarity.C:  return "C"
        Rarity.B:  return "B"
        Rarity.A:  return "A"
        Rarity.S:  return "S"
        Rarity.SS: return "SS"
    return "?"

static func rarity_color(r: Rarity) -> Color:
    match r:
        Rarity.F:  return Color(0.4, 0.4, 0.4)   # Gris oscuro
        Rarity.E:  return Color(0.6, 0.3, 0.1)   # Marrón
        Rarity.D:  return Color(0.8, 0.8, 0.8)   # Blanco
        Rarity.C:  return Color(0.2, 0.8, 0.2)   # Verde
        Rarity.B:  return Color(0.2, 0.4, 1.0)   # Azul
        Rarity.A:  return Color(0.6, 0.1, 0.9)   # Morado
        Rarity.S:  return Color(1.0, 0.75, 0.0)  # Dorado
        Rarity.SS: return Color(1.0, 0.2, 0.2)   # Rojo sangre
    return Color.WHITE