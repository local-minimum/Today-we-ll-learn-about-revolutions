extends Control
class_name TitleScene

@export var _pause_menu: PackedScene
@export var unlock_level: int = 0
@export_file("*.tscn") var levels: Array[String]
@export var unknown_buttons: Array[TextureButton]
@export var known_buttons: Array[TextureButton]
@export_file("*.ogg") var music: String
@export var guillotine: Guilliotine

func _ready() -> void:
    AudioHub.play_music(music)

    for idx in levels.size():
        var ubtn: TextureButton = unknown_buttons[idx]
        var btn: TextureButton = known_buttons[idx]

        if idx < unlock_level || Level.may_display_level_name(idx):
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

            ubtn.disabled = !Level.may_select_level(idx)
            ubtn.pressed.connect(load_level.bind(idx))
            ubtn.mouse_default_cursor_shape = Control.CURSOR_ARROW if ubtn.disabled else Control.CURSOR_POINTING_HAND
            if ubtn.disabled:
                ubtn.modulate = Color.DIM_GRAY


func load_level(idx: int) -> void:
    get_tree().change_scene_to_file(levels[idx])

func _on_press_settings() -> void:
    var menu: PauseMenu = _pause_menu.instantiate()
    add_child(menu)
    get_tree().paused = true
    menu.as_settings()

func _on_toggle_checkpoints(is_toggled: bool) -> void:
    Level.use_checkpoints = is_toggled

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
