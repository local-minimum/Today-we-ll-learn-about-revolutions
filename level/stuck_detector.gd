extends Area3D

@export var stuck_time: int = 1000
@export var resque_position: Node3D

var _bodies: Dictionary[RigidBody3D, int]

func _ready() -> void:
    body_entered.connect(_handle_body_entered)
    body_exited.connect(_handle_body_exited)
    set_process(false)

func _handle_body_entered(body: Node3D) -> void:
    if _bodies.is_empty():
        set_process(true)
    if body is RigidBody3D && !_bodies.has(body):
        _bodies[body as RigidBody3D] = Time.get_ticks_msec()

func _handle_body_exited(body: Node3D) -> void:
    _bodies.erase(body)
    if _bodies.is_empty():
        set_process(false)

func _process(_delta: float) -> void:
    var t = Time.get_ticks_msec()
    for body: RigidBody3D in _bodies:
        if t - _bodies[body] > stuck_time:
            body.linear_velocity = Vector3.ZERO
            body.angular_velocity = Vector3.ZERO
            body.global_position = resque_position.global_position
