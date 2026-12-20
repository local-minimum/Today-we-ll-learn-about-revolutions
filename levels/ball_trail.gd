extends MeshInstance3D
class_name BallTrail

@export var previous_trail: BallTrail
@export var next_trail: BallTrail

@export var area: Area3D
@export_range(0.0, 1.0) var cascade_decay: float = 1.0 / 3.0
@export_range(0.0, 1.0) var base_visibiity: float = 0.2
@export var cascade_delay: float = 0.1

var _triggered: float

func is_triggered(threshold: float = 0.0) -> bool:
    if threshold == 0.0:
        return _triggered > 0.0
    return _triggered >= threshold

func can_trigger_line() -> bool:
    return previous_trail == null || previous_trail.is_triggered()

func force_trigger_line() -> void:
    _cascade_forward(1.0)

func has_forward_trail(trail: BallTrail) -> bool:
    var t: BallTrail = self
    while t != trail && t:
        t = t.next_trail
    return t == trail

func _ready() -> void:
    if previous_trail == self:
        push_error("%s previous trail is self" % [self])
    if next_trail == self:
        push_error("%s next trail is self" % [self])
    if next_trail && next_trail == previous_trail:
        push_error("%s has same previous and next trail" % [self])

    area.body_entered.connect(_on_body_entered)

    var mat: StandardMaterial3D = get_surface_override_material(0)
    if mat:
        mat = mat.duplicate()
    else:
        mat = mesh.surface_get_material(0).duplicate()
    set_surface_override_material(0, mat)
    mat.albedo_color.a = base_visibiity + (1 - base_visibiity) * _triggered if _triggered > 0.0 else 0.0

func _on_body_entered(body: Node3D) -> void:
    if body is not PlayerBall:
        return

    if !can_trigger_line():
        return

    _cascade_forward(1.0)

func _cascade_forward(trigger_value: float) -> void:
    _triggered = maxf(_triggered, trigger_value)
    var mat: StandardMaterial3D = get_surface_override_material(0)
    mat.albedo_color.a = base_visibiity + (1 - base_visibiity) * _triggered if _triggered > 0.0 else 0.0

    trigger_value -= cascade_decay

    if next_trail && trigger_value > 0.0:
        await get_tree().create_timer(cascade_delay).timeout
        next_trail._cascade_forward(trigger_value)

func reset_from_here() -> void:
    var t: BallTrail = self
    while t && t._triggered > 0.0:
        t._triggered = 0.0
        var mat: StandardMaterial3D = t.get_surface_override_material(0)
        mat.albedo_color.a = t.base_visibiity + (1 - t.base_visibiity) * t._triggered if t._triggered > 0.0 else 0.0

        t = t.next_trail
