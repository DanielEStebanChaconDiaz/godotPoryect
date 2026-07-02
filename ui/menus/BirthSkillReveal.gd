extends CanvasLayer
## Adjuntar a una escena BirthSkillReveal.tscn
## Árbol de nodos:
##   BirthSkillReveal (CanvasLayer)
##   └── Panel
##       ├── Label (RarityLabel)      ← muestra "SS" con su color
##       ├── Label (SkillNameLabel)   ← nombre de la habilidad
##       ├── Label (LoreLabel)        ← texto narrativo
##       ├── Label (StatsLabel)       ← resumen de modificadores
##       └── Button (ContinueButton)  ← continuar al juego

signal reveal_finished(skill: BirthSkillData)

@onready var rarity_label: Label   = $Panel/RarityLabel
@onready var name_label: Label     = $Panel/SkillNameLabel
@onready var lore_label: Label     = $Panel/LoreLabel
@onready var stats_label: Label    = $Panel/StatsLabel
@onready var continue_btn: Button  = $Panel/ContinueButton

var _skill: BirthSkillData = null

func _ready() -> void:
    continue_btn.pressed.connect(_on_continue)
    continue_btn.visible = false
    _do_reveal()

func _do_reveal() -> void:
    _skill = BirthSkillSystem.roll_birth_skill()
    if _skill == null:
        return

    var rarity_str := BirthSkillData.rarity_name(_skill.rarity)
    var color      := BirthSkillData.rarity_color(_skill.rarity)

    # Animación simple de suspenso
    rarity_label.text = "..."
    await get_tree().create_timer(1.2).timeout
    rarity_label.text = "[ %s ]" % rarity_str
    rarity_label.modulate = color

    await get_tree().create_timer(0.6).timeout
    name_label.text = _skill.display_name
    name_label.modulate = color

    await get_tree().create_timer(0.5).timeout
    lore_label.text = _skill.lore

    await get_tree().create_timer(0.4).timeout
    stats_label.text = _build_stats_text(_skill)

    await get_tree().create_timer(0.3).timeout
    continue_btn.visible = true

func _build_stats_text(s: BirthSkillData) -> String:
    var lines: Array[String] = []
    if s.mod_max_health   != 0: lines.append("HP máx:  %+d" % s.mod_max_health)
    if s.mod_max_mana     != 0: lines.append("Maná máx: %+d" % s.mod_max_mana)
    if s.mod_attack       != 0: lines.append("Ataque:   %+d" % s.mod_attack)
    if s.mod_defense      != 0: lines.append("Defensa:  %+d" % s.mod_defense)
    if s.mod_speed        != 0: lines.append("Velocidad: %+.0f" % s.mod_speed)
    if s.mod_exp_multiplier != 0:
        lines.append("EXP:  %+.0f%%" % (s.mod_exp_multiplier * 100))
    if s.mod_skill_points_per_level != 0:
        lines.append("Skill pts/nv: %+d" % s.mod_skill_points_per_level)
    if s.mod_damage_taken_mult != 0:
        lines.append("Daño recibido: %+.0f%%" % (s.mod_damage_taken_mult * 100))
    if s.mod_cooldown_reduction != 0:
        lines.append("Cooldown: -%0.f%%" % (s.mod_cooldown_reduction * 100))
    if s.mod_mana_cost_reduction != 0:
        lines.append("Coste maná: -%0.f%%" % (s.mod_mana_cost_reduction * 100))
    if s.double_xp:              lines.append("★ EXP x2")
    if s.invincibility_frames:   lines.append("★ I-frames permanentes")
    if s.starts_with_all_skills: lines.append("★ Todas las habilidades desbloqueadas")
    if s.mod_gold_multiplier != 0:
        lines.append("Oro: %+.0f%%" % (s.mod_gold_multiplier * 100))
    if lines.is_empty():
        lines.append("Sin modificadores.")
    return "\n".join(lines)

func _on_continue() -> void:
    reveal_finished.emit(_skill)
    GameManager.change_scene("res://world/maps/WorldMap.tscn")