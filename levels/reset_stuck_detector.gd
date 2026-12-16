extends StuckDetector
class_name ResetConveyor

@export var board: BoardController

func _ready() -> void:
    body_entered.connect(_restore_tilt)
    super._ready()

func _restore_tilt(body: Node3D) -> void:
    if body is PlayerBall:
        board.restore_to_original_tilt()
