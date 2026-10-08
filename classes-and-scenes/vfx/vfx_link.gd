class_name VFXLink
extends Line2D
## A line drawn on the screen between two Cells to make the application look cool.

const _CURVE_POINT_STEP = 10

var source: Cell
var target: Cell

var _curve: Curve2D
var _curve_point_iterator := 0


func _ready() -> void:
	var start: Vector2 = source.marker_top.global_position
	var end: Vector2 = target.marker_bottom.global_position
	_curve = Curve2D.new()
	_curve.add_point(start + Vector2(0, 4))
	_curve.add_point(start, Vector2.ZERO, Vector2(0, -50))
	_curve.add_point(end, Vector2(0, 50))
	_curve.add_point(end - Vector2(0, 4))
	gradient.colors = PackedColorArray([source.active_color, target.active_color])


func _process(_delta: float) -> void:
	for i: int in range(_CURVE_POINT_STEP):
		if points.size() == _curve.get_baked_points().size():
			break
		add_point(_curve.get_baked_points()[_curve_point_iterator])
		_curve_point_iterator += 1


func destroy() -> void:
	var tween: Tween = create_tween()
	var fade_duration: float = Settings.tempo / 60.0 / 4 # Length of one sixteenth note
	tween.tween_property(self, ^"modulate", Color(1.0, 1.0, 1.0, 0.0), fade_duration)
	tween.tween_callback(queue_free)
