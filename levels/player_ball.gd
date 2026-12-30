extends RigidBody3D
class_name PlayerBall

@export var _impulse_strength = 0.05
@export_file("*.mp3") var _roll_sfx: Array[String]

var _playing_sfx: String
var in_play: bool
var target: Node3D
var attempts: int:
    set(value):
        var delta: int = value - attempts
        attempts = value
        if delta > 0:
            _progress_attempts += delta

var _progress_attempts: int

func _ready() -> void:
    body_entered.connect(_on_body_enter)
    AudioHub.sfx_finished.connect(_on_sfx_finished)

func _on_sfx_finished(sfx: String) -> void:
    if _playing_sfx == sfx:
        _playing_sfx = ""

func _on_body_enter(body: Node) -> void:
    if body is RemovableThing:
        (body as RemovableThing).collide(self)

func reset_progress_attempts() -> void:
    _progress_attempts = 1

func get_progress_attempts() -> int:
    return _progress_attempts

func push(impulse: Vector2) -> void:
    self.apply_impulse(Vector3(impulse.x, 0.0, impulse.y) * _impulse_strength)

func _process(delta: float) -> void:
    if !in_play:
        if target:
            global_position = global_position.lerp(target.global_position, 5.0 * delta)
        return

    var sq_vel = angular_velocity.length_squared()
    if sq_vel < 10:
        if _playing_sfx && AudioHub.stop_sfx(_playing_sfx):
            _playing_sfx = ""
    elif _playing_sfx == "" && sq_vel > 10:
        _playing_sfx = _roll_sfx.pick_random()
        AudioHub.play_sfx(_playing_sfx, 0.2)
