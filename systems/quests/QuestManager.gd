extends Node
## Autoload: QuestManager
## Ruta: res://systems/quests/QuestManager.gd

signal quest_started(quest: QuestData)
signal quest_completed(quest: QuestData)
signal quest_progress(quest: QuestData)

var _active_quests: Dictionary = {}    # id → QuestData
var _completed_quests: Array[String] = []

# ─────────────────────────────────────────────
#  GESTIÓN
# ─────────────────────────────────────────────
func start_quest(quest: QuestData) -> void:
    if _active_quests.has(quest.id) or quest.id in _completed_quests:
        return
    quest.activate()
    _active_quests[quest.id] = quest
    quest_started.emit(quest)

func register_kill(enemy_id: String, amount: int = 1) -> void:
    _progress_quests_of_type(QuestData.QuestType.KILL, enemy_id, amount)

func register_collect(item_id: String, amount: int = 1) -> void:
    _progress_quests_of_type(QuestData.QuestType.COLLECT, item_id, amount)

func register_talk(npc_id: String) -> void:
    _progress_quests_of_type(QuestData.QuestType.TALK, npc_id, 1)

func _progress_quests_of_type(type: QuestData.QuestType, target_id: String, amount: int) -> void:
    for quest_id in _active_quests.keys():
        var quest: QuestData = _active_quests[quest_id]
        if quest.quest_type == type and quest.target_id == target_id:
            quest.register_progress(amount)
            quest_progress.emit(quest)
            if quest.is_complete():
                _complete_quest(quest)

func _complete_quest(quest: QuestData) -> void:
    _active_quests.erase(quest.id)
    _completed_quests.append(quest.id)
    # Dar recompensas al jugador
    if GameManager.player != null:
        GameManager.player.stats.gain_experience(quest.reward_experience)
    quest_completed.emit(quest)

func get_active_quests() -> Array:
    return _active_quests.values()

func is_quest_done(quest_id: String) -> bool:
    return quest_id in _completed_quests