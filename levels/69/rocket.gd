extends MeshInstance3D

@export var engine: GPUParticles3D

func _ready() -> void:
    engine.emitting = false

func launch() -> void:
    engine.emitting = true
