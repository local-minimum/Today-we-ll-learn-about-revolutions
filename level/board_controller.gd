extends Node3D

@export var _inner_frame: Node3D
@export_range(0.0, 30.0) var _max_angle: float = 10.0
@export_range(0.0, 100.0) var _speed: float = 50.0
@export var _pickup: PickupArea

var _movement: Vector2

func _ready() -> void:
    rotation_degrees = Vector3.ZERO
    _inner_frame.rotation_degrees = Vector3.ZERO

func _input(event: InputEvent) -> void:
    if event.is_action("board_east") || event.is_action("board_west") || event.is_action("board_north") || event.is_action("board_south"):
        _movement = Input.get_vector("board_west", "board_east", "board_north", "board_south")

    elif event.is_action("respawn_ball") && _pickup && _pickup.has_ball():
        _pickup.respawn_ball.call_deferred()

func _physics_process(delta: float) -> void:
    if _movement == Vector2.ZERO:
        return

    var d: Vector2 = _movement * delta * _speed

    rotation_degrees.x = clampf(rotation_degrees.x + d.y, -_max_angle, _max_angle)
    _inner_frame.rotation_degrees.z = clampf(_inner_frame.rotation_degrees.z - d.x, -_max_angle, _max_angle)
