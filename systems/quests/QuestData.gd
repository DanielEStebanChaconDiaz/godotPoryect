class_name QuestData
extends Resource

enum QuestType { KILL, COLLECT, TALK, REACH }
enum QuestStatus { INACTIVE, ACTIVE, COMPLETED, FAILED }

@export var id: String = ""
@export var title: String = ""
@export var description: String = ""
@export var quest_type: QuestType = QuestType.KILL

@export_group("Objectives")
@export var target_id: String = ""      # ID enemigo, ítem o NPC
@export var required_amount: int = 1
var current_amount: int = 0

@export_group("Rewards")
@export var reward_experience: int = 50
@export var reward_gold: int = 0

var status: QuestStatus = QuestStatus.INACTIVE

func activate() -> void:
    status = QuestStatus.ACTIVE

func register_progress(amount: int = 1) -> void:
    if status != QuestStatus.ACTIVE:
        return
    current_amount = min(current_amount + amount, required_amount)
    if current_amount >= required_amount:
        status = QuestStatus.COMPLETED

func is_complete() -> bool:
    return status == QuestStatus.COMPLETED

func get_progress_text() -> String:
    return "%d / %d" % [current_amount, required_amount]