class_name Gauges
extends Control
## How he is, in letters anybody can read, beside a phone whose own screen can't show it.
var side := 0.0 # how much room there is to the left of the phone
var right := false # over on the other side, next to a list
var _in := 0.0
const ROW := [["energy", "TIREDNESS", ["Exhausted", "Tired", "Wide awake"], "f3d55b"], ["hunger", "HUNGER", ["Starving", "Peckish", "Full"], "f0a24a"], ["temp", "TEMPERATURE", [], ""], ["social", "LONELINESS", ["Lonely", "Could do with company", "In good company"], "b58cf0"]]
func _ready() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE; set_anchors_preset(Control.PRESET_FULL_RECT)
func _process(d: float) -> void: _in = minf(1.0, _in + d * 3.2); queue_redraw()
func _draw() -> void:
	var W := clampf(side - 44.0, 150.0, 380.0); var z := clampf(W / 290.0, .8, 1.25); var h := 88.0 * z; var x := maxf(18.0, (side - W) * .5) + (size.x - side if right else 0.0); var y := maxf(24.0, (size.y - h * 4.0) * .42)
	for i in 4:
		var q: Array = ROW[i]; var e := clampf(_in * 1.9 - i * .22, 0.0, 1.0); e = 1.0 - pow(1.0 - e, 3.0); var at := Vector2(x - (1.0 - e) * (W + 60.0) * (-1.0 if right else 1.0), y + i * h); var v := Coat.now() / 100.0 if q[0] == "temp" else Handset.level(q[0]); var low: bool = v < .25 and q[0] != "temp"
		var col: Color = Coat.colour() if q[0] == "temp" else (UI.CORAL if low else Color(q[3])); var say: String = Coat.word() if q[0] == "temp" else q[2][0 if v < .25 else 1 if v < .6 else 2]
		draw_colored_polygon(PackedVector2Array([at + Vector2(6, 0), at + Vector2(W + 6, 0), at + Vector2(W - 4, h - 10), at + Vector2(-4, h - 10)]), Color(.02, .05, .10, .84 * e)); draw_colored_polygon(PackedVector2Array([at + Vector2(6, 0), at + Vector2(12, 0), at + Vector2(2, h - 10), at + Vector2(-4, h - 10)]), Color(col, e))
		draw_string(UI.F_BOLD, at + Vector2(20, 24 * z), q[1], HORIZONTAL_ALIGNMENT_LEFT, W - 24, int(18 * z), Color(UI.PAPER, .72 * e)); var fs := int(25 * z)
		while fs > 14 and UI.F_BOLD.get_string_size(say, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > W - 34: fs -= 1
		draw_string(UI.F_BOLD, at + Vector2(18, 50 * z), say, HORIZONTAL_ALIGNMENT_LEFT, W - 24, fs, Color(col.lerp(UI.PAPER, .35), e)); var b := Rect2(at + Vector2(15, 58 * z), Vector2(W - 34, 11 * z))
		draw_rect(b, Color(1, 1, 1, .14 * e))
		if q[0] != "temp": draw_rect(Rect2(b.position, Vector2(b.size.x * v * e, b.size.y)), Color(col, e))
		else: # cold at one end, hot at the other, and where he is between them
			for j in 24: draw_rect(Rect2(b.position + Vector2(b.size.x * j / 24.0, 0), Vector2(b.size.x / 24.0 + .5, b.size.y)), Color(Color("58b4f0").lerp(Color("6fdc9a"), clampf(j / 9.0, 0, 1)).lerp(Color("ff6b5e"), clampf((j - 14) / 8.0, 0, 1)), .85 * e))
			var p := b.position + Vector2(b.size.x * v, b.size.y * .5); draw_circle(p, 9.0, Color(0, 0, 0, e)); draw_circle(p, 7.0, Color(1, 1, 1, e))
