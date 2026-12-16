extends RigidBody3D
class_name PlayerBall

const IMPULSE_STRENGTH = 2.0

var _movement: Vector2


func _ready() -> void:
    body_entered.connect(_on_body_enter)

func _on_body_enter(body: Node) -> void:
    if body is RemovableThing:
        (body as RemovableThing).collide(self)

func _input(event: InputEvent) -> void:
    if event.is_action("board_east") || event.is_action("board_west") || event.is_action("board_north") || event.is_action("board_south"):
        _movement = Input.get_vector("board_west", "board_east", "board_north", "board_south")

func _physics_process(_delta: float) -> void:
    if _movement == Vector2.ZERO:
        return

    self.apply_impulse(Vector3(_movement[0], 0.0, _movement[1]) * IMPULSE_STRENGTH * _delta)
