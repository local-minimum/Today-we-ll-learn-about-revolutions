extends RigidBody3D
class_name PlayerBall

func _ready() -> void:
    body_entered.connect(_on_body_enter)

func _on_body_enter(body: Node) -> void:
    if body is RemovableThing:
        (body as RemovableThing).collide(self)
