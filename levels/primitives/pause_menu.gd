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
@export var restore_btn: Button
@export var status: Label
@export_file("*.tscn") var main_menu: String

var _return_focus_to: Control

func _ready() -> void:
    _sync()

    subtitles.toggled.connect(_on_subtitles_toggled)
    checkpoints.toggled.connect(_on_checkpoints_toggled)
    sensitivity.value_changed.connect(_on_sensitivity_changed)

    for btn: Button in holes_buttons:
        btn.pressed.connect(_on_holes_button_pressed.bind(btn))

    master_volume_slider.value_changed.connect(_on_volume_change.bind(master_volume_slider))
    music_volume_slider.value_changed.connect(_on_volume_change.bind(music_volume_slider))
    dialog_volume_slider.value_changed.connect(_on_volume_change.bind(dialog_volume_slider))
    sfx_volume_slider.value_changed.connect(_on_volume_change.bind(sfx_volume_slider))

    resume_btn.pressed.connect(_on_resume)
    main_menu_btn.pressed.connect(_on_main_menu)
    restore_btn.pressed.connect(_on_restore_defaults)

    resume_btn.grab_focus.call_deferred()

func _sync() -> void:
    subtitles.button_pressed = GeneralSettings.subtitles
    checkpoints.button_pressed = RevolutionSettings.use_checkpoints
    sensitivity.value = RevolutionSettings.tilt_sensitivity_linear

    for btn: Button in holes_buttons:
        if btn.get_meta("holes_level", 0) == RevolutionSettings.holes_level:
            btn.press()
            break

    master_volume_slider.value = AudioHub.master_volume
    music_volume_slider.value = AudioHub.music_volume
    dialog_volume_slider.value = AudioHub.dialog_volume
    sfx_volume_slider.value = AudioHub.sfx_volume


func _on_restore_defaults() -> void:
    GameSettings.reset_defaults()
    _sync()

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("pause"):
        _on_resume()

func _on_subtitles_toggled(toggle_on: bool) -> void:
    GeneralSettings.subtitles = toggle_on

func _on_holes_button_pressed(btn: Button) -> void:
    RevolutionSettings.holes_level = btn.get_meta("holes_level", 0)

func _on_checkpoints_toggled(toggled_on: bool) -> void:
    RevolutionSettings.use_checkpoints = toggled_on

func _on_sensitivity_changed(value: float) -> void:
    RevolutionSettings.tilt_sensitivity_linear = value

func _on_volume_change(value: float, slider: HSlider) -> void:
    if slider == music_volume_slider:
        AudioSettings.store_volume(AudioHub.MUSIC_BUS, value)
    elif slider == dialog_volume_slider:
        AudioSettings.store_volume(AudioHub.DIALOG_BUS, value)
    elif slider == sfx_volume_slider:
        AudioSettings.store_volume(AudioHub.SFX_BUS, value)
    elif slider == master_volume_slider:
        AudioSettings.store_volume(AudioHub.MASTER_BUS, value)

func _on_resume() -> void:
    get_tree().paused = false
    if _return_focus_to:
        _return_focus_to.grab_focus.call_deferred()
    queue_free()

func _on_main_menu() -> void:
    AudioHub.stop_dialog(true)
    get_tree().paused = false
    get_tree().change_scene_to_file(main_menu)

func as_settings(by_control: Control) -> void:
    status.text = "Settings"
    main_menu_btn.hide()
    resume_btn.text = "Back"
    _return_focus_to = by_control
