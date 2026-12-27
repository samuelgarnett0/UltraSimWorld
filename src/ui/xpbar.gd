class_name XpBar
extends Control
## What he's just got better at, and how far it is to the next level. Shows over everything, whatever he's in the middle of, then gets out of the way.
const HOLD := 3.0
var rows := {} # skill: {a gained, t since, from and at how far through the level, l level, up}
func gain(k: String, a: int, up: bool) -> void:
	if a <= 0 and not up: return
	if rows.has(k): var r: Dictionary = rows[k]; r.a += a; r.t = minf(r.t, .25); r.up = r.up or up
	else:
		if rows.size() >= 2:
			var old := ""
			for q in rows: if old == "" or rows[q].t > rows[old].t: old = q
			rows.erase(old)
		var l := G.lvl(k); var was := G.lvl_at(maxf(0.0, G.s.xp.get(k, 0.0) - a)); rows[k] = {a = a, t = 0.0, at = 0.0 if was < l else clampf((G.s.xp[k] - a - G.xp_for(l)) / maxf(1.0, G.xp_for(l + 1) - G.xp_for(l)), 0.0, 1.0), up = up}
	rows[k].l = G.lvl(k); if up: rows[k].at = 0.0
	visible = true; set_process(true); queue_redraw()
func _ready() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE; visible = false; set_process(false)
func _process(d: float) -> void:
	for k in rows.keys():
		var r: Dictionary = rows[k]; r.t += d; r.at = lerpf(r.at, G.xp_part(k), 1.0 - exp(-d * 5.0)); if r.t > HOLD: rows.erase(k)
	if rows.is_empty(): visible = false; set_process(false)
	queue_redraw()
func _draw() -> void:
	var w := minf(330.0, size.x * .36); var y := 14.0
	for k in rows:
		var r: Dictionary = rows[k]; var e := 1.0 - pow(1.0 - clampf(r.t * 6.0, 0, 1), 3); var a := clampf((HOLD - r.t) * 4.0, 0, 1) * e; var x := (size.x - w) * .5; var o := y - (1.0 - e) * 30.0; var c := Color(DB.SKILLS[k][2])
		draw_rect(Rect2(x, o, w, 34), Color(0, 0, 0, .88 * a)); draw_rect(Rect2(x, o + 27, w, 7), Color(1, 1, 1, .14 * a)); draw_rect(Rect2(x, o + 27, w * r.at, 7), Color(c, a)); draw_rect(Rect2(x + w * r.at - 2, o + 25, 3, 11), Color(UI.PAPER, a * clampf(1.4 - r.t, 0, 1)))
		Icons.put(self, SkillSheet.ICON.get(k, "star"), Vector2(x + 17, o + 14), 11, Color(c.lightened(.3), a)); draw_string(UI.F_BOLD, Vector2(x + 34, o + 20), "%s  %d" % [DB.SKILLS[k][0].to_upper(), r.l], HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(UI.PAPER, a)); draw_string(UI.F_BOLD, Vector2(x, o + 20), "+%d XP" % r.a, HORIZONTAL_ALIGNMENT_RIGHT, w - 10, 17, Color(UI.ACID, a)); y += 40.0
