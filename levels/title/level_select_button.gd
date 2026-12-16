extends Button
class_name LevelSelectButton

@export var idx: int
@export var title: TitleScene

@export var unkown: Control
@export var known: Control

var _hovered: bool

func _ready() -> void:
    mouse_entered.connect(_on_mouse_entered)
    mouse_exited.connect(_on_mouse_exited)
    focus_entered.connect(_on_mouse_entered)
    focus_exited.connect(_on_mouse_exited)
    button_down.connect(_on_button_down)
    button_up.connect(_on_button_up)
    pressed.connect(_on_pressed)

func _on_mouse_entered() -> void:
    _hovered = true
    if title.unlock_level > idx:
        known.modulate = title.hover_color
    elif title.unlock_level == idx:
        unkown.modulate = title.hover_color

func _on_mouse_exited() -> void:
    _hovered = false
    if title.unlock_level >= idx:
        unkown.modulate = Color.WHITE
        known.modulate = Color.WHITE

func _on_button_down() -> void:
    if title.unlock_level > idx:
        known.modulate = title.hover_press_color
    elif title.unlock_level == idx:
        unkown.modulate = title.hover_press_color

func _on_button_up() -> void:
    if _hovered:
        _on_mouse_entered()

func _on_pressed() -> void:
    title.load_level(idx)
