extends Control
class_name SkipIcon

@export var _bar: ProgressBar
@export_range(0.0, 100.0) var progress: float = 0.0:
    set(value):
         _bar.value = value
    get():
        return _bar.value
