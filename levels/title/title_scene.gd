extends Control
class_name TitleScene

@export var unlock_level: int = 4
@export_file("*.tscn") var levels: Array[String]
@export var unknown_labels: Array[Control]
@export var known_labels: Array[Control]
@export var level_buttons: Array[LevelSelectButton]

@export var hover_color: Color
@export var hover_press_color: Color
@export var disable_color: Color


func _ready() -> void:
    for idx in levels.size():
        if idx == 0:
            level_buttons[idx].grab_focus.call_deferred()

        if idx < unlock_level:
            unknown_labels[idx].hide()
            known_labels[idx].show()
        else:
            unknown_labels[idx].show()
            known_labels[idx].hide()
            if idx != unlock_level:
                unknown_labels[idx].modulate *= 0.5
            else:
                level_buttons[idx].disabled = true


func load_level(idx: int) -> void:
    get_tree().change_scene_to_file(levels[idx])
