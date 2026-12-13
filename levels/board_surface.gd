extends CSGShape3D
class_name BoardSurface

@export var start_point: Node3D
@export var _board_collision_shape: CollisionShape3D
@export var _movable_holes: Array[MovableHole]
@export var _limits: Rect2 = Rect2(Vector2(-4.5, -4.5), Vector2(9.0, 9.0))

func _ready() -> void:
    if _board_collision_shape:
        _board_collision_shape.shape = bake_collision_shape()

    _claim_holes.call_deferred()

func _claim_holes() -> void:
    for hole: MovableHole in _movable_holes:
        hole.reparent(self)
        hole.board = self


func clamp_board_feature(feature: Node3D) -> void:
    if feature.get_parent_node_3d() != self:
        return

    if feature.position.x < _limits.position.x:
        feature.position.x = _limits.position.x
    elif feature.position.x > _limits.end.x:
        feature.position.x = _limits.end.x

    if feature.position.z < _limits.position.y:
        feature.position.z = _limits.position.y
    elif feature.position.z > _limits.end.y:
        feature.position.z = _limits.end.y
