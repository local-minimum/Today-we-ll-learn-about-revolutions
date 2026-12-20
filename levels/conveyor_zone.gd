extends Area3D
class_name ConveyorZone

@export_range(0.0, 100.0) var _force: float = 50.0

var active: bool = true
var _bodies: Array[PlayerBall]

func _ready() -> void:
    body_entered.connect(_handle_body_entered)
    body_exited.connect(_handle_body_exited)
    set_process(false)

func _handle_body_entered(body: Node3D) -> void:
    if _bodies.is_empty():
        set_process(true)
    if body is PlayerBall && !_bodies.has(body):
        _bodies.append(body)

func _handle_body_exited(body: Node3D) -> void:
    _bodies.erase(body)
    if _bodies.is_empty():
        set_process(false)

func _process(delta: float) -> void:
    if !active:
        return

    var f: Vector3 = global_basis.z * delta * _force
    for body: PlayerBall in _bodies:
        body.apply_force(f, Vector3.UP * 0.05)
