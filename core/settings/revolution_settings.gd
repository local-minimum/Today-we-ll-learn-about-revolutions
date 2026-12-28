class_name RevolutionSettings

const _DEBOUNCE_TIME = 0.5

static var _syncing: bool = false


static func initialize() -> void:
    _syncing = true
    use_checkpoints = SettingsProvider.get_settingb(_USE_CHECKPOINTS, use_checkpoints)
    holes_level = SettingsProvider.get_settingi(_HOLES_LEVEL, holes_level)
    tilt_sensitivity_linear = SettingsProvider.get_settingf(_TILT_SENSE, tilt_sensitivity_linear)
    _syncing = false

static func reset_default() -> void:
    use_checkpoints = true
    holes_level = 0

const _ROOT: StringName = "custom."
const _USE_CHECKPOINTS: StringName = "%scheckpoints" % _ROOT
const _HOLES_LEVEL: StringName = "%sholes" % _ROOT
const _TILT_SENSE: StringName = "%stilt-sense" % _ROOT

static var use_checkpoints: bool = true:
    set(value):
        use_checkpoints = value
        Level.use_checkpoints = value

        if !_syncing:
            await SettingsProvider.get_tree().create_timer(_DEBOUNCE_TIME).timeout
            if use_checkpoints == value:
                SettingsProvider.set_settingb(_USE_CHECKPOINTS, value)

static var holes_level: int = 0:
    set(value):
        holes_level = value
        if BoardSurface.active:
            BoardSurface.active.update_cones_level()

        if !_syncing:
            await SettingsProvider.get_tree().create_timer(_DEBOUNCE_TIME).timeout
            if holes_level == value:
                SettingsProvider.set_settingi(_HOLES_LEVEL, value)

static var tilt_sensitivity_linear: float = 25.0:
    set(value):
        tilt_sensitivity_linear = clampf(value, 0.0, 100.0)
        BoardController.tilt_sensitivity = tilt_sensitivity_linear / 100.0 * 60.0 + 5.0

        if !_syncing:
            await SettingsProvider.get_tree().create_timer(_DEBOUNCE_TIME).timeout
            if tilt_sensitivity_linear == value:
                SettingsProvider.set_settingf(_TILT_SENSE, value)
