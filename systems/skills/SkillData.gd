class_name SkillData
extends Resource

enum SkillType { ACTIVE, PASSIVE }
enum DamageType { PHYSICAL, MAGICAL, TRUE_DAMAGE }

@export var id: String = ""
@export var display_name: String = ""
@export var description: String = ""
@export var skill_type: SkillType = SkillType.ACTIVE
@export var damage_type: DamageType = DamageType.PHYSICAL

@export_group("Cost")
@export var mana_cost: int = 0
@export var cooldown: float = 1.0

@export_group("Effect")
@export var base_damage: int = 0
@export var heal_amount: int = 0
@export var buff_stat: String = ""   # "attack", "defense", "speed", etc.
@export var buff_amount: float = 0.0
@export var buff_duration: float = 0.0
@export var max_level: int = 5

# Escalado por nivel de habilidad (multiplicador sobre base_damage)
func get_damage_at_level(skill_level: int) -> int:
    return int(base_damage * (1.0 + (skill_level - 1) * 0.2))

func get_description_at_level(skill_level: int) -> String:
    return "%s  [Nv.%d]  Daño: %d  Maná: %d" % [
        description, skill_level,
        get_damage_at_level(skill_level), mana_cost
    ]