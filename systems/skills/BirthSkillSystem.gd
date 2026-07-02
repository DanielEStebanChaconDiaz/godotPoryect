extends Node
## Autoload: BirthSkillSystem
## Ruta: res://systems/skills/BirthSkillSystem.gd
##
## Probabilidades de rareza (sobre 10 000 para mayor precisión):
##   F  → 20.00%   (2000/10000)  ← más probable que cualquier otra
##   E  → 18.00%   (1800/10000)
##   D  → 25.00%   (2500/10000)  ← la más común "normal"
##   C  → 18.00%   (1800/10000)
##   B  → 10.00%   (1000/10000)
##   A  →  5.00%   (500/10000)
##   S  →  3.00%   (300/10000)
##   SS →  1.00%   (100/10000)   ← legendaria

signal birth_skill_rolled(skill: BirthSkillData)

const WEIGHTS: Dictionary = {
    BirthSkillData.Rarity.F:  2000,
    BirthSkillData.Rarity.E:  1800,
    BirthSkillData.Rarity.D:  2500,
    BirthSkillData.Rarity.C:  1800,
    BirthSkillData.Rarity.B:  1000,
    BirthSkillData.Rarity.A:   500,
    BirthSkillData.Rarity.S:   300,
    BirthSkillData.Rarity.SS:  100,
}

var _pool: Dictionary = {}           # Rarity → Array[BirthSkillData]
var player_birth_skill: BirthSkillData = null

func _ready() -> void:
    _build_pool()

# ══════════════════════════════════════════════
#  SORTEO
# ══════════════════════════════════════════════
func roll_birth_skill() -> BirthSkillData:
    var rarity := _roll_rarity()
    var pool: Array = _pool.get(rarity, [])
    if pool.is_empty():
        push_error("BirthSkillSystem: pool vacío para rareza %d" % rarity)
        return null
    var skill: BirthSkillData = pool[randi() % pool.size()]
    player_birth_skill = skill
    birth_skill_rolled.emit(skill)
    return skill

func _roll_rarity() -> BirthSkillData.Rarity:
    var total := 0
    for w in WEIGHTS.values():
        total += w
    var roll := randi() % total
    var acc := 0
    for rarity in WEIGHTS.keys():
        acc += WEIGHTS[rarity]
        if roll < acc:
            return rarity
    return BirthSkillData.Rarity.D

# ══════════════════════════════════════════════
#  APLICAR AL JUGADOR
# ══════════════════════════════════════════════
func apply_birth_skill(player: Node, skill: BirthSkillData) -> void:
    if skill == null or player == null:
        return
    var stats: CharacterStats = player.stats
    if stats == null:
        return

    ## ── Stats permanentes ──────────────────────
    stats.max_health  = max(1, stats.max_health  + skill.mod_max_health)
    stats.max_mana    = max(0, stats.max_mana    + skill.mod_max_mana)
    stats.attack      = max(1, stats.attack      + skill.mod_attack)
    stats.defense     = max(0, stats.defense     + skill.mod_defense)
    stats.speed       = max(10.0, stats.speed    + skill.mod_speed)
    player.current_health = stats.max_health
    player.current_mana   = stats.max_mana

    ## ── Mecánicas especiales ───────────────────
    if skill.starts_with_all_skills and player.has_node("PlayerSkillSystem"):
        var skill_sys = player.get_node("PlayerSkillSystem")
        for s in SkillDatabase.get_all_skills():
            skill_sys.learned_skills[s.id] = s.max_level

    ## Tags especiales — el Player los consulta en runtime
    if skill.special_tag != "":
        player.set_meta("birth_tag", skill.special_tag)

# ══════════════════════════════════════════════
#  CATÁLOGO COMPLETO
# ══════════════════════════════════════════════
func _build_pool() -> void:
    for r in BirthSkillData.Rarity.values():
        _pool[r] = []

    # ── F (Maldición) ──────────────────────────────────────────────────────
    _reg("curse_of_glass",      "Maldición de Cristal",
        "Tu cuerpo es tan frágil como el cristal. Un soplo te rompe.",
        BirthSkillData.Rarity.F,
        {"health": -50, "defense": -8, "mod_dmg_taken": 0.5})

    _reg("curse_of_sloth",      "Maldición de la Pereza",
        "Tus piernas pesan toneladas. Huir es un sueño.",
        BirthSkillData.Rarity.F,
        {"speed": -60.0, "mod_dmg_taken": 0.2})

    _reg("curse_of_amnesia",    "Maldición de la Amnesia",
        "Olvidas cada habilidad aprendida al morir. Los skills se reinician.",
        BirthSkillData.Rarity.F,
        {"mod_exp": -0.3, "special": "reset_skills_on_death"})

    _reg("mark_of_prey",        "Marca de Presa",
        "Los enemigos detectan tu presencia desde el doble de distancia.",
        BirthSkillData.Rarity.F,
        {"special": "double_detection_range", "mod_dmg_taken": 0.3})

    _reg("hollow_soul",         "Alma Hueca",
        "Tu maná máximo es 1. La magia es inalcanzable para ti.",
        BirthSkillData.Rarity.F,
        {"mana": -999, "mod_dmg_taken": 0.1})

    # ── E (Lastre) ─────────────────────────────────────────────────────────
    _reg("weak_constitution",   "Constitución Débil",
        "Naciste enfermizo. Tu cuerpo nunca alcanzará su potencial máximo.",
        BirthSkillData.Rarity.E,
        {"health": -30, "defense": -4})

    _reg("mana_leak",           "Fuga de Maná",
        "Tu maná se filtra al exterior. Cuesta el doble usar hechizos.",
        BirthSkillData.Rarity.E,
        {"mod_mana_cost": -0.5, "mana": -20})   # negativo = más costoso

    _reg("slow_learner",        "Aprendizaje Lento",
        "Tu mente es torpe. Ganas un 30% menos de experiencia.",
        BirthSkillData.Rarity.E,
        {"mod_exp": -0.3})

    _reg("trembling_hands",     "Manos Temblorosas",
        "Tu ataque falla un 25% del tiempo. Mal momento para ser guerrero.",
        BirthSkillData.Rarity.E,
        {"attack": -5, "special": "miss_chance_25"})

    _reg("cursed_gold",         "Oro Maldito",
        "El dinero se esfuma entre tus dedos. Ganas un 40% menos de oro.",
        BirthSkillData.Rarity.E,
        {"mod_gold": -0.4})

    # ── D (Común) ──────────────────────────────────────────────────────────
    _reg("average_fate",        "Destino Común",
        "Ni buena ni mala suerte. Tu camino lo forjarás tú solo.",
        BirthSkillData.Rarity.D, {})

    _reg("wanderers_feet",      "Pies de Caminante",
        "Has recorrido muchos caminos. Velocidad ligeramente superior.",
        BirthSkillData.Rarity.D,
        {"speed": 10.0})

    _reg("sturdy_frame",        "Complexión Robusta",
        "Tu cuerpo aguanta un poco más de lo normal.",
        BirthSkillData.Rarity.D,
        {"health": 15, "defense": 1})

    _reg("curious_mind",        "Mente Curiosa",
        "Aprendes algo más rápido que el promedio.",
        BirthSkillData.Rarity.D,
        {"mod_exp": 0.05})

    _reg("steady_hand",         "Mano Firme",
        "Tu ataque es ligeramente más preciso y contundente.",
        BirthSkillData.Rarity.D,
        {"attack": 3})

    # ── C (Decente) ────────────────────────────────────────────────────────
    _reg("iron_body",           "Cuerpo de Hierro",
        "Entrenamientos de infancia te dejaron una base sólida.",
        BirthSkillData.Rarity.C,
        {"health": 25, "defense": 4})

    _reg("arcane_veins",        "Venas Arcanas",
        "Tu sangre conduce magia con facilidad.",
        BirthSkillData.Rarity.C,
        {"mana": 30, "mod_mana_cost": 0.1})

    _reg("quick_reflexes",      "Reflejos Rápidos",
        "Reaccionas antes que la mayoría.",
        BirthSkillData.Rarity.C,
        {"speed": 20.0, "mod_cd": 0.05})

    _reg("battle_born",         "Nacido en Batalla",
        "Creciste en un campo de guerra. El combate es tu elemento.",
        BirthSkillData.Rarity.C,
        {"attack": 6, "defense": 3})

    _reg("silver_tongue",       "Lengua de Plata",
        "Los mercaderes te dan mejores precios.",
        BirthSkillData.Rarity.C,
        {"mod_gold": 0.2, "mod_exp": 0.05})

    # ── B (Buena) ──────────────────────────────────────────────────────────
    _reg("bloodline_warrior",   "Linaje Guerrero",
        "Desciiendes de héroes. Tu potencial de combate es superior.",
        BirthSkillData.Rarity.B,
        {"health": 40, "attack": 8, "defense": 6})

    _reg("mana_affinity",       "Afinidad con el Maná",
        "La magia fluye a través tuyo sin resistencia.",
        BirthSkillData.Rarity.B,
        {"mana": 50, "mod_mana_cost": 0.2, "mod_cd": 0.1})

    _reg("fast_learner",        "Aprendizaje Veloz",
        "Tu mente absorbe el conocimiento como una esponja.",
        BirthSkillData.Rarity.B,
        {"mod_exp": 0.3, "skill_pts": 1})

    _reg("shadow_born",         "Nacido en las Sombras",
        "Criado en la oscuridad. Tus pasos son silenciosos y letales.",
        BirthSkillData.Rarity.B,
        {"speed": 30.0, "attack": 10, "special": "reduced_detection"})

    _reg("gilded_fate",         "Destino Dorado",
        "La fortuna te sonríe. El oro te llega con facilidad.",
        BirthSkillData.Rarity.B,
        {"mod_gold": 0.5, "mod_exp": 0.15})

    # ── A (Rara) ───────────────────────────────────────────────────────────
    _reg("ancient_bloodline",   "Sangre Antigua",
        "Eres descendiente de una estirpe legendaria. Tus stats base son excepcionales.",
        BirthSkillData.Rarity.A,
        {"health": 60, "mana": 40, "attack": 12, "defense": 10, "speed": 15.0})

    _reg("gift_of_eternity",    "Don de la Eternidad",
        "El tiempo fluye diferente para ti. Todos tus enfriamientos se reducen.",
        BirthSkillData.Rarity.A,
        {"mod_cd": 0.3, "mod_mana_cost": 0.2, "mana": 30})

    _reg("prodigy",             "Prodigio",
        "Un talento que aparece una vez por generación. Ganas 2 puntos extra por nivel.",
        BirthSkillData.Rarity.A,
        {"mod_exp": 0.4, "skill_pts": 2})

    _reg("titan_soul",          "Alma de Titán",
        "Tu presencia aplasta a los débiles. Stats físicas extraordinarias.",
        BirthSkillData.Rarity.A,
        {"health": 80, "attack": 15, "defense": 15, "speed": -5.0})

    _reg("void_touched",        "Tocado por el Vacío",
        "El vacío te otorgó poder a cambio de algo que no recuerdas haber perdido.",
        BirthSkillData.Rarity.A,
        {"mana": 70, "attack": 12, "special": "void_aura", "mod_dmg_taken": -0.1})

    # ── S (Épica) ──────────────────────────────────────────────────────────
    _reg("chosen_one",          "El Elegido",
        "Las profecías hablan de ti. Doble experiencia y stats excepcionales.",
        BirthSkillData.Rarity.S,
        {"health": 80, "mana": 60, "attack": 18, "defense": 12,
         "speed": 20.0, "double_xp": true, "skill_pts": 2})

    _reg("immortal_spirit",     "Espíritu Inmortal",
        "Tu voluntad desafía a la muerte. Los i-frames duran para siempre durante el roll.",
        BirthSkillData.Rarity.S,
        {"health": 60, "defense": 20, "i_frames": true,
         "mod_dmg_taken": -0.2, "mod_exp": 0.3})

    _reg("archmage_legacy",     "Legado de Archimago",
        "La magia más poderosa de la historia corre por tus venas.",
        BirthSkillData.Rarity.S,
        {"mana": 120, "attack": 20, "mod_mana_cost": 0.5,
         "mod_cd": 0.4, "mod_exp": 0.25})

    _reg("warlord_bloodline",   "Linaje de Señor de la Guerra",
        "Cada golpe tuyo resuena como un ejército. Ataque y defensa sin par.",
        BirthSkillData.Rarity.S,
        {"health": 100, "attack": 25, "defense": 20, "speed": 10.0})

    _reg("fate_defier",         "Desafiador del Destino",
        "El universo quería darte F. Tú lo rechazaste. Stats perfectas.",
        BirthSkillData.Rarity.S,
        {"health": 70, "mana": 50, "attack": 15, "defense": 15,
         "speed": 25.0, "mod_exp": 0.5, "skill_pts": 3})

    # ── SS (Legendaria) ────────────────────────────────────────────────────
    _reg("gift_of_gods",        "Don de los Dioses",
        "Los dioses mismos te bendijeron. Todas las habilidades, stats máximas, y el mundo se inclina ante ti.",
        BirthSkillData.Rarity.SS,
        {"health": 150, "mana": 150, "attack": 30, "defense": 25, "speed": 40.0,
         "double_xp": true, "all_skills": true, "skill_pts": 5,
         "mod_cd": 0.5, "mod_mana_cost": 0.5, "mod_gold": 1.0})

    _reg("primordial_existence", "Existencia Primordial",
        "Eres anterior al tiempo. Tu sola presencia es una anomalía cósmica.",
        BirthSkillData.Rarity.SS,
        {"health": 200, "mana": 100, "attack": 35, "defense": 30, "speed": 35.0,
         "i_frames": true, "double_xp": true, "mod_dmg_taken": -0.4,
         "skill_pts": 4, "mod_exp": 0.8})

    _reg("demon_king_vessel",   "Vasija del Rey Demonio",
        "El Rey Demonio eligió tu cuerpo. Un poder aterrador que ni tú controlas del todo.",
        BirthSkillData.Rarity.SS,
        {"health": 120, "mana": 200, "attack": 40, "defense": 15, "speed": 30.0,
         "double_xp": true, "all_skills": true, "special": "demon_king_aura",
         "mod_mana_cost": 0.6, "mod_cd": 0.5})

# ══════════════════════════════════════════════
#  UTILIDAD INTERNA
# ══════════════════════════════════════════════
func _reg(id: String, name: String, lore: String,
          rarity: BirthSkillData.Rarity, params: Dictionary) -> void:
    var s := BirthSkillData.new()
    s.id            = id
    s.display_name  = name
    s.lore          = lore
    s.rarity        = rarity
    s.mod_max_health        = params.get("health", 0)
    s.mod_max_mana          = params.get("mana", 0)
    s.mod_attack            = params.get("attack", 0)
    s.mod_defense           = params.get("defense", 0)
    s.mod_speed             = params.get("speed", 0.0)
    s.mod_exp_multiplier    = params.get("mod_exp", 0.0)
    s.mod_skill_points_per_level = params.get("skill_pts", 0)
    s.mod_gold_multiplier   = params.get("mod_gold", 0.0)
    s.mod_damage_taken_mult = params.get("mod_dmg_taken", 0.0)
    s.mod_cooldown_reduction     = params.get("mod_cd", 0.0)
    s.mod_mana_cost_reduction    = params.get("mod_mana_cost", 0.0)
    s.invincibility_frames  = params.get("i_frames", false)
    s.double_xp             = params.get("double_xp", false)
    s.starts_with_all_skills = params.get("all_skills", false)
    s.special_tag           = params.get("special", "")
    _pool[rarity].append(s)

func get_rarity_chance_percent(rarity: BirthSkillData.Rarity) -> float:
    var total := 0
    for w in WEIGHTS.values():
        total += w
    return (float(WEIGHTS[rarity]) / float(total)) * 100.0