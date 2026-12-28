extends Node
class_name _GameSettings

signal change_input_method


@warning_ignore_start("unused_signal")
# Block of signals called from general settings module
signal toggle_handedness(handedness: GeneralSettings.Handedness)
signal toggle_mouse_y_inverted(inverted: bool)
signal change_mouse_sensitivity(sensitivity: float)
signal change_joy_sensitivity(sensitivity: float)
signal toggle_joy_y_inverted(inverted: bool)
signal change_motion_sickness(level: GeneralSettings.MotionSickness)
signal change_pointer_setting(setting: GeneralSettings.PointerSetting, value: Variant)

# Block of signals called from video settings
signal change_fov(fov: float)
@warning_ignore_restore("unused_signal")

var active_input_method: BindingSettings.InputMethod = BindingSettings.InputMethod.KEYBOARD_AND_MOUSE:
    set(value):
        if active_input_method != value:
            active_input_method = value
            change_input_method.emit(value)

var _considered_input_method: BindingSettings.InputMethod

func _enter_tree() -> void:
    process_mode = Node.PROCESS_MODE_ALWAYS
    GeneralSettings.initialize()
    AudioSettings.initialize()
    BindingSettings.initialize()
    VideoSettings.initialize()
    RevolutionSettings.initialize()

func reset_defaults() -> void:
    GeneralSettings.reset_default()
    AudioSettings.reset_default()
    BindingSettings.reset_default()
    VideoSettings.reset_default()
    RevolutionSettings.reset_default()

func _ready() -> void:
    _considered_input_method = active_input_method
    #GameAnalytics.initialize(_load_settings())

func _load_settings(file_path: String = "res://settings.json") -> Dictionary:
    if !FileAccess.file_exists(file_path):
        push_warning("Settings file '%s' does not exist" % file_path)
        return {}

    var file: FileAccess = FileAccess.open(file_path, FileAccess.READ)

    if file == null:
        push_error("Could not open file at '%s' with read permissions" % file_path)
        return {}

    var json: JSON = JSON.new()
    if json.parse(file.get_line()) == OK:
        return json.data

    push_error("Failed to parse json in '%s'" % file_path)
    return {}


func process_input(event: InputEvent) -> void:
    if BindingSettings.is_valid_action_event(event, BindingSettings.InputMethod.KEYBOARD_AND_MOUSE, true):
        _consider_switch_to(BindingSettings.InputMethod.KEYBOARD_AND_MOUSE)
    elif BindingSettings.is_valid_action_event(event, BindingSettings.InputMethod.JOYPAD):
        _consider_switch_to(BindingSettings.InputMethod.JOYPAD)

func _consider_switch_to(im: BindingSettings.InputMethod) -> void:
    if im == _considered_input_method:
        return

    _considered_input_method = im
    await get_tree().create_timer(0.1).timeout
    if im == _considered_input_method:
        active_input_method = im
