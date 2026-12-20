extends Control

@export var _btn: BaseButton
@export_file("*.tscn") var menu_scene: String

func _ready() -> void:
    _btn.grab_focus.call_deferred()

func _on_menu_button_button_down(btn: BaseButton) -> void:
    if btn.disabled:
        return

    var mod: Color = btn.modulate.srgb_to_linear()
    mod *= 2.0
    mod = mod.linear_to_srgb()
    btn.modulate = mod


func _on_menu_button_mouse_entered(btn: Control) -> void:
    if btn.disabled:
        return

    btn.modulate = Color.WHITE

func _on_menu_button_mouse_exited(btn: Control) -> void:
    if btn.disabled:
        return

    btn.modulate = Color.WHITE


func _on_menu_button_pressed() -> void:
    get_tree().change_scene_to_file(menu_scene)
