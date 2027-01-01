class_name Beacons
extends Control
## The little signs that hang in the air over what is his: whatever he last rode or drove, his other wheels when he is close, and the taxi he rang for.
var w: World; var t := 0.0; var had := false
func _ready() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE; set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
func list() -> Array: ## [where, kind, how far it can be seen, words]
	var o := []; if w == null or not w.live or w.inside or w.blocked() or w.cam == null: return o
	for e in w.owned(): o.append([e[0], e[1], 130.0 if e[3] else 26.0, "", e[3]])
	var cb := w.cabs; if cb and cb.b and cb.b.visible and cb.st in ["come", "stand"]: o.append([cb.b.global_position, "taxi", 260.0, cb.sign_(), true])
	return o
func _process(d: float) -> void:
	t += d; if not is_instance_valid(w): w = G.world if is_instance_valid(G.world) else null
	var any := size.x > 60.0 and not list().is_empty(); if any or had: queue_redraw()
	had = any
func _draw() -> void:
	var pp := w.outside_pos() if is_instance_valid(w) else Vector3.ZERO; var vs := size
	for e in list():
		var p: Vector3 = e[0]; if p.y == 0.0: p.y = Town.height(p.x, p.z)
		var d := p.distance_to(pp); if d > e[2] or d < 2.2 and e[1] != "taxi": continue
		p.y += {car = 2.15, bike = 1.65, taxi = 2.35}[e[1]]; if w.cam.is_position_behind(p): continue
		var v := w.cam.unproject_position(p) * vs / Vector2(w.cam.get_viewport().get_visible_rect().size); if not Rect2(Vector2(20, 20), vs - Vector2(40, 40)).has_point(v): continue
		var a := clampf((e[2] - d) / 14.0, 0.0, 1.0) * clampf((d - 2.0) / 1.5, .0 if e[1] != "taxi" else 1.0, 1.0); var r := lerpf(17.0, 10.0, clampf(d / 60.0, 0.0, 1.0)) * (1.0 if e[4] else .8); v.y -= r * 1.9 + sin(t * 3.2) * 3.0
		modulate.a = 1.0; var hue := UI.ACID if e[1] == "taxi" else Color("35c48f"); var tip := PackedVector2Array([v + Vector2(-r * .55, r * .95), v + Vector2(r * .55, r * .95), v + Vector2(0, r * 1.85)])
		draw_colored_polygon(PackedVector2Array([tip[0] + Vector2(-3, 0), tip[1] + Vector2(3, 0), tip[2] + Vector2(0, 4)]), Color(0, 0, 0, a)); draw_circle(v, r * 1.2, Color(0, 0, 0, a), true, -1, true); draw_circle(v, r, Color(hue, a), true, -1, true); draw_colored_polygon(tip, Color(hue, a))
		TownMap.glyph(self, "bike" if e[1] == "bike" else "car", v, r, Color(0, 0, 0, a))
		if e[3] != "":
			var f := UI.F_BOLD; var tw := f.get_string_size(e[3], HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x; var q := Rect2(v.x - tw * .5 - 9, v.y - r * 1.2 - 29, tw + 18, 25); draw_rect(q, Color(0, 0, 0, .88 * a)); draw_string(f, q.position + Vector2(9, 18.5), e[3], HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(hue, a))
