extends Node
class_name _SaveGame

func _ready() -> void:
    SaveProvider.file_path = "user://game.save"

const _HIGHEST_LVL_REVEALED: StringName = "revealed"
const _HIGHEST_LVL_COMPLETED: StringName = "completed"
const _LEVEL_STARTED: StringName = "lvl.%s.starts"
const _LEVEL_COMPLETED: StringName = "lvl.%s.completes"
const _LEVEL_RECORD_TIME: StringName = "lvl.%s.record.time"
const _LEVEL_RECORD_ATTEMPTS: StringName = "lvl.%s.record.attempts"

var _highest_level_completed: int = -1:
    get():
        return SaveProvider.get_valuei(_HIGHEST_LVL_COMPLETED, -1)

var _highest_level_revealed: int = -1:
    get():
        return SaveProvider.get_valuei(_HIGHEST_LVL_REVEALED, -1)

func clear() -> void:
    SaveProvider.clear()

func may_select_level(idx: int) -> bool:
    return idx <= _highest_level_completed + 1

func may_display_level_name(idx: int) -> bool:
    return idx <= _highest_level_revealed

func record_started(level_id: Level.LevelId) -> void:
    SaveProvider.set_valuei(_HIGHEST_LVL_REVEALED, maxi(_highest_level_revealed, level_id))
    var key: StringName = _LEVEL_STARTED % [level_id]
    SaveProvider.set_valuei(key, SaveProvider.get_valuei(key, 0) + 1)

func record_completed(level_id: Level.LevelId, attempts: int, play_time: int) -> void:
    SaveProvider.set_valuei(_HIGHEST_LVL_COMPLETED, maxi(_highest_level_completed, level_id))
    var count_key: StringName = _LEVEL_COMPLETED % [level_id]
    SaveProvider.set_valuei(count_key, SaveProvider.get_valuei(count_key, 0) + 1)

    var record_time_key: StringName = _LEVEL_RECORD_TIME % [level_id]
    var record_attempts_key: StringName = _LEVEL_RECORD_ATTEMPTS % [level_id]

    var record: int = SaveProvider.get_valuei(record_time_key, -1)
    var record_attempts: int = SaveProvider.get_valuei(record_attempts_key, -1)

    if record < 0 || play_time < record || play_time == record && attempts < record_attempts:
        SaveProvider.set_valuei(record_time_key, play_time)
        SaveProvider.set_valuei(record_attempts_key, attempts)

const LVL_STAT_STARTS: StringName = "starts"
const LVL_STAT_COMPLETES: StringName = "completes"
const LVL_STAT_BEST_TIME: StringName = "best_time"
const LVL_STAT_BEST_ATTEMPTS: StringName = "best_attempts"

func get_level_stats(level_id: Level.LevelId) -> Dictionary[StringName, int]:
    var stats: Dictionary[StringName, int] = {
        LVL_STAT_STARTS: SaveProvider.get_valuei(_LEVEL_STARTED % level_id),
        LVL_STAT_COMPLETES: SaveProvider.get_valuei(_LEVEL_COMPLETED % level_id),
    }
    var best_time: int =  SaveProvider.get_valuei(_LEVEL_RECORD_TIME % level_id, -1)
    if best_time >= 0:
        stats[LVL_STAT_BEST_TIME] = best_time

    var best_attempts: int = SaveProvider.get_valuei(_LEVEL_RECORD_ATTEMPTS % level_id, 0)
    if best_attempts > 0:
        stats[LVL_STAT_BEST_ATTEMPTS] = best_attempts

    return stats
