extends Checkpoint
class_name Smokestack

@export var smoke: GPUParticles3D

func _ready() -> void:
    super._ready()
    area.body_exited.connect(_on_body_enter)

func _on_body_enter(body: Node3D) -> void:
    if !_checked && body is PlayerBall && ball_start_trail.is_triggered():
        super._on_body_enter(body)
        smoke.emitting = true
