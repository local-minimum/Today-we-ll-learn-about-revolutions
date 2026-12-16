extends Node3D

@export var anim: AnimationPlayer
@export var _delay: float = 0.0

func _ready() -> void:
    if _delay > 0:
        await get_tree().create_timer(_delay).timeout
    anim.play("push")
