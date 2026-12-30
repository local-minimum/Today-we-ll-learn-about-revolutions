extends Node3D
class_name Checkpoint

@export var checkpoint_spawn: Node3D
@export var ball_start_trail: BallTrail
@export var area: Area3D

var _checked: bool
static var _furthest_trail_checkpoint: BallTrail

func _ready() -> void:
    if ball_start_trail:
        area.body_entered.connect(_on_body_enter)

func _exit_tree() -> void:
    if _furthest_trail_checkpoint == ball_start_trail:
        _furthest_trail_checkpoint = null

func can_be_activated() -> bool:
    if _checked:
        return false

    if  ball_start_trail && _furthest_trail_checkpoint:
        return !ball_start_trail.has_forward_trail(_furthest_trail_checkpoint)

    return true

func _on_body_enter(body: Node3D) -> void:
    if body is PlayerBall && can_be_activated():
        _checked = true
        _furthest_trail_checkpoint = ball_start_trail
        (body as PlayerBall).reset_progress_attempts()
        var board: BoardSurface = BoardSurface.get_board_parent(self)
        if board:
            board.checkpoint = self
