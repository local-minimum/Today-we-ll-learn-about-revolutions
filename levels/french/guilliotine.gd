extends Checkpoint
class_name Guilliotine

@export var _blade: Node3D
@export var _fall_length: float = 0.24
@export var _delay_fall: float = 1.0
@export var _fall_time: float = 0.2
@export var _fall_down_time: float = 0.4
@export var _fall_reset_time: float = 1.0

var _blade_start: Vector3
var _can_fall: bool = true

func _ready() -> void:
    super._ready()
    _blade_start = _blade.position
    area.body_entered.connect(_on_fall_blade)


func fall_blade() -> void:
    var t: Tween = create_tween()
    t.tween_property(_blade, "position", _blade_start + Vector3.DOWN * _fall_length, _fall_time).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
    t.finished.connect(_after_fall)


func _on_fall_blade(body: Node3D) -> void:
    if body is not PlayerBall || !_can_fall:
        return

    _can_fall = false

    await get_tree().create_timer(_delay_fall).timeout

    var t: Tween = create_tween()
    t.tween_property(_blade, "position", _blade_start + Vector3.DOWN * _fall_length, _fall_time).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
    t.finished.connect(_after_fall)

func _after_fall() -> void:
    await get_tree().create_timer(_fall_down_time).timeout

    var t: Tween = create_tween()
    t.tween_property(_blade, "position", _blade_start, _fall_reset_time)
    t.finished.connect(
        func () -> void:
            _can_fall = true
    )
