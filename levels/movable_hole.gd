extends HoleShape
class_name MovableHole

const _BOARD_COLLISION_LAYER: int = 2
const _HOLE_COLLISION_LAYER: int = 3

@export_range(0.1, 10.0) var _speed: float = 1
@export var _area: Area3D
@export var _checkpoints: Array[Node3D]
@export var _checkpoint_rest: float = 1.0


var _run: float
var _next: int

func _ready() -> void:
    _run = -_checkpoint_rest

    if _area:
        _area.body_entered.connect(_on_area_3d_body_entered)
        _area.body_exited.connect(_on_area_3d_body_exited)

func _physics_process(delta: float) -> void:
    _run += delta
    if _run < 0 || _checkpoints.is_empty():
        return

    var target: Node3D = _checkpoints[_next]
    var remain: Vector3 = (target.position - position)
    var dir: Vector3 = remain.normalized()
    dir *= _speed * delta

    if dir.length_squared() > remain.length_squared():
        position = target.position
        _next = posmod(_next + 1, _checkpoints.size())
        _run = -_checkpoint_rest
    else:
        position += dir

func _on_area_3d_body_entered(body: Node3D) -> void:
    if body is RigidBody3D:
        var rb: RigidBody3D = body
        rb.set_collision_mask_value(_BOARD_COLLISION_LAYER, false)
        rb.set_collision_mask_value(_HOLE_COLLISION_LAYER, true)

func _on_area_3d_body_exited(body: Node3D) -> void:
    if body is RigidBody3D:
        var rb: RigidBody3D = body
        rb.set_collision_mask_value(_BOARD_COLLISION_LAYER, true)
        rb.set_collision_mask_value(_HOLE_COLLISION_LAYER, false)
