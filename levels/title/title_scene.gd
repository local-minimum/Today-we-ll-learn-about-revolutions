extends Control
class_name TitleScene

@export var unlock_level: int = 0
@export_file("*.tscn") var levels: Array[String]
@export var unknown_buttons: Array[Button]
@export var known_buttons: Array[Button]

func _ready() -> void:
    for idx in levels.size():
        var ubtn: Button = unknown_buttons[idx]
        var btn: Button = known_buttons[idx]

        if idx < unlock_level || Level.may_display_level_name(idx):
            ubtn.hide()
            btn.show()
            btn.pressed.connect(load_level.bind(idx))
            if idx == 0:
                btn.grab_focus.call_deferred()
        else:
            ubtn.show()
            btn.hide()
            if idx == 0:
                ubtn.grab_focus.call_deferred()

            ubtn.disabled = !Level.may_select_level(idx)
            ubtn.pressed.connect(load_level.bind(idx))
            #level_buttons[idx].mouse_default_cursor_shape = Control.CURSOR_ARROW


func load_level(idx: int) -> void:
    get_tree().change_scene_to_file(levels[idx])
