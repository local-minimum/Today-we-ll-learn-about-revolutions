extends Area3D

@export var things: Array[AppearingThing]
@export var delay: float = 0.1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
    body_entered.connect(_on_body_enter, CONNECT_ONE_SHOT)

func _on_body_enter(body: Node3D) -> void:
    if body is RigidBody3D:
        for thing: AppearingThing in things:
            thing.appear()
            if delay > 0:
                await get_tree().create_timer(delay).timeout
