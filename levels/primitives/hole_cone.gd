extends Node3D
class_name HoleCone

@export var _cone: MeshInstance3D
@export var _cone_body: StaticBody3D
@export var level: int = 1

func _ready() -> void:
    sync()

func sync() -> void:
    if level <= RevolutionSettings.holes_level:
        _cone.visible = true
        _cone_body.process_mode = Node.PROCESS_MODE_INHERIT
    else:
        _cone.visible = false
        _cone_body.process_mode = Node.PROCESS_MODE_DISABLED
