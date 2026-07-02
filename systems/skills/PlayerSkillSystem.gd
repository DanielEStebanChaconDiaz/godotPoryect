class_name PlayerSkillSystem
extends Node

## Añadir como hijo de Player:
##   Player
##   └── PlayerSkillSystem  (este script)

signal skill_learned(skill_id: String)
signal skill_upgraded(skill_id: String, new_level: int)

# skill_id → nivel actual (0 = no aprendida)
var learned_skills: Dictionary = {}

var _stats: CharacterStats = null

func init(stats: CharacterStats) -> void:
    _stats = stats

# ─────────────────────────────────────────────
#  APRENDER / MEJORAR
# ─────────────────────────────────────────────
func can_learn(skill_id: String) -> bool:
    if _stats == null or _stats.skill_points < 1:
        return false
    var current_level: int = learned_skills.get(skill_id, 0)
    var skill: SkillData = SkillDatabase.get_skill(skill_id)
    if skill == null:
        return false
    return current_level < skill.max_level

func learn_or_upgrade(skill_id: String) -> bool:
    if not can_learn(skill_id):
        return false
    var current_level: int = learned_skills.get(skill_id, 0)
    learned_skills[skill_id] = current_level + 1
    _stats.skill_points -= 1
    if current_level == 0:
        skill_learned.emit(skill_id)
    else:
        skill_upgraded.emit(skill_id, current_level + 1)
    return true

# ─────────────────────────────────────────────
#  USO EN COMBATE
# ─────────────────────────────────────────────
func use_skill(skill_id: String, caster: BaseActor, target: Node = null) -> bool:
    var level: int = learned_skills.get(skill_id, 0)
    if level == 0:
        return false
    var skill: SkillData = SkillDatabase.get_skill(skill_id)
    if skill == null:
        return false
    if not caster.use_mana(skill.mana_cost):
        return false  # Sin maná

    var damage := skill.get_damage_at_level(level)

    if damage > 0 and target != null and target.has_method("take_damage"):
        target.take_damage(damage)

    if skill.heal_amount > 0:
        caster.heal(skill.heal_amount)

    # Buff temporal (implementar con un Timer o Tween en el actor)
    if skill.buff_stat != "" and skill.buff_duration > 0.0:
        _apply_temp_buff(caster, skill.buff_stat, skill.buff_amount, skill.buff_duration)

    return true

func _apply_temp_buff(actor: BaseActor, stat: String, amount: float, duration: float) -> void:
    match stat:
        "attack":   actor.stats.attack += int(amount)
        "defense":  actor.stats.defense += int(amount)
        "speed":    actor.stats.speed += amount
    await get_tree().create_timer(duration).timeout
    match stat:
        "attack":   actor.stats.attack -= int(amount)
        "defense":  actor.stats.defense -= int(amount)
        "speed":    actor.stats.speed -= amount

func get_skill_level(skill_id: String) -> int:
    return learned_skills.get(skill_id, 0)