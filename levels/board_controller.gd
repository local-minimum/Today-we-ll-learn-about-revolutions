extends Node3D
class_name BoardController

@export var _outer_frame: Node3D
@export var _inner_frame: Node3D
@export_range(0.0, 30.0) var _max_angle: float = 5.0
@export_range(0.0, 100.0) var _speed: float = 20.0
@export var _pickup: PickupArea
@export var _restore_time: float = 0.3

var _movement: Vector2
var _restoring: bool

func _ready() -> void:
    _outer_frame.rotation_degrees = Vector3.ZERO
    _inner_frame.rotation_degrees = Vector3.ZERO

func _input(event: InputEvent) -> void:
    if event.is_action("board_east") || event.is_action("board_west") || event.is_action("board_north") || event.is_action("board_south"):
        _movement = Input.get_vector("board_west", "board_east", "board_north", "board_south")

    elif event.is_action("respawn_ball") && _pickup && _pickup.has_ball():
        _pickup.respawn_ball.call_deferred()

func _physics_process(delta: float) -> void:
    if _movement == Vector2.ZERO || _restoring:
        return

    var d: Vector2 = _movement * delta * _speed

    _outer_frame.rotation_degrees.x = clampf(_outer_frame.rotation_degrees.x + d.y, -_max_angle, _max_angle)
    _inner_frame.rotation_degrees.z = clampf(_inner_frame.rotation_degrees.z - d.x, -_max_angle, _max_angle)


func restore_to_original_tilt() -> void:
    if _restoring:
        return

    _restoring = true

    var t: Tween = create_tween()
    t.set_parallel(true)
    t.tween_property(_outer_frame, "rotation_degrees:x", 0.0, _restore_time).set_trans(Tween.TRANS_CIRC)
    t.tween_property(_inner_frame, "rotation_degrees:z", 0.0, _restore_time).set_trans(Tween.TRANS_CIRC)
    t.finished.connect(
        func () -> void:
            _restoring = false
    )
