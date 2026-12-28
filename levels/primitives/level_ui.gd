extends CanvasLayer
class_name LevelUI

@export var respawn_hint: Control
@export var no_checkpoints: Control
@export var settings_hint: Control

func _ready() -> void:
    respawn_hint.hide()
    settings_hint.hide()
    no_checkpoints.visible = !RevolutionSettings.use_checkpoints
