extends Area3D

@export var board: BoardController
@export var rocket: Rocket
@export var required_trail: BallTrail

func _ready() -> void:
    body_entered.connect(_on_enter_body)
    board.on_restore_game.connect(_on_restore_board)

func _on_restore_board() -> void:
    rocket.restore_rocket()

func _on_enter_body(body: Node3D) -> void:
    if body is PlayerBall && required_trail.is_triggered():
        rocket.launch()
