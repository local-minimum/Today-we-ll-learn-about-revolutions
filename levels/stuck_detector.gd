extends Area3D
class_name StuckDetector

@export var stuck_time: int = 1000
@export var tray: PickupArea
@export var insta_teleport: Node3D

var _bodies: Dictionary[PlayerBall, int]

func _ready() -> void:
    body_entered.connect(_handle_body_entered)
    body_exited.connect(_handle_body_exited)
    set_process(false)

func _handle_body_entered(body: Node3D) -> void:
    if _bodies.is_empty():
        set_process(true)
    if body is PlayerBall && !_bodies.has(body):
        (body as PlayerBall).in_play = false
        _bodies[body as PlayerBall] = Time.get_ticks_msec()
        if insta_teleport:
            _teleport.call_deferred(body)

func _teleport(body: PlayerBall) -> void:
    body.linear_velocity = Vector3.ZERO
    body.angular_velocity = Vector3.ZERO
    body.global_position = insta_teleport.global_position

func _handle_body_exited(body: Node3D) -> void:
    _bodies.erase(body)
    if _bodies.is_empty():
        set_process(false)

func _process(_delta: float) -> void:
    var t = Time.get_ticks_msec()
    for body: PlayerBall in _bodies:
        if t - _bodies[body] > stuck_time:
            tray.resque_ball(body)
