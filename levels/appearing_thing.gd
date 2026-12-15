extends Node3D
class_name AppearingThing

@export var static_body: StaticBody3D
@export var appear_elevation: float = 5.0
@export var appear_anim_time: float = 0.5

var _source_position: Vector3

func _ready() -> void:
    _source_position = position
    position = Vector3.UP * appear_elevation
    visible = false
    if static_body:
        static_body.process_mode = Node.PROCESS_MODE_DISABLED


func appear() -> void:
    visible = true
    if static_body:
        static_body.process_mode = Node.PROCESS_MODE_INHERIT

    var t: Tween = create_tween()
    t.tween_property(self, "position", _source_position, appear_anim_time).set_trans(Tween.TRANS_CUBIC)
