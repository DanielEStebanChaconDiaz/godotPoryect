class_name CharacterStats
extends Resource

signal leveled_up(new_level: int, skill_points_gained: int)

@export_group("Base Stats")
@export var max_health: int = 100
@export var max_mana: int = 50
@export var attack: int = 10
@export var defense: int = 5
@export var speed: float = 120.0

@export_group("Level")
@export var level: int = 1
@export var experience: int = 0
@export var experience_to_next: int = 100
@export var skill_points: int = 0

## Tope de nivel de la raza (lo fija CharacterCreationManager al crear el
## personaje). Solo se puede romper encontrando el hechizo rarísimo — ver
## RareSpellManager. 999 = sin tope (valor por defecto para no bloquear
## pruebas sin creación de personaje).
var level_cap: int = 999
var cap_broken: bool = false

func gain_experience(amount: int) -> bool:
    experience += amount
    var leveled: bool = false
    # Usar while para manejar múltiples subidas de nivel con una sola ganancia.
    # Si se llegó al tope de la raza, la experiencia se sigue acumulando
    # (queda "en el banco") pero no sube de nivel hasta romper el límite.
    while experience >= experience_to_next and _can_level_up():
        _level_up()
        leveled = true
    return leveled

func _can_level_up() -> bool:
    return cap_broken or level < level_cap

func _level_up() -> void:
    level += 1
    experience -= experience_to_next
    experience_to_next = int(experience_to_next * 1.5)
    max_health += 10
    max_mana += 5
    attack += 2
    defense += 1

    var bonus_pts: int = 0
    var birth: BirthSkillData = BirthSkillSystem.player_birth_skill
    if birth != null:
        bonus_pts = birth.mod_skill_points_per_level

    skill_points += 3 + bonus_pts
    leveled_up.emit(level, 3 + bonus_pts)