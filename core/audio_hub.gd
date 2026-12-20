extends Node
class_name _AudioHub

signal dialog_start(dialog: String)
signal dialog_finished(dialog: String)
signal sfx_finished(sfx: String)

const _MASTER_BUS: String = "Master"
const _MUSIC_BUS: String = "Music"
const _DIALOG_BUS: String = "Dialog"
const _SFX_BUS: String = "SFX"

var _dialog_queue: Array[String]
var _dialog_player: AudioStreamPlayer
var _music_player_1: AudioStreamPlayer
var _music_player_2: AudioStreamPlayer
var _sfx_players: Dictionary[AudioStreamPlayer, String]

var master_volume: float:
    get():
        return AudioServer.get_bus_volume_linear(AudioServer.get_bus_index(_MASTER_BUS))
    set(value):
        AudioServer.set_bus_volume_linear(AudioServer.get_bus_index(_MASTER_BUS), value)

var music_volume: float:
    get():
        return AudioServer.get_bus_volume_linear(AudioServer.get_bus_index(_MUSIC_BUS))
    set(value):
        AudioServer.set_bus_volume_linear(AudioServer.get_bus_index(_MUSIC_BUS), value)

var dialog_volume: float:
    get():
        return AudioServer.get_bus_volume_linear(AudioServer.get_bus_index(_DIALOG_BUS))
    set(value):
        AudioServer.set_bus_volume_linear(AudioServer.get_bus_index(_DIALOG_BUS), value)

var sfx_volume: float:
    get():
        return AudioServer.get_bus_volume_linear(AudioServer.get_bus_index(_SFX_BUS))
    set(value):
        AudioServer.set_bus_volume_linear(AudioServer.get_bus_index(_SFX_BUS), value)

var dialog_busy: bool:
    get():
        return _dialog_player.playing || !_dialog_queue.is_empty()

func _ready() -> void:
    dialog_finished.connect(_on_dialog_finished)

    _music_player_1 = _create_player(_MUSIC_BUS, false)
    _music_player_2 = _create_player(_MUSIC_BUS, false)
    _dialog_player = _create_player(_DIALOG_BUS)
    _sfx_players[_create_player(_SFX_BUS)] = ""
    _sfx_players[_create_player(_SFX_BUS)] = ""

func clear_dialog_queue() -> void:
    _dialog_queue.clear()

func stop_dialog(clear_queue: bool = false) -> void:
    _dialog_player.stop()
    if clear_queue:
        clear_dialog_queue()

func _create_player(bus: String, pausable: bool = true) -> AudioStreamPlayer:
    var player: AudioStreamPlayer = AudioStreamPlayer.new()
    player.name = "%s Player" % bus
    add_child(player)

    player.bus = bus
    if pausable:
        player.process_mode = Node.PROCESS_MODE_PAUSABLE
    else:
        player.process_mode = Node.PROCESS_MODE_ALWAYS

    return player

func _get_sfx_player() -> AudioStreamPlayer:
    for player: AudioStreamPlayer in _sfx_players:
        if !player.playing:
            return player

    var player = _create_player(_SFX_BUS)
    _sfx_players[player] = ""
    return player

func play_sfx(sound_resouce_path: String, volume: float = 1.0) -> void:
    if sound_resouce_path.is_empty():
        return

    var player: AudioStreamPlayer = _get_sfx_player()

    _sfx_players[player] = sound_resouce_path

    player.stream = load(sound_resouce_path)
    player.volume_linear = volume
    player.finished.connect(
        func() -> void:
            sfx_finished.emit(sound_resouce_path)
            ,
        CONNECT_ONE_SHOT
    )
    player.play()

func stop_sfx(sound_resource_path: String) -> bool:
    for player in _sfx_players:
        if _sfx_players[player] == sound_resource_path:
            player.stop()
            return true
    return false

func play_dialog(sound_resouce_path: String, allow_queue: bool = true) -> void:
    if _dialog_player.playing:
        if allow_queue:
            _dialog_queue.append(sound_resouce_path)
        return

    _play_dialog(sound_resouce_path)

func _play_dialog(sound_resouce_path: String) -> void:
    _dialog_player.stream = load(sound_resouce_path)
    _dialog_player.finished.connect(
        func() -> void:
            dialog_finished.emit(sound_resouce_path)
            ,
        CONNECT_ONE_SHOT
    )

    dialog_start.emit(sound_resouce_path)
    _dialog_player.play()

func _on_dialog_finished(_path: String) -> void:
    if _dialog_queue.is_empty():
        return

    var next_dialog: String = _dialog_queue.pop_front() as String
    _play_dialog(next_dialog)

var _music_tween: Tween

func play_music(sound_resouce_path: String, fade: float = 1.0) -> void:
    if _music_tween && _music_tween.is_running():
        _music_tween.kill()

    var fade_in: AudioStreamPlayer =  _music_player_1 if !_music_player_1.playing else _music_player_2
    var fade_out: AudioStreamPlayer = _music_player_1 if fade_in != _music_player_1 else _music_player_2
    fade_in.stream = load(sound_resouce_path)

    if fade <= 0.0:
        fade_in.volume_linear = 1.0
        fade_in.play()
        fade_out.stop()
        return

    fade_in.volume_linear = 0.0
    fade_in.play()
    _music_tween = create_tween()
    _music_tween.set_parallel()
    _music_tween.tween_property(fade_in, "volume_linear", 1.0, fade)
    _music_tween.tween_property(fade_out, "volume_linear", 0.0, fade)
