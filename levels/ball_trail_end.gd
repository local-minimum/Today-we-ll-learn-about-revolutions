extends BallTrail
class_name BallTrailEnd

var _ending: bool

@export var board: BoardController

func _on_body_entered(body: Node3D) -> void:
    super._on_body_entered(body)

    if body is PlayerBall && !_ending && is_triggered(1.0):
        _ending = true
        var ball: PlayerBall = body
        ball.in_play = false
        ball.freeze = true
        ball.target = area
        board.complete_game()
