extends CanvasLayer
class_name PauseMenu

@export var checkpoints: CheckButton
@export var subtitles: CheckButton
@export var sensitivity: HSlider
@export var holes_buttons: Array[Button]
@export var master_volume_slider: HSlider
@export var music_volume_slider: HSlider
@export var dialog_volume_slider: HSlider
@export var sfx_volume_slider: HSlider
@export var resume_btn: Button
@export var main_menu_btn: Button
@export_file("*.tscn") var main_menu: String

static var show_subtitles: bool = true
static var use_checkpoints: bool = true
static var tilt_sensitivity: float = 25.0
static var tilt_sensitivity_scaled: float:
    get():
        return tilt_sensitivity / 100.0 * 60.0 + 5.0

static var holes_level: int = 0

func _ready() -> void:
    subtitles.button_pressed =  show_subtitles
    subtitles.toggled.connect(_on_subtitles_toggled)

    checkpoints.button_pressed = use_checkpoints
    checkpoints.toggled.connect(_on_checkpoints_toggled)

    sensitivity.value = tilt_sensitivity
    sensitivity.value_changed.connect(_on_sensitivity_changed)

    for btn: Button in holes_buttons:
        if btn.get_meta("holes_level", 0) == holes_level:
            btn.press()

        btn.pressed.connect(_on_holes_button_pressed.bind(btn))

    master_volume_slider.value = AudioHub.master_volume
    music_volume_slider.value = AudioHub.music_volume
    dialog_volume_slider.value = AudioHub.dialog_volume
    sfx_volume_slider.value = AudioHub.sfx_volume

    master_volume_slider.value_changed.connect(_on_volume_change.bind(master_volume_slider))
    music_volume_slider.value_changed.connect(_on_volume_change.bind(music_volume_slider))
    dialog_volume_slider.value_changed.connect(_on_volume_change.bind(dialog_volume_slider))
    sfx_volume_slider.value_changed.connect(_on_volume_change.bind(sfx_volume_slider))

    resume_btn.pressed.connect(_on_resume)
    main_menu_btn.pressed.connect(_on_main_menu)

    resume_btn.grab_focus.call_deferred()

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("pause"):
        _on_resume()

func _on_subtitles_toggled(toggle_on: bool) -> void:
    show_subtitles = toggle_on
    if Subtitles.active:
        Subtitles.active.toggle_subtitles(toggle_on)

func _on_holes_button_pressed(btn: Button) -> void:
    holes_level = btn.get_meta("holes_level", 0)
    if BoardSurface.active:
        BoardSurface.active.update_cones_level()

func _on_checkpoints_toggled(toggled_on: bool) -> void:
    use_checkpoints = toggled_on

func _on_sensitivity_changed(value: float) -> void:
    tilt_sensitivity = value

func _on_volume_change(value: float, slider: HSlider) -> void:
    if slider == music_volume_slider:
        AudioHub.music_volume = value
    elif slider == dialog_volume_slider:
        AudioHub.dialog_volume = value
    elif slider == sfx_volume_slider:
        AudioHub.sfx_volume = value
    elif slider == master_volume_slider:
        AudioHub.master_volume = value

func _on_resume() -> void:
    get_tree().paused = false
    queue_free()

func _on_main_menu() -> void:
    AudioHub.stop_dialog(true)
    get_tree().paused = false
    get_tree().change_scene_to_file(main_menu)
