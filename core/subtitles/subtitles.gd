extends Node
class_name Subtitles

static var show_subtitles: bool:
    set(value):
        show_subtitles = value
        if active:
            active.sync_subtitles_visible()

static var active: Subtitles

@export var subs_root: Control
@export var labels: Array[Label]

@export var regular_style: LabelSettings
@export var bold_style: LabelSettings
@export var italic_style: LabelSettings

var _active_subs: Dictionary[Label, SubData]
var _queue: Array[SubData]

func _enter_tree() -> void:
    active = self

func _exit_tree() -> void:
    if active == self:
        active = null

func _ready() -> void:
    sync_subtitles_visible()

    if _active_subs.is_empty():
        subs_root.hide()

    for label: Label in labels:
        if !_active_subs.has(label):
            label.hide()

func clear_queued_subtitles(subs: Array[SubData]) -> void:
    if _queue.is_empty():
        return

    for data: SubData in subs:
        _queue.erase(data)

func clear_all_queued_subtitles() -> void:
    _queue.clear()

func change_subtitle_size(size: int) -> void:
    regular_style.font_size = size
    bold_style.font_size = size
    italic_style.font_size = size

func sync_subtitles_visible() -> void:
    if show_subtitles:
        for l: Label in labels:
            if l.visible:
                subs_root.show()
                return
    else:
        subs_root.hide()

func _get_next_label() -> Label:
    var earliest_end_data: SubData = null
    var next: Label = null

    for label: Label in labels:
        if !_active_subs.has(label):
            return label

        var data: SubData = _active_subs.get(label, null)
        if data == null:
            continue

        if earliest_end_data == null || data.end < earliest_end_data.end:
            earliest_end_data = data
            next = label

    return next

func _get_label_settings(data: SubData) -> LabelSettings:
    match data.format:
        SubData.SubTextFormat.Regular:
            return regular_style
        SubData.SubTextFormat.Bold:
            return bold_style
        SubData.SubTextFormat.Italic:
            return italic_style
        _:
            push_warning("Unhandled style %s in %s" % [SubData.SubTextFormat.find_key(data.format), data])
            return regular_style

func add_subtitle(data: SubData) -> void:
    if data.end <= data.start:
        push_warning("Ignoring sub because never visible %s" % [data])
        return

    _queue.append(data)

    if data.start > 0.0:
        await get_tree().create_timer(data.start, false).timeout

    if !_queue.has(data):
        return

    _queue.erase(data)

    var label: Label = _get_next_label()
    if label == null:
        push_warning("Cannot display sub because no subtitle label available")
        return

    if show_subtitles && (_active_subs.is_empty() || !subs_root.visible):
        subs_root.show()

    _active_subs.set(label, data)
    label.text = data.text
    label.label_settings = _get_label_settings(data)
    label.move_to_front()
    label.show()

    await get_tree().create_timer(data.end - data.start, false).timeout

    if _active_subs.get(label, null) == data:
        label.hide()
        if !_active_subs.erase(label):
            push_error("Failed to free up sub label %s" % [label])

        if _active_subs.is_empty():
            subs_root.hide()

static func get_language_code() -> String:
    var loc: String = TranslationServer.get_locale()
    return loc.substr(0, loc.find("_"))
