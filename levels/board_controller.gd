extends Node3D
class_name BoardController

static var tilt_sensitivity_linear: float = 25.0:
    set(value):
        tilt_sensitivity_linear = clampf(value, 0.0, 100.0)
        tilt_sensitivity = tilt_sensitivity_linear / 100.0 * 60.0 + 5.0

static var tilt_sensitivity: float

static var active: BoardController

signal on_restore_game()
signal game_completed()
signal ball_waiting_for_player()
signal ball_in_play(ball: PlayerBall)

@export var _pause_menu: PackedScene
@export var _ball: PlayerBall
@export var _outer_frame: Node3D
@export var _inner_frame: Node3D
@export var _wheel_front: MeshInstance3D
@export var _wheel_side: MeshInstance3D
@export_range(0.0, 30.0) var _max_angle: float = 5.0
@export var _pickup: PickupArea
@export var _restore_time: float = 0.3
@export var _movable_camera: MoveableCamera

var _prev_movemnt: Vector2
var _movement: Vector2
var _restoring: bool
var refuse_inputs: bool

func _enter_tree() -> void:
    active = self

func _ready() -> void:
    tilt_sensitivity_linear = tilt_sensitivity_linear
    _pickup.ball_entered_pickup.connect(_on_ball_entered_tray)
    _pickup.ball_exited_pickup.connect(_on_ball_exited_tray)

    _outer_frame.rotation_degrees = Vector3.ZERO
    _inner_frame.rotation_degrees = Vector3.ZERO

func _exit_tree() -> void:
    if active == self:
        active = null

func _input(event: InputEvent) -> void:
    if event.is_action_pressed("pause") && _pause_menu:
        get_viewport().set_input_as_handled()
        var menu: CanvasLayer = _pause_menu.instantiate()
        add_child(menu)
        get_tree().paused = true

    if refuse_inputs:
        return

    if event.is_action("board_east") || event.is_action("board_west") || event.is_action("board_north") || event.is_action("board_south"):
        _prev_movemnt = _movement
        _movement = Input.get_vector("board_west", "board_east", "board_north", "board_south")

    elif event.is_action_pressed("respawn_ball") && _pickup && _pickup.has_ball():
        _pickup.respawn_ball.call_deferred()

    elif event.is_action_pressed("camera_zoom"):
        _movable_camera.toggle_zoom()


func _physics_process(delta: float) -> void:
    if _movement == Vector2.ZERO || _restoring:
        return

    var d: Vector2 = _movement * delta * tilt_sensitivity

    _outer_frame.rotation_degrees.x = clampf(_outer_frame.rotation_degrees.x + d.y, -_max_angle, _max_angle)
    _inner_frame.rotation_degrees.z = clampf(_inner_frame.rotation_degrees.z - d.x, -_max_angle, _max_angle)
    _wheel_side.rotation_degrees.z = clampf(_outer_frame.rotation_degrees.x * 10, -90, 90)
    _wheel_front.rotation_degrees.z = clampf(_inner_frame.rotation_degrees.z * 10, -90, 90)

    _impulse_ball()

func _on_ball_entered_tray() -> void:
    ball_waiting_for_player.emit()

func _on_ball_exited_tray() -> void:
    ball_in_play.emit(_ball)

func _impulse_ball() -> void:
    if !_ball || !_ball.in_play:
        return

    var impulse: Vector2 = Vector2.ZERO
    if _movement.x != 0 && signf(_movement.x) != signf(_prev_movemnt.x):
        impulse.x = signf(_movement.x)
    if _movement.y != 0 && signf(_movement.y) != signf(_prev_movemnt.y):
        impulse.y = signf(_movement.y)

    if impulse != Vector2.ZERO:
        var impulse_scale: float = clampf(tilt_sensitivity_linear, 0.0, 25.0) / 25.0
        if impulse_scale >= 1.0:
            # On higher sense make impulse up to 20% more pronounced
            impulse_scale = ((tilt_sensitivity_linear - 25.0) / 75.0) * 0.2 + 1.0
        else:
            # On low sense make impulse less pronounced but only slightly so
            impulse_scale = 0.3 + 0.7 * impulse_scale

        _ball.push(impulse * impulse_scale)

func restore_to_original_tilt(ending: bool = false) -> void:
    if _restoring:
        return

    _restoring = true
    if !ending:
        on_restore_game.emit()

    var t: Tween = create_tween()
    t.set_parallel(true)
    t.tween_property(_outer_frame, "rotation_degrees:x", 0.0, _restore_time).set_trans(Tween.TRANS_CIRC)
    t.tween_property(_inner_frame, "rotation_degrees:z", 0.0, _restore_time).set_trans(Tween.TRANS_CIRC)
    t.finished.connect(
        func () -> void:
            _restoring = false
    )

func complete_game() -> void:
        restore_to_original_tilt(true)
        refuse_inputs = true
        game_completed.emit()
