extends Node3D
class_name MovableHole

const _BOARD_COLLISION_LAYER: int = 2
const _HOLE_COLLISION_LAYER: int = 3

@export var board: BoardSurface
@export_range(0.1, 10.0) var _speed: float = 1
@export var _area: Area3D

var _movement: Vector2

func _ready() -> void:
    if _area:
        _area.body_entered.connect(_on_area_3d_body_entered)
        _area.body_exited.connect(_on_area_3d_body_exited)

func _physics_process(delta: float) -> void:
    if _movement == Vector2.ZERO || board == null:
        return

    position += Vector3(_movement.x, 0.0, _movement.y) * delta * _speed
    board.clamp_board_feature(self)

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
