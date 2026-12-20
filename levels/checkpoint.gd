extends Node3D
class_name Checkpoint


@export var checkpoint_spawn: Node3D
@export var ball_start_trail: BallTrail
@export var area: Area3D

var _checked: bool

func _ready() -> void:
    if ball_start_trail:
        area.body_entered.connect(_on_body_enter)

func _on_body_enter(body: Node3D) -> void:
    if body is PlayerBall && !_checked:
        _checked = true
        var board: BoardSurface = BoardSurface.get_board_parent(self)
        if board:
            board.checkpoint = self
