extends Node
## Autoload: CharacterCreationManager
## Ruta: res://autoloads/CharacterCreationManager.gd

var selected_race_data: Dictionary = {}
var selected_class_data: Dictionary = {}

func apply_creation_to_player(player: Player) -> void:
    if selected_race_data.is_empty() or selected_class_data.is_empty():
        push_warning("CharacterCreationManager: raza o clase no seleccionada.")
        return

    var stats: CharacterStats = player.stats

    # ── Tope de nivel de la raza (solo se rompe con el hechizo raro) ──
    stats.level_cap = selected_race_data.get("max_level", 999)

    # ── Aplicar bonos de RAZA ──────────────────
    stats.max_health  += selected_race_data.get("health", 0)
    stats.max_mana    += selected_race_data.get("mana", 0)
    stats.attack      += selected_race_data.get("attack", 0)
    stats.defense     += selected_race_data.get("defense", 0)
    stats.speed       += selected_race_data.get("speed", 0.0)

    # ── Aplicar bonos de CLASE ─────────────────
    stats.max_health  += selected_class_data.get("bonus_health", 0)
    stats.max_mana    += selected_class_data.get("bonus_mana", 0)
    stats.attack      += selected_class_data.get("bonus_attack", 0)
    stats.defense     += selected_class_data.get("bonus_defense", 0)
    stats.speed       += selected_class_data.get("bonus_speed", 0.0)

    # ── Refrescar HP y maná actuales ──────────
    player.current_health = stats.max_health
    player.current_mana   = stats.max_mana

    # ── Habilidad de nacimiento ───────────────
    # Usar la habilidad ya sorteada por BirthSkillReveal. Si el reveal todavía
    # no se ha mostrado (ej. en pruebas sin UI), sortear una nueva.
    # Así la habilidad aplicada siempre coincide con la que se mostró al jugador.
    var birth_skill: BirthSkillData = BirthSkillSystem.player_birth_skill
    if birth_skill == null:
        birth_skill = BirthSkillSystem.roll_birth_skill()
    BirthSkillSystem.apply_birth_skill(player, birth_skill)

func get_spawn_for_selected_race() -> Dictionary:
    ## Retorna {"map": "res://...", "position": Vector2}
    return {
        "map": selected_race_data.get("spawn_map", "res://world/maps/WorldMap.tscn"),
        "position": selected_race_data.get("spawn_pos", Vector2(640, 360))
    }

func select_race(race_dict: Dictionary) -> void:
    selected_race_data = race_dict

func select_class(class_dict: Dictionary) -> void:
    selected_class_data = class_dict

