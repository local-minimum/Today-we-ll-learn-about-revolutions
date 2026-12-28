extends Node3D
class_name Level

static var use_checkpoints: bool = true:
    set(value):
        use_checkpoints = value
        if active:
            active._level_ui.no_checkpoints.visible = !value

static var active: Level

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

@export var cam: MoveableCamera

@export var board: BoardController
@export var _level_id: LevelId
@export_file("*.tscn") var _next_scene: String
@export var _next_scene_delay: float = 0.5

@export var _delay_narration: float = 1.0
@export_file("*.mp3") var _narration: String
@export_file("*.ogg") var _music: String
@export var _poem_delay: float = 2.0
@export_file("*.mp3") var _poem: String

@export var _intertitle_layer: CanvasLayer
@export var _intertitle_bg: Control
@export var _intertitle_contents: Control
@export var _intertitle_modulate_color: Color = Color.ANTIQUE_WHITE
@export var _intertitle_show_time: float  = 2.0

@export var _level_ui: LevelUI

@export var _skip_icon: SkipIcon

func _ready() -> void:
    active = self
    set_process_input(false)
    set_process(false)

    _skip_icon.hide()
    _highest_level_revealed = maxi(_highest_level_revealed, _level_id)

    board.refuse_inputs = true
    board.game_completed.connect(_on_game_completed)
    board.ball_in_play.connect(_on_ball_in_play)
    board.ball_waiting_for_player.connect(_on_ball_waiting_for_player)


    if _music:
        AudioHub.play_music(_music)

    _show_intertitle()

func _exit_tree() -> void:
    if active == self:
        active = null

var _game_completed: bool
var _dialog_completed: bool

var _show_respawn_hint: bool

func _on_ball_waiting_for_player() -> void:
    if _game_completed:
        return

    _show_respawn_hint = true

    await get_tree().create_timer(2.0).timeout
    if _show_respawn_hint:
        _level_ui.respawn_hint.show()

func _on_ball_in_play(ball: PlayerBall) -> void:
    _show_respawn_hint = false
    _level_ui.respawn_hint.hide()
    if ball.attempts == 4 || ball.attempts == 8 || ball.attempts == 13:
        _level_ui.settings_hint.show()
        await get_tree().create_timer(6.0).timeout
        _level_ui.settings_hint.hide()

func _on_game_completed() -> void:
    if !_dialog_completed:
        _enable_skip.call_deferred()


    _highest_level_completed = maxi(_highest_level_completed, _level_id)
    _game_completed = true

    if _dialog_completed:
        _change_scene()

func _enable_skip() -> void:
    await get_tree().create_timer(0.25).timeout
    set_process_input(true)
    set_process(true)

func _show_intertitle() -> void:
    _intertitle_layer.visible = true
    _intertitle_bg.modulate = _intertitle_modulate_color
    _intertitle_contents.modulate = Color(_intertitle_modulate_color, 0)
    var t: Tween = create_tween()
    t.tween_property(_intertitle_contents, "modulate", Color(_intertitle_modulate_color, 1.0), 0.3)
    t.finished.connect(func() -> void:
        _hide_intertitle()
    )

func _hide_intertitle() -> void:
    await get_tree().create_timer(_intertitle_show_time).timeout

    var t: Tween = create_tween()
    t.set_parallel(true)
    t.tween_property(_intertitle_contents, "modulate", Color(_intertitle_modulate_color, 0), 0.5)
    t.tween_property(_intertitle_bg, "modulate", Color(_intertitle_modulate_color, 0), 0.75)
    t.finished.connect(func() -> void:
        _intertitle_layer.queue_free()
        board.refuse_inputs = false
        cam.set_process(true)

        if _narration:
            await get_tree().create_timer(_delay_narration).timeout
            AudioHub.dialog_finished.connect(_handle_dialog_finished)
            var subs: SubbedAudio = SubbedAudio.new()
            subs.audio_path = _narration
            subs.play()
    )

func _handle_dialog_finished(dialog: String) -> void:
    if dialog == _narration:
        if !_game_completed && _poem_delay && _poem:
            await get_tree().create_timer(_poem_delay).timeout

        if _poem:
            var subs: SubbedAudio = SubbedAudio.new()
            subs.audio_path = _poem
            subs.play()
        elif _game_completed:
            _change_scene()
    elif dialog == _poem:
        _dialog_completed = true
        if _game_completed:
            _change_scene()

func _change_scene(wait: bool = true) -> void:
    if wait:
        await get_tree().create_timer(_next_scene_delay).timeout

    AudioHub.stop_dialog(true)

    if !_next_scene.is_empty():
        get_tree().change_scene_to_file(_next_scene)


var _press_start: int
var _pressing: bool
func _input(event: InputEvent) -> void:
    if !_pressing && event.is_pressed():
        _press_start = Time.get_ticks_msec()
        _pressing = true
        _skip_icon.show()
    elif event.is_released():
        _pressing = false
        _skip_icon.hide()


func _process(_delta: float) -> void:
    if !_pressing:
        return

    var progress: float = clampf(float(Time.get_ticks_msec() - _press_start) / 20.0, 0.0, 100.0)
    _skip_icon.progress = progress
    if progress >= 100.0:
        _pressing = false
        set_process_input(false)
        set_process(false)
        _change_scene(false)
