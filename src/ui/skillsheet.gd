class_name SkillSheet
extends Control
## Every skill at once: a wall of tiles, each with its level out of 99 and how far through it he is. Tap one to see what it opens up.
signal done
const ICON := {academics = "study", tech = "laptop", business = "biz", law = "paper", charisma = "talk", medicine = "heal", art = "deco", ball = "trophy", music = "music", singing = "mic", comedy = "laugh", stage = "star", esports = "pad", football = "g_ball", cricket = "bat", rugby = "trophy", golf = "flag", repair = "wrench", fitness = "run", strength = "gym", cooking = "cook", fishing = "worm", driving = "wheel", retail = "shop", gambling = "dice", brawling = "fight", weapons = "bat", pickpocket = "hand", burglary = "lockpick", dealing = "deal", holdups = "rob", stealth = "sneak"}
var ks: Array = DB.SKILLS.keys(); var on := 0; var t := 0.0; var down := Vector2.INF; var top := 0.0; var pull := 0.0
static func open() -> void:
	if not UI.auto.is_empty(): UI.auto.pop_front(); await UI.get_tree().process_frame; return
	var s := SkillSheet.new(); s.set_meta("covers", true); UI._open(s); Au.play("tick"); await s.done; UI._close(s)
func _place() -> void: pass
func _process(d: float) -> void: t += d; queue_redraw()
func _grid() -> Dictionary:
	var m := UI.margin(); var w := size.x * (.64 if size.x > size.y * 1.35 else .60) - m; var n := 5 if w > 640 else 4; var rows := ceili((ks.size() + 1) / float(n)); var y := 112.0; var h := (size.y - y - 22.0) / rows
	return {m = m, w = w, n = n, y = y, c = Vector2(w / n, h)}
func _cell(i: int) -> Rect2: var g := _grid(); return Rect2(Vector2(g.m + (i % int(g.n)) * g.c.x, g.y + (i / int(g.n)) * g.c.y) + Vector2(3, 3), g.c - Vector2(6, 6))
func _back() -> Rect2: return Rect2(size.x - UI.margin() - 118, 22, 118, 50)
func spots() -> Array: return range(ks.size()).map(func(i): return _cell(i)) # for a controller
func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed:
		if _back().has_point(e.position): Au.play("back"); done.emit(); return
		for i in ks.size(): if _cell(i).has_point(e.position): on = i; Au.play("tick"); return
func _unhandled_input(e: InputEvent) -> void: if e.is_action_pressed("ui_cancel"): done.emit()
func _tx(f: Font, p: Vector2, s: String, sz: int, c: Color, w := -1.0, al := HORIZONTAL_ALIGNMENT_LEFT) -> void: draw_string(f, p, s, al, w, sz, c)
func _draw() -> void:
	var s := size; var e := 1.0 - pow(1.0 - clampf(t * 4, 0, 1), 3); draw_rect(Rect2(Vector2.ZERO, s), UI.NAVY)
	var col := Color(DB.SKILLS[ks[on]][2]); var g := _grid(); var px: float = g.m + g.w + 22.0
	draw_colored_polygon(PackedVector2Array([Vector2(px + 60, 0), Vector2(s.x, 0), Vector2(s.x, s.y), Vector2(px - 40, s.y)]), UI.DEEP); draw_colored_polygon(PackedVector2Array([Vector2(px + 55, 0), Vector2(px + 60, 0), Vector2(px - 40, s.y), Vector2(px - 45, s.y)]), UI.ACID)
	UI.dots(self, Rect2(s.x * .76, s.y * .62, s.x * .24, s.y * .38), Color(UI.INK, .35), 16)
	UI.bar(self, Rect2(0, 24, (g.m + 230) * e, 60), Color(0, 0, 0, .97), 1, UI.ACID); UI.ransom(self, "SKILLS", Vector2(g.m, 70), 44)
	for i in ks.size() + 1:
		var r := _cell(i); var k := clampf(t * 5.0 - i * .05, 0, 1); if k <= 0.0: continue
		r.position.x -= (1.0 - k) * 40.0
		if i == ks.size(): # the total, in the last tile
			UI.bar(self, Rect2(r.position, Vector2(g.m + g.w - r.position.x - 3, r.size.y)), Color(UI.ACID, k), 1); var y := r.get_center().y; _tx(UI.F_BOLD, Vector2(r.position.x + 12, y - 4), "TOTAL LEVEL", 15, UI.INK); _tx(UI.F_TITLE, Vector2(r.position.x + 12, y + 22), "%d / %d" % [G.total_level(), ks.size() * G.TOP], 24, UI.INK); break
		var q: String = ks[i]; var c := Color(DB.SKILLS[q][2]); var l := G.lvl(q); var hot := i == on
		draw_rect(r, Color(0, 0, 0, .92 * k)); if hot: draw_rect(r, Color(c, .22)); draw_rect(r, UI.ACID, false, 2.5)
		draw_rect(Rect2(r.position, Vector2(4, r.size.y)), Color(c, k))
		var nh := clampf(r.size.y * .24, 16.0, 22.0); var cy := r.position.y + (r.size.y - 9 - nh) * .5 + 2; var ir := clampf((r.size.y - 9 - nh) * .38, 12.0, 24.0); Icons.put(self, ICON.get(q, "star"), Vector2(r.position.x + 14 + ir, cy), ir, c.lightened(.25))
		var lx := r.position.x + 12; var a := Vector2(r.end.x - 46, cy + 8); _tx(UI.F_TITLE, Vector2(a.x - 34, cy + 1), str(l), 25, UI.ACID if l < G.TOP else Color("ffd23f"), 34, HORIZONTAL_ALIGNMENT_RIGHT); draw_line(Vector2(a.x + 14, cy - 14), Vector2(a.x + 2, cy + 16), Color(UI.PAPER, .55), 1.5, true); _tx(UI.F_TITLE, Vector2(a.x + 13, cy + 17), str(G.TOP), 19, Color(UI.PAPER, .62))
		var nm: String = DB.SKILLS[q][0]; var ns := 17; while ns > 10 and UI.F_BOLD.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, ns).x > r.size.x - 20: ns -= 1
		_tx(UI.F_BOLD, Vector2(lx, r.end.y - 13), nm, ns, UI.PAPER); draw_rect(Rect2(r.position.x + 4, r.end.y - 7, r.size.x - 4, 7), Color(1, 1, 1, .10)); draw_rect(Rect2(r.position.x + 4, r.end.y - 7, (r.size.x - 4) * G.xp_part(q) * k, 7), c)
	# the one picked out
	var q: String = ks[on]; var l := G.lvl(q); var x := px + 62.0; var w := s.x - UI.margin() - x; var xp: float = G.s.xp.get(q, 0.0)
	Icons.put(self, ICON.get(q, "star"), Vector2(x + 26, 128), 26, col.lightened(.25)); _tx(UI.F_TITLE, Vector2(x + 64, 126), DB.SKILLS[q][0].to_upper(), 30, UI.PAPER, w - 64); _tx(UI.F_BOLD, Vector2(x + 64, 150), "Level %d of %d" % [l, G.TOP], 18, UI.ACID)
	draw_rect(Rect2(x, 172, w, 14), Color(0, 0, 0, .8)); draw_rect(Rect2(x, 172, w * G.xp_part(q), 14), col); _tx(UI.F_BODY, Vector2(x, 208), "%s xp" % _n(xp), 17, UI.PAPER); _tx(UI.F_BODY, Vector2(x, 208), "MAXED" if l >= G.TOP else "%s to level %d" % [_n(G.xp_for(l + 1) - xp), l + 1], 17, Color(UI.PAPER, .8), w, HORIZONTAL_ALIGNMENT_RIGHT)
	var un: Array = DB.UNLOCKS[q].duplicate(); for b in Banter.L: if b[0] == q: un.append([b[1], "Say: \"%s\"" % b[2]])
	un.sort_custom(func(a, b): return a[0] < b[0]); var y := 222.0; var rh := clampf((s.y - y - 20) / un.size(), 24.0, 40.0)
	for u in un:
		if y + rh > s.y - 6: break
		var got: bool = l >= int(u[0]); draw_rect(Rect2(x, y, w, rh - 4), Color(0, 0, 0, .72 if got else .40)); draw_rect(Rect2(x, y, 4, rh - 4), col if got else Color(UI.MUTE, .5))
		var fs := 17; var by := y + rh * .5 + 4; _tx(UI.F_TITLE, Vector2(x + 8, by), str(u[0]), 18, UI.ACID if got else UI.MUTE, 30, HORIZONTAL_ALIGNMENT_RIGHT); while fs > 14 and UI.F_BODY.get_string_size(u[1], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > w - 58: fs -= 1
		var tx: String = u[1]
		if UI.F_BODY.get_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > w - 58:
			while tx.length() > 4 and UI.F_BODY.get_string_size(tx + '..."', HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > w - 58: tx = tx.left(-1)
			tx = tx.strip_edges() + '...' + ('"' if (u[1] as String).ends_with('"') else '')
		_tx(UI.F_BODY, Vector2(x + 48, by), tx, fs, UI.PAPER if got else Color(UI.PAPER, .55), w - 54); y += rh
	var bk := _back(); UI.bar(self, bk, Color(0, 0, 0, .95), 1, UI.ACID); _tx(UI.F_TITLE, bk.position + Vector2(24, 33), "BACK", 24, UI.PAPER)
static func _n(v: float) -> String:
	var s := str(maxi(0, int(ceil(v)))); var o := ""
	while s.length() > 3: o = "," + s.right(3) + o; s = s.left(-3)
	return s + o
