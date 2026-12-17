extends MeshInstance3D
class_name Rocket

@export var engine: GPUParticles3D
@export var _wait_before_liftoff: float = 0.5
@export var _liftoff_acc: float = 0.1
@export var _flight_time: float = 10

var _velocity: float = 0
var _origin: Vector3

func _ready() -> void:
    _origin = position
    engine.emitting = false
    set_process(false)

func launch() -> void:
    if _restore_tween && _restore_tween.is_running():
        _restore_tween.kill()

    engine.emitting = true
    await get_tree().create_timer(_wait_before_liftoff).timeout
    set_process(true)
    await get_tree().create_timer(_flight_time).timeout
    set_process(false)

var _restore_tween: Tween

func restore_rocket() -> void:
    if _restore_tween && _restore_tween.is_running():
        _restore_tween.kill()

    set_process(false)
    _velocity = 0
    _restore_tween = create_tween()
    _restore_tween.tween_property(self, "position", _origin, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
    _restore_tween.finished.connect(
        func() -> void:
            await get_tree().create_timer(0.2).timeout
            engine.emitting = false
    )

func _process(delta: float) -> void:
    _velocity += delta * _liftoff_acc
    global_position += global_basis.y * _velocity
