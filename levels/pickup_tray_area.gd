extends Area3D
class_name PickupArea

signal ball_entered_pickup()
signal ball_exited_pickup()

@export var board: BoardSurface
@export var resque_position: Node3D

func _ready() -> void:
    input_event.connect(_on_input_event)
    body_entered.connect(_handle_body_entered)
    body_exited.connect(_handle_body_exited)

func resque_ball(ball: PlayerBall) -> void:
    if ball.is_inside_tree() && resque_position.is_inside_tree():
        ball.linear_velocity = Vector3.ZERO
        ball.angular_velocity = Vector3.ZERO
        ball.global_position = resque_position.global_position

var _ball: PlayerBall

func has_ball() -> bool:
    return _ball != null

func _on_input_event(_camera: Node, event: InputEvent, _event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
    if event is InputEventMouseButton:
        if event.button_index == MOUSE_BUTTON_LEFT:
            respawn_ball.call_deferred()

func _handle_body_entered(body: Node3D) -> void:
    if body is PlayerBall:
        _ball = body
        ball_entered_pickup.emit()

func _handle_body_exited(body: Node3D) -> void:
    if _ball == body:
        _ball = null
        ball_exited_pickup.emit()

func respawn_ball() -> void:
    if _ball == null:
        return

    board.put_ball_into_play(_ball)
