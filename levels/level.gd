extends Node3D
class_name Level

static var _highest_level_completed: int = -1
static var _highest_level_revealed: int = -1

static func may_select_level(idx: int) -> bool:
    return idx <= _highest_level_completed + 1

static func may_display_level_name(idx: int) -> bool:
    return idx <= _highest_level_revealed

enum LevelId {
    FRENCH = 0,
    INDUSTRIAL = 1,
    HIPPIE_69 = 2,
    DDR = 3,
}

@export var board: BoardController
@export var _level_id: LevelId
@export_file("*.tscn") var _next_scene: String
@export var _next_scene_delay: float = 0.5

@export_file("*.mp3") var _narration: String
@export_file("*.mp3") var _music: String

func _ready() -> void:
    _highest_level_revealed = maxi(_highest_level_revealed, _level_id)

    board.game_completed.connect(_on_game_completed)

    if _narration:
        AudioHub.play_dialog(_narration)
    if _music:
        AudioHub.play_music(_music)

func _on_game_completed() -> void:
    _highest_level_completed = maxi(_highest_level_completed, _level_id)

    await get_tree().create_timer(_next_scene_delay).timeout

    if !_next_scene.is_empty():
        get_tree().change_scene_to_file(_next_scene)
