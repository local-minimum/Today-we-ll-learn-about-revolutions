extends Checkpoint

@export var _required_threshold: float = 0.4
@export var hearts: GPUParticles3D

func _ready() -> void:
    super._ready()
    area.body_exited.connect(_on_body_exit)


func _on_body_enter(body: Node3D) -> void:
    print_debug("Bra trail is %s" % [ball_start_trail._triggered])
    if body is PlayerBall && ball_start_trail.is_triggered(_required_threshold):
        super._on_body_enter(body)
        hearts.emitting = true


func _on_body_exit(body: Node3D) -> void:
    _on_body_enter(body)
