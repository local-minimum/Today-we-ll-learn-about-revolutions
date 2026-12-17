extends RigidBody3D
class_name PlayerBall

@export var _impulse_strength = 0.05

var in_play: bool

func _ready() -> void:
    body_entered.connect(_on_body_enter)

func _on_body_enter(body: Node) -> void:
    if body is RemovableThing:
        (body as RemovableThing).collide(self)

func push(impulse: Vector2) -> void:
    self.apply_impulse(Vector3(impulse.x, 0.0, impulse.y) * _impulse_strength)
