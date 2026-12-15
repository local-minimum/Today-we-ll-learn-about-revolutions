extends Area3D

@export var things: Array[AppearingThing]
@export var delay: float = 0.1


func _ready() -> void:
    body_entered.connect(_on_body_enter)

func _on_body_enter(body: Node3D) -> void:
    if body is PlayerBall:
        body_entered.disconnect(_on_body_enter)

        for thing: AppearingThing in things:
            thing.appear()
            if delay > 0:
                await get_tree().create_timer(delay).timeout
