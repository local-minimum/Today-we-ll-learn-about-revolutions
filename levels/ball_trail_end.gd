extends BallTrail
class_name BallTrailEnd

enum LevelId {
    FRENCH = 0,
    INDUSTRIAL = 1,
    HIPPIE_69 = 2,
    DDR = 3,
}

@export var board: BoardController
@export var _level_id: LevelId
@export_file("*.tscn") var _next_scene: String
@export var _delay: float = 0.5

var _ending: bool

func _on_body_entered(body: Node3D) -> void:
    super._on_body_entered(body)

    if body is PlayerBall && !_ending && is_triggered(1.0):
        _ending = true
        var ball: PlayerBall = body
        ball.in_play = false
        board.restore_to_original_tilt(true)
        board.refuse_inputs = true

        push_warning("IMPLEMENT RECORD %s completed" % [LevelId.find_key(_level_id)])

        await get_tree().create_timer(_delay).timeout

        if !_next_scene.is_empty():
            get_tree().change_scene_to_file(_next_scene)
