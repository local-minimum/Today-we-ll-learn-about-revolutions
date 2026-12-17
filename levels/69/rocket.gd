extends MeshInstance3D

@export var engine: GPUParticles3D

func launch() -> void:
    engine.emitting = true
