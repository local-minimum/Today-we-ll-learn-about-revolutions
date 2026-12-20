class_name MoveableCamera
extends Node3D

const CAM_SPEED = 2.0
const ZOOM_SPEED = 1.0

var _zoomed: bool = false;
var _zoom_tween: Tween

@export var ball: PlayerBall
@export var cam: Camera3D

func _ready() -> void:
    set_process(false)

func _process(delta: float) -> void:
    var pos_x = clampf(ball.position.x, -0.75, 0.75)
    var pos_z = clampf(ball.position.z, -1.0, 1.0)

    self.position.x = lerpf(self.position.x, pos_x, CAM_SPEED * delta)
    self.position.z = lerpf(self.position.z, pos_z, CAM_SPEED * delta)


func toggle_zoom() -> void:
    if _zoom_tween and _zoom_tween.is_running():
        _zoom_tween.kill()

    _zoom_tween = create_tween()

    if _zoomed:
        _zoom_tween.tween_property(cam, "fov", 20.0, ZOOM_SPEED)
    else:
        _zoom_tween.tween_property(cam, "fov", 40.0, ZOOM_SPEED)

    _zoomed = !_zoomed
