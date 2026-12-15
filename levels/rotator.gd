extends MeshInstance3D


@export var speed: float = 10


func _process(delta: float) -> void:
    rotation_degrees.y += delta * speed
