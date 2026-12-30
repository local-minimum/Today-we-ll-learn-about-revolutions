extends Control
class_name TitleScene

@export var _pause_menu: PackedScene
@export var unlock_level: int = 0
@export var settings_button: TextureButton
@export_file("*.tscn") var levels: Array[String]
@export var unknown_buttons: Array[TextureButton]
@export var known_buttons: Array[TextureButton]
@export var stats: Array[Label]
@export_file("*.ogg") var music: String
@export var guillotine: Guilliotine

@export var conveyor_ball: RigidBody3D
@export var conveyor_start_pos: Node3D
@export var conveyor_A: ConveyorZone
@export var conveyor_B: ConveyorZone
@export var conveyor_reset_ball_duration: float = 20.0

func _ready() -> void:
    AudioHub.play_music(music)

    for idx in levels.size():
        var ubtn: TextureButton = unknown_buttons[idx]
        var btn: TextureButton = known_buttons[idx]

        _sync_level_stat(idx)

        if idx < unlock_level || SaveGame.may_display_level_name(idx):
            ubtn.hide()
            btn.show()
            btn.pressed.connect(load_level.bind(idx))
            btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
            if idx == 0:
                btn.grab_focus.call_deferred()
        else:
            ubtn.show()
            btn.hide()
            if idx == 0:
                ubtn.grab_focus.call_deferred()

            ubtn.disabled = !SaveGame.may_select_level(idx)
            ubtn.pressed.connect(load_level.bind(idx))
            ubtn.mouse_default_cursor_shape = Control.CURSOR_ARROW if ubtn.disabled else Control.CURSOR_POINTING_HAND
            if ubtn.disabled:
                ubtn.modulate = Color.DIM_GRAY


var _show_best_time: bool = true

func _sync_level_stat(idx: int) -> void:
    var stat: Dictionary[StringName, int] = SaveGame.get_level_stats(idx)

    if stat[SaveGame.LVL_STAT_STARTS] == 0:
        stats[idx].hide()
    elif _show_best_time && stat.get(SaveGame.LVL_STAT_BEST_TIME, -1) >= 0:
        var balls: int = stat.get(SaveGame.LVL_STAT_BEST_ATTEMPTS, 1)
        stats[idx].text = "%.1fs (%s ball%s)" % [float(stat[SaveGame.LVL_STAT_BEST_TIME]) / 1000.0, balls, "s" if balls != 1 else ""]
        stats[idx].show()
    else:
        var wins: int = stat[SaveGame.LVL_STAT_COMPLETES]
        stats[idx].text = "%s / %s win%s" % [wins, stat[SaveGame.LVL_STAT_STARTS], "s" if wins != 1 else ""]
        stats[idx].show()

func load_level(idx: int) -> void:
    get_tree().change_scene_to_file(levels[idx])

func _on_press_settings() -> void:
    var menu: PauseMenu = _pause_menu.instantiate()
    add_child(menu)
    get_tree().paused = true
    menu.as_settings(settings_button)

func _on_texture_button_mouse_entered(btn: TextureButton) -> void:
    if btn.disabled:
        return

    var mod: Color = btn.modulate.srgb_to_linear()
    mod *= 2.0
    mod = mod.linear_to_srgb()
    btn.modulate = mod


func _on_texture_button_mouse_exited(btn: TextureButton) -> void:
    if btn.disabled:
        return

    btn.modulate = Color.WHITE


func _on_texture_button_button_down(btn: BaseButton) -> void:
    if btn.disabled:
        return

    btn.modulate = Color.WHITE


func _on_timer_timeout() -> void:
    guillotine.fall_blade()

    _show_best_time = !_show_best_time
    for idx in levels.size():
        _sync_level_stat(idx)


func _on_conveyor_1_enter_conveyor(body: RigidBody3D) -> void:
    if body != conveyor_ball:
        return

    if randf() < 0.5:
        conveyor_A.active = true
        conveyor_B.active = false
    else:
        conveyor_A.active = false
        conveyor_B.active = true

    await get_tree().create_timer(conveyor_reset_ball_duration).timeout
    conveyor_ball.global_position = conveyor_start_pos.global_position
    conveyor_ball.linear_velocity = Vector3.ZERO
    conveyor_ball.angular_velocity = Vector3.ZERO
