extends VisualInstance3D
class_name BoardSurface

static var active: BoardSurface

@export var start_point: Node3D
@export var _board_collision_shape: CollisionShape3D
@export var _movable_holes: Array[MovableHole]
@export var _limits: Rect2 = Rect2(Vector2(-4.5, -4.5), Vector2(9.0, 9.0))
@export var _reset_trail_on_respawn: bool = false
@export var _trail_start: BallTrail
@export var checkpoint: Checkpoint

func update_cones_level() -> void:
    if !Engine.is_editor_hint() && is_node_ready():
        for hole: HoleCone in find_children("", "HoleCone"):
            hole.sync()

func _enter_tree() -> void:
    active = self

func _ready() -> void:
    if _board_collision_shape && has_method("bake_collision_shape"):
         _board_collision_shape.shape = ((self as VisualInstance3D) as CSGShape3D).bake_collision_shape()

    if _movable_holes:
        _claim_holes.call_deferred()

func _exit_tree() -> void:
    if active == self:
        active = null

func _claim_holes() -> void:
    for hole: MovableHole in _movable_holes:
        hole.reparent(self)
        hole.sync()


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

func _get_spawn_point() -> Node3D:
    if RevolutionSettings.use_checkpoints && checkpoint:
        if _reset_trail_on_respawn:
            checkpoint.ball_start_trail.reset_from_here()

        checkpoint.ball_start_trail.force_trigger_line()

        return checkpoint.checkpoint_spawn

    if _reset_trail_on_respawn:
        _trail_start.reset_from_here()

    return start_point

func put_ball_into_play(ball: PlayerBall) -> void:
    ball.linear_velocity = Vector3.ZERO
    ball.angular_velocity = Vector3.ZERO
    ball.global_position = _get_spawn_point().global_position
    ball.in_play = true
    ball.attempts += 1

static func get_board_parent(node: Node) -> BoardSurface:
    if node is BoardSurface:
        return node

    while node:
        node = node.get_parent()
        if node is BoardSurface:
            return node

    return null
