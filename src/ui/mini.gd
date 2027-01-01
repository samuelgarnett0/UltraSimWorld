class_name Mini
extends Control
## Every minigame in one tap-friendly canvas. `await Mini.play(kind, opts)` returns a 0..1 score.

signal done(score: float)
const HINT := {scan = ["On the tills", "Hit SCAN as goods cross the red line. Anything marked 18 needs CHECK ID first."], fry = ["Chips up", "Tap when the marker hits the golden zone."], pick = ["Light fingers", "Tap when the marker is inside the zone."], lift = ["Put your back into it", "Tap in the zone. It speeds up."], lock = ["Pick the lock", "Tap when the pick crosses the coloured pin."], memory = ["Copy the pattern", "Watch the squares light up, then repeat them."], triage = ["Triage", "Who needs seeing first? Red now, amber soon, green can wait."], quiz = ["Quiz", ""], till = ["Empty the till", "Tap THREATEN to keep their fear in the green zone."]}
const GOODS := [["BEANS", "19d3c5", 0], ["MILK", "f7f1e3", 0], ["BREAD", "e0a860", 0], ["CRISPS", "ff4f5e", 0], ["VODKA", "bfe3ff", 1], ["TEA", "8a5a3a", 0], ["LAGER", "ffc83a", 1], ["CHEESE", "ffe11a", 0], ["NAPPIES", "ff9ecb", 0], ["WINE", "8c2350", 1], ["PIZZA", "ff8a3c", 0], ["CIDER", "8fe04a", 1], ["BLEACH", "3f9bff", 0]]
const PATIENTS := [["Crushing chest pain, grey, sweating", 0], ["Splinter. 'It's agony.'", 2], ["Broken wrist, stable", 1], ["Not breathing properly, lips blue", 0], ["Runny nose for two days", 2], ["Deep cut, bleeding under control", 1], ["Face drooping, slurred speech", 0], ["Lost a fight with a seagull. Scratched.", 2], ["High fever and stiff neck", 0], ["Twisted ankle, swollen", 1], ["Wants a sick note", 2], ["Burned hand, blistering", 1], ["Severe allergic reaction, throat swelling", 0], ["Asthma, settled after inhaler", 1], ["Sunburn. In November.", 2]]
var kind := ""; var o := {}; var t := 0.0; var score := 0.0; var total := 0.0; var limit := 0.0; var over := false; var msg := ""; var msg_t := 0.0; var msg_c := UI.TEAL
var items := []; var next := 0.0; var pos := 0.0; var dir := 1.0; var zone := .5; var zw := .2; var rnd := 0; var rounds := 4; var seq := []; var inp := 0; var show_t := 0.0; var phase := 0; var cur := []; var opts := []; var fear := .45; var good_t := 0.0; var ang := 0.0; var lit := -1; var btns := []; var free_wrong := 0

static func play(k: String, op := {}) -> float:
	if not UI.auto.is_empty():
		var a = UI.auto.pop_front(); await UI.get_tree().process_frame; return a if a is float else .8
	if Job.J.has(k): return await Job.shift(k, op)
	var m := Mini.new(); m.kind = k; m.o = op; UI._open(m); m.start(); Au.play("open"); var r: float = await m.done; UI._close(m); return r

func start() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP; var s := UI.size()
	match kind:
		"scan": limit = 20.0; _btn("CHECK ID", Vector2(s.x - 290, s.y - 130), Vector2(240, 84), func(): _scan(true), UI.ACID); _btn("SCAN", Vector2(50, s.y - 130), Vector2(300, 84), func(): _scan(false), UI.TEAL)
		"fry", "pick", "lift": rounds = o.get("rounds", 4); zw = o.get("zone", .2); _zone()
		"lock": rounds = o.get("rounds", 3); zw = o.get("zone", .16); _zone()
		"memory": rounds = 4; _seq(3); _grid()
		"triage":
			var p := PATIENTS.duplicate(); p.shuffle(); items = p.slice(0, 7); total = 7; limit = 30
			for i in 3: var c := i; _btn(["RED: NOW", "AMBER: SOON", "GREEN: WAIT"][i], Vector2(s.x * .5 - 420 + i * 285, s.y - 170), Vector2(270, 90), func(): _triage(c), [UI.CORAL, UI.ACID, Color("7be04a")][i])
		"quiz": items = _questions(o.get("cat", "academics"), o.get("n", 5)); total = items.size(); free_wrong = o.get("free", 0); _ask()
		"till": limit = o.get("secs", 9.0); fear = .4; zw = o.get("zone", .26); _btn("THREATEN", Vector2(s.x * .5 - 170, s.y - 150), Vector2(340, 100), func(): fear += .13; Au.play("hit", 1.4), UI.ACID)

func _btn(tx: String, p: Vector2, sz: Vector2, f: Callable, c: Color) -> UI.Btn:
	var b := UI.Btn.new(tx); b.big = 34 if sz.y > 70 else 27; b.position = p; b.size = sz; b.col = c; b.button_down.connect(func(): if not over: f.call()); add_child(b); btns.append(b); return b
func _questions(cat: String, n: int) -> Array:
	var pool: Array = DB.QUIZ[cat].duplicate()
	if cat == "charisma" or n > pool.size(): pool += DB.QUIZ.academics
	pool.shuffle(); return pool.slice(0, n)
func say(m: String, c := UI.TEAL) -> void: msg = m; msg_c = c; msg_t = .7; Au.play("good" if c == UI.TEAL else "no")
func finish(v: float) -> void:
	if over: return
	over = true; await get_tree().create_timer(.75).timeout; done.emit(clampf(v, 0, 1))

func _zone() -> void: zone = randf_range(.25, .85)
func _seq(n: int) -> void:
	seq.clear()
	for i in n: seq.append(randi() % 9)
	inp = 0; show_t = 0.0; phase = 0; lit = -1
func _grid() -> void:
	var s := UI.size(); var c := Vector2(s.x * .5 - 186, s.y * .5 - 150)
	for i in 9: var k := i; _btn("", c + Vector2(i % 3, i / 3) * 124, Vector2(120, 116), func(): _mem(k), Color("2a3a7a"))
func _mem(k: int) -> void:
	if phase != 1: return
	btns[k].k = 1.0; btns[k].queue_redraw()
	if k == seq[inp]:
		inp += 1; Au.play("blip", 1.0 + k * .08)
		if inp >= seq.size(): score += 1.0 / rounds; rnd += 1; say("COMMIT PUSHED")
		else: return
	else: say("SYNTAX ERROR", UI.CORAL); rnd += 1
	if rnd >= rounds: finish(score)
	else: _seq(3 + rnd)
func _triage(c: int) -> void:
	if items.is_empty(): return
	var p: Array = items.pop_front()
	if p[1] == c: score += 1; say("GOOD CALL")
	else: say("WRONG QUEUE", UI.CORAL)
	if items.is_empty(): finish(score / total)
func _ask() -> void:
	for b in btns: b.queue_free()
	btns.clear()
	if items.is_empty(): finish(score / total); return
	cur = items.pop_front(); opts = [cur[1], cur[2], cur[3]]; opts.shuffle(); pos = 0.0; var s := UI.size()
	for i in 3: var v: String = opts[i]; _btn(v, Vector2(s.x * .5 - 330 + i * 16, s.y * .5 + 10 + i * 78), Vector2(660, 70), func(): _answer(v), UI.PAPER)
func _answer(v: String) -> void:
	if phase == 9: return
	phase = 9
	if v == cur[1]: score += 1; say("CORRECT")
	elif free_wrong > 0: free_wrong -= 1; score += 1; say("MAGS TAUGHT YOU THAT ONE")
	else: say("IT WAS: " + cur[1].to_upper(), UI.CORAL); msg_t = 1.3
	await get_tree().create_timer(.8 if v == cur[1] else 1.3).timeout; phase = 0; _ask()
func _scan(id: bool) -> void:
	for it in items:
		if absf(it.x - .34) < .10 and not it.hit:
			it.hit = true
			if (it.g[2] == 1) == id: score += 1; it.ok = true; Au.play("beep"); msg = "BEEP" if not id else "ID CHECKED"; msg_c = UI.TEAL; msg_t = .4
			else: it.ok = false; say("THAT'S 18+! ASK FOR ID" if not id else "IT'S " + it.g[0] + ", CALM DOWN", UI.CORAL)
			return
	say("NOTHING THERE", UI.CORAL); score -= .3

func _gui_input(e: InputEvent) -> void:
	if over or not (e is InputEventMouseButton and e.pressed): return
	if kind in ["fry", "pick", "lift", "lock"]:
		var v := pos if kind != "lock" else fposmod(ang / TAU, 1.0); var dd := absf(v - zone)
		if kind == "lock": dd = minf(dd, 1.0 - dd)
		rnd += 1
		if dd < zw * .5: score += 1.0 if dd < zw * .22 else .75; say(("PERFECT" if dd < zw * .22 else "NICE") if kind != "lock" else "CLICK")
		else: say({fry = "BURNT", pick = "FUMBLED", lift = "WOBBLE", lock = "SNAPPED"}[kind], UI.CORAL)
		if kind == "pick" and dd >= zw * .5: finish(0); return
		if rnd >= rounds: finish(score / rounds)
		else: _zone(); dir *= -1.0

func _process(d: float) -> void:
	t += d; msg_t = maxf(0, msg_t - d); queue_redraw()
	if over: return
	var hard: float = o.get("speed", 1.0)
	match kind:
		"scan":
			next -= d
			if next <= 0 and t < limit - 3.0: next = maxf(.62, 1.15 - t * .025) / hard; items.append({x = 1.08, g = GOODS.pick_random(), hit = false, ok = false}); total += 1
			for it in items: it.x -= d * .30 * hard
			items = items.filter(func(q): return q.x > -.15)
			if t >= limit: finish(maxf(0, score) / maxf(1, total))
		"fry", "pick", "lift": pos += dir * d * (1.05 + rnd * .16) * hard; dir = -1.0 if pos > 1 else dir
		"lock": ang += dir * d * (2.6 + rnd * .5) * hard
		"memory":
			show_t += d
			if phase == 0:
				var i := int(show_t / .55) - 1; var on := fmod(show_t, .55) < .4; var l: int = seq[i] if i >= 0 and i < seq.size() and on else -1
				if l != lit:
					lit = l
					if l >= 0: Au.play("blip", 1.0 + l * .08)
			if phase == 0 and show_t > .55 * (seq.size() + 1.4): phase = 1; lit = -1
			for i in btns.size(): btns[i].col = UI.ACID if i == lit else Color("2a3a7a"); btns[i].queue_redraw()
		"triage": if t > limit: finish(score / total)
		"quiz":
			if phase != 9:
				pos += d / o.get("time", 14.0)
				if pos >= 1.0: _answer("")
		"till":
			fear = maxf(0, fear - d * (.17 + t * .012) * hard)
			if absf(fear - .62) < zw * .5: good_t += d
			if fear >= 1.0: say("THEY HIT THE ALARM", UI.CORAL); finish(good_t / limit * .6)
			elif t >= limit: finish(good_t / limit * 1.15)
	if kind in ["fry", "pick", "lift"] and pos < 0: pos = 0; dir = 1.0

func _draw() -> void:
	var s := size; var c := s * .5; var hue: Color = {scan = UI.CORAL, fry = UI.ACID, pick = Color("ff7ab0"), lift = Color("ff8a3c"), lock = Color("9a6bff"), memory = Color("3f9bff"), triage = UI.TEAL, quiz = UI.CORAL, till = UI.CORAL}[kind]
	draw_rect(Rect2(Vector2.ZERO, s), UI.NAVY); draw_colored_polygon(PackedVector2Array([Vector2(0, s.y * .62), Vector2(s.x, s.y * .42), Vector2(s.x, s.y), Vector2(0, s.y)]), hue); UI.dots(self, Rect2(0, s.y * .7, s.x, s.y * .3), Color(UI.INK, .22), 20)
	for i in 6: UI.star(self, Vector2(fmod(i * 277.0 + t * 26, s.x + 80) - 40, 60 + i * 97), 20, Color(UI.PAPER, .07), t * .4 + i)
	UI.ransom(self, (o.get("title", HINT[kind][0]) as String).to_upper(), Vector2(UI.margin(), 82), 54, 4, [UI.PAPER, UI.INK, hue if hue != UI.PAPER else UI.CORAL], clampf(t * 3, 0, 1)); draw_string(UI.F_BOLD, Vector2(UI.margin() + 4, 118), o.get("sub", HINT[kind][1]), HORIZONTAL_ALIGNMENT_LEFT, -1, 22, UI.PAPER)
	if limit > 0: var w := 260.0; UI.slab(self, Rect2(s.x - w - UI.margin(), 34, w, 20), UI.INK, 6); UI.slab(self, Rect2(s.x - w - UI.margin() + 2, 36, (w - 4) * clampf(1.0 - t / limit, 0, 1), 15), UI.ACID, 5)
	match kind:
		"scan":
			var y := s.y * .52; draw_colored_polygon(PackedVector2Array([Vector2(0, y + 60), Vector2(s.x, y + 60), Vector2(s.x, y + 110), Vector2(0, y + 110)]), UI.INK)
			for i in 26: var x := fposmod(i * 60.0 - t * s.x * .30, s.x + 60) - 30; draw_line(Vector2(x, y + 62), Vector2(x - 14, y + 108), Color("39427a"), 4)
			var zx := s.x * .34; draw_rect(Rect2(zx - s.x * .075, y - 130, s.x * .15, 190), Color(UI.CORAL, .28 + .12 * sin(t * 12))); draw_line(Vector2(zx, y - 130), Vector2(zx, y + 60), Color("ff2030"), 4)
			for it in items:
				var p := Vector2(it.x * s.x, y + 56); var cc := Color(it.g[1]); var bw := 104.0; var bh := 100.0 if it.g[2] == 0 else 150.0; var up := -26.0 if it.hit and it.ok else 0.0
				if it.g[2] == 1: UI.slab(self, Rect2(p.x - 26, p.y - bh + up, 52, bh), cc, 3, Color(0, 0, 0, .4)); UI.slab(self, Rect2(p.x - 12, p.y - bh - 32 + up, 24, 36), cc, 2); draw_circle(Vector2(p.x, p.y - 104 + up), 21, UI.CORAL); draw_string(UI.F_TITLE, Vector2(p.x - 15, p.y - 95 + up), "18", HORIZONTAL_ALIGNMENT_LEFT, -1, 25, UI.PAPER); bw = 80
				else: UI.slab(self, Rect2(p.x - bw * .5, p.y - bh + up, bw, bh), cc, 5, Color(0, 0, 0, .4))
				var w := UI.F_TITLE.get_string_size(it.g[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x; UI.slab(self, Rect2(p.x - w * .5 - 8, p.y - 52 + up, w + 16, 32), UI.INK, 4); draw_string(UI.F_TITLE, Vector2(p.x - w * .5, p.y - 27 + up), it.g[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, UI.PAPER)
		"fry", "pick", "lift":
			var w := s.x * .7; var r := Rect2(c.x - w * .5, c.y - 34, w, 68); UI.slab(self, r, UI.INK, 16, Color(0, 0, 0, .5)); UI.slab(self, Rect2(r.position.x + (zone - zw * .5) * w, r.position.y + 6, zw * w, 56), UI.TEAL, 8); UI.slab(self, Rect2(r.position.x + (zone - zw * .22) * w, r.position.y + 6, zw * .44 * w, 56), UI.ACID, 8)
			var x := r.position.x + pos * w; UI.slab(self, Rect2(x - 9, r.position.y - 26, 18, 120), UI.PAPER, 5, UI.INK, Vector2(4, 4)); draw_string(UI.F_BOLD, Vector2(c.x - 120, c.y + 130), "TAP ANYWHERE     %d / %d" % [rnd, rounds], HORIZONTAL_ALIGNMENT_LEFT, -1, 30, UI.INK)
		"lock":
			draw_circle(c, 172, UI.INK); draw_arc(c, 140, 0, TAU, 60, Color("39427a"), 34); draw_arc(c, 140, (zone - zw * .5) * TAU, (zone + zw * .5) * TAU, 24, UI.TEAL, 34); draw_arc(c, 140, (zone - zw * .22) * TAU, (zone + zw * .22) * TAU, 16, UI.ACID, 34); var v := Vector2.from_angle(ang); draw_line(c, c + v * 168, UI.PAPER, 9); draw_circle(c, 24, UI.PAPER)
			for i in rounds: draw_circle(c + Vector2((i - (rounds - 1) * .5) * 44, 216), 14, UI.ACID if i < rnd else UI.INK)
		"triage":
			if items.size() > 0: draw_set_transform(c + Vector2(0, -70), -.03); UI.slab(self, Rect2(-390, -80, 780, 170), UI.PAPER, 16, UI.INK, Vector2(9, 9)); draw_multiline_string(UI.F_TITLE, Vector2(-350, -8), items[0][0], HORIZONTAL_ALIGNMENT_CENTER, 700, 38, 2, UI.INK); draw_set_transform(Vector2.ZERO)
		"quiz":
			draw_set_transform(Vector2(c.x, c.y - 120), -.02); UI.slab(self, Rect2(-440, -84, 880, 168), UI.INK, 18, Color(UI.ACID, .95), Vector2(8, 9))
			if cur.size() > 0: draw_multiline_string(UI.F_TITLE, Vector2(-400, -8), cur[0], HORIZONTAL_ALIGNMENT_CENTER, 800, 36, 2, UI.PAPER)
			draw_set_transform(Vector2.ZERO); UI.slab(self, Rect2(c.x - 330, c.y - 18, 660, 12), UI.INK, 4); UI.slab(self, Rect2(c.x - 330, c.y - 18, 660 * clampf(1.0 - pos, 0.01, 1), 12), UI.TEAL, 4)
		"till":
			var w := s.x * .7; var r := Rect2(c.x - w * .5, c.y - 50, w, 70); UI.slab(self, r, UI.INK, 16); UI.slab(self, Rect2(r.position.x + (.62 - zw * .5) * w, r.position.y + 5, zw * w, 60), UI.TEAL, 8); UI.slab(self, Rect2(r.position.x + .97 * w, r.position.y + 5, .03 * w, 60), Color("ff2030"), 4); UI.slab(self, Rect2(r.position.x + fear * w - 8, r.position.y - 20, 16, 110), UI.PAPER, 4, UI.INK, Vector2(4, 4)); draw_string(UI.F_BOLD, Vector2(r.position.x + 12, r.position.y - 34), "THEIR FEAR. Red means they panic.", HORIZONTAL_ALIGNMENT_LEFT, -1, 23, UI.PAPER)
	if msg_t > 0: var fs := 54; var w := UI.F_TITLE.get_string_size(msg, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x; draw_set_transform(Vector2(c.x, s.y * .27), -.05, Vector2.ONE * (1.0 + msg_t * .2)); UI.slab(self, Rect2(-w * .5 - 34, -46, w + 68, 72), msg_c, 14, UI.INK, Vector2(7, 7)); draw_string(UI.F_TITLE, Vector2(-w * .5, 10), msg, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, UI.INK); draw_set_transform(Vector2.ZERO)
