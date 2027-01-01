class_name Flair
extends RefCounted
## How good the fight looks. Mix it up and the letter climbs; repeat yourself, stand about or get hit, and it slips. Drawn by the pad, kept here.
const R_ := [["D", "DODGY", "8fa3bf"], ["C", "CHEEKY", "5fd4ff"], ["B", "BELTING", "6fdc8a"], ["A", "ABSOLUTE SCENES", "ffe11a"], ["S", "SMASHING", "ff9a3c"], ["SS", "SERIOUSLY SMASHING", "ff4f5e"], ["SSS", "SUNDAY BEST", "ff5ad0"]]
const STEP := 46.0
static var v := 0.0; static var idle := 9.0; static var last: Array = []; static var peak := 0; static var pop := 0.0; static var n := 0; static var word := ""; static var word_t := 0.0; static var show_ := 0.0
static func rank() -> int: return clampi(int(v / STEP), 0, R_.size() - 1) if v > 4.0 else -1
static func bonus() -> float: return 1.0 + maxi(rank(), 0) * .05 ## hits land a little harder the better it's going
static func add(move: String, k: float) -> void: ## a move that landed. The last few don't count for as much again
	var r0 := rank(); var same := last.count(move); v = minf(v + k * [1.0, .55, .28, .12, .05][mini(same, 4)], STEP * R_.size() - 1.0); last.append(move); idle = 0.0; n += 1
	if last.size() > 5: last.pop_front()
	if rank() > r0: pop = 1.0; if rank() >= 2: Au.play("good", .9 + rank() * .07, -6)
	peak = maxi(peak, rank())
static func say(s: String) -> void: word = s; word_t = .9
static func hurt() -> void: v *= .45; last.clear(); pop = .4
static func tick(d: float, fighting: bool) -> void:
	idle += d; pop = maxf(0.0, pop - d * 3.0); word_t = maxf(0.0, word_t - d); show_ = move_toward(show_, 1.0 if rank() >= 0 and idle < 5.0 else 0.0, d * 5.0)
	if idle > 1.6: v = maxf(0.0, v - d * (9.0 + v * .10))
	if not fighting and idle > 2.2 and n > 0:
		if peak >= 2 and n >= 5: var x := 12.0 * peak * peak; G.add_xp("brawling" if G.s.weapon == "" else ("guns" if G.s.weapon == "pistol" else "weapons"), x); UI.toast("%s   %s. +%d xp" % [R_[peak][0], (R_[peak][1] as String).capitalize(), int(x)], Color(R_[peak][2]))
		n = 0; peak = 0; v = 0.0; last.clear()
static func draw(c: Control, k: float) -> void:
	if word_t > 0.0: var a := clampf(word_t * 4.0, 0, 1); var z := int(30 * k + 10 * k * clampf((word_t - .7) * 5.0, 0, 1)); var w_ := UI.F_TITLE.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x; var q := Vector2((c.size.x - w_) * .5, c.size.y * .30); c.draw_string_outline(UI.F_TITLE, q, word, HORIZONTAL_ALIGNMENT_LEFT, -1, z, int(10 * k), Color(UI.INK, a)); c.draw_string(UI.F_TITLE, q, word, HORIZONTAL_ALIGNMENT_LEFT, -1, z, Color(UI.ACID, a))
	if show_ <= .01: return
	var r := maxi(rank(), 0); var col := Color(R_[r][2]); var e := 1.0 - pow(1.0 - show_, 3.0); var p := Vector2(c.size.x - UI.margin() - 190 * k * e, c.size.y * .40); var z := int((74 + 34 * pop) * k)
	c.draw_colored_polygon(PackedVector2Array([p + Vector2(-16, -64) * k, p + Vector2(200, -74) * k, p + Vector2(200, 22) * k, p + Vector2(-34, 30) * k]), Color(0, 0, 0, .80 * e)); c.draw_string_outline(UI.F_TITLE, p + Vector2(0, 4 * k), R_[r][0], HORIZONTAL_ALIGNMENT_LEFT, -1, z, int(14 * k), UI.INK); c.draw_string(UI.F_TITLE, p + Vector2(0, 4 * k), R_[r][0], HORIZONTAL_ALIGNMENT_LEFT, -1, z, col)
	var nm: String = R_[r][1]; var sz := int(17 * k); while sz > 9 and UI.F_BOLD.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x > 178 * k: sz -= 1
	c.draw_string(UI.F_BOLD, p + Vector2(0, 20 * k), nm, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, UI.PAPER); var f := fmod(v, STEP) / STEP if r < R_.size() - 1 else 1.0; c.draw_rect(Rect2(p + Vector2(-34, 30) * k, Vector2(234, 5) * k), Color(1, 1, 1, .15)); c.draw_rect(Rect2(p + Vector2(-34, 30) * k, Vector2(234 * f, 5) * k), col)
# ------------------------------------------------------------ down the sights
static var over_: Ped; static var head_ := false
static func sights(w: World) -> Dictionary: ## what the cross in the middle is on: {q, head, p}
	var o := w.cam.global_position; var d := -w.cam.global_basis.z; var b := {}; var bs := 90.0
	for q: Ped in w.peds + w.cops:
		if not q.visible or q.state in ["down", "dead", "off"]: continue
		var to := q.global_position + Vector3(0, 1.0, 0) - o; var L := to.dot(d); if L < 1.0 or L > bs: continue
		var at := o + d * L; var y := at.y - q.global_position.y; var side := Vector2(at.x - q.global_position.x, at.z - q.global_position.z).length(); var sl := clampf(L / 40.0, 0.0, 1.0) * .10 # a thumb isn't a mouse
		var hd := absf(y - 1.62) < .17 + sl and side < .17 + sl; if not hd and (side > .34 + sl or y < 0.0 or y > 1.85): continue
		if w.wall_between(o + d * .6, at - d * .4): continue
		bs = L; b = {q = q, head = hd, p = at}
	over_ = b.get("q"); head_ = b.get("head", false); return b
static func cross(c: Control, k: float) -> void:
	var m := c.size * .5; var col := UI.PAPER if over_ == null or not is_instance_valid(over_) else (Color("ffe11a") if head_ else UI.CORAL); var g := 9.0 * k
	for q in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]: c.draw_line(m + q * g, m + q * (g + 12 * k), Color(0, 0, 0, .6), 5.5 * k); c.draw_line(m + q * g, m + q * (g + 12 * k), col, 2.6 * k)
	c.draw_circle(m, 2.6 * k, col, true, -1, true)
