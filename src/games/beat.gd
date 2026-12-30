class_name Beat
extends Booth
## The three machines that run on a tune. The songs and their charts come out of tools/art/songs.py together, so a note on the screen is a note in your ears.
static var S := {}
const DIFF := [["GENTLE", .8, .40, 4], ["PROPER", 1.0, .24, 2], ["FURIOUS", 1.25, .0, 1]] ## name, what it's worth, shortest gap, which steps count
var song := "pier"; var dif := 1; var notes := []; var pos := 0.0; var end_ := 60.0; var bk: AudioStreamPlayer; var ld: AudioStreamPlayer; var combo := 0; var top := 0; var hits := 0; var soft := 0.0; var base := 60.0; var juice := .6; var nx := 0; var mutet := 0.0; var bpm := 120.0; var lead := 1.6; var word := ["", 0.0, GOLD]; var bopp := 0.0; var streak_ := 0; var rate := 0.0
static func book() -> Dictionary:
	if S.is_empty(): S = JSON.parse_string(FileAccess.get_file_as_string("res://assets/songs/songs.json"))
	return S
func tunes() -> void: ## the bits every one of them needs
	book(); bk = AudioStreamPlayer.new(); ld = AudioStreamPlayer.new(); for p in [bk, ld]: p.bus = "Music"; add_child(p)
	var last: Dictionary = G.s.get("beat", {}); song = last.get("song", S.keys()[R.randi() % 4]); dif = int(last.get("dif", 1)); if not S.has(song): song = "pier"
	Au.ma.stream_paused = true; _tag()
func leave() -> void:
	bk.stop(); ld.stop(); Au.ma.stream_paused = false
func _tag() -> void: var s: Dictionary = S[song]; bpm = s.bpm; msg = "%s, BY %s" % [s.name, s.by]; G.s.beat = {song = song, dif = dif}
func extra() -> void:
	if not on: b("song", "SONG", 1, func(): var k := S.keys(); song = k[(k.find(song) + 1) % k.size()]; Au.play("tick"); _tag(); _taste(), UI.PAPER, 170.0); b("dif", DIFF[dif][0], 2, func(): dif = (dif + 1) % 3; Au.play("tick"); _tag(); buttons(), UI.PAPER, 200.0)
func _taste() -> void: if DisplayServer.get_name() != "headless": bk.stream = load("res://assets/songs/%s.ogg" % song); ld.stream = load("res://assets/songs/%s_lead.ogg" % song); var f: float = S[song].parts[3][0]; bk.play(f); ld.play(f); ld.volume_db = 0.0; soft = 6.0
func start() -> void:
	bk.stop(); ld.stop(); soft = 0.0; var s: Dictionary = S[song]; end_ = s.secs; pos = -lead; notes = []; var lt := -9.0; var gap: float = DIFF[dif][2]; var q := 60.0 / bpm / 4.0
	for n: Array in s.notes:
		var st := roundi((n[0] - s.start) / q); if st % int(DIFF[dif][3]) != 0 or n[0] - lt < gap: continue
		if not notes.is_empty() and notes[-1].t + notes[-1].l > n[0] - .12: notes[-1].l = maxf(0.0, n[0] - .16 - notes[-1].t); if notes[-1].l < .3: notes[-1].l = 0.0
		notes.append({t = float(n[0]), k = int(n[1]), l = float(n[2]) if n[2] > .55 else 0.0, s = 0, n = null, h = -9.0}); lt = n[0]
	combo = 0; top = 0; hits = 0; nx = 0; juice = .6; streak_ = 0; base = 16000.0 * DIFF[dif][1] / (notes.size() * 3.5); chart(); msg = ""
	if DisplayServer.get_name() != "headless": bk.stream = load("res://assets/songs/%s.ogg" % song); ld.stream = load("res://assets/songs/%s_lead.ogg" % song)
func chart() -> void: pass ## put the notes on the stage
func missed(_n: Dictionary) -> void: pass
func mult() -> int: return clampi(1 + combo / 10, 1, 4)
func beat() -> float: return (pos - .5) * bpm / 60.0
func run(d: float) -> void: ## keeps in step with what is actually coming out of the speaker
	if not on:
		if soft > 0.0: soft -= d; if soft <= 0.0: bk.stop(); ld.stop()
		return
	var was := pos; pos += d
	if bk.stream and was < 0.0 and pos >= 0.0: bk.play(); ld.play(); pos = 0.0
	elif bk.playing: var real := bk.get_playback_position() + AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency(); var e := real - pos; pos += e if absf(e) > .12 else e * minf(1.0, d * 3.0)
	mutet -= d; ld.volume_db = lerpf(ld.volume_db, -40.0 if mutet > 0.0 else 0.0, minf(1.0, d * 24.0)); word[1] -= d
	while nx < notes.size() and (notes[nx].s != 0 or pos > notes[nx].t + .15):
		if notes[nx].s == 0: notes[nx].s = -1; miss(); missed(notes[nx])
		nx += 1
	if pos > end_ - .6: finish()
func finish() -> void: G.advance(3); score = int(score); bk.stop(); ld.stop(); var pct := hits * 100 / maxi(1, notes.size()); done(); msg = "%d%% HIT. LONGEST RUN %d. %s" % [pct, top, msg]; G.s.needs.fun = clampf(G.s.needs.fun + pct * .12, 0, 100)
func miss() -> void: combo = 0; mutet = .5; juice = maxf(0.0, juice - .035); word = ["MISSED", .45, Color("ff5a4c")]
func good(dt: float, pts := 1.0) -> void: ## dt: how far out he was
	var p := absf(dt) < .055; hits += 1; combo += 1; top = maxi(top, combo); score += roundi(base * (1.0 if p else .7) * pts * mult()); mutet = 0.0; juice = minf(1.0, juice + .02); word = ["SPOT ON" if p else ("EARLY" if dt < 0 else "LATE"), .4, GOLD if p else CREAM]; bopp = 1.0
	if combo in [25, 50, 100, 150]: pop("%d IN A ROW" % combo, size * Vector2(.5, .30), Color("5af0ff"), 64); Au.play("good", 1.2, -6)
func near(k: int, win := .13) -> Dictionary: ## the note in this lane he must mean
	var o := {}; var bd := win; for i in range(nx, mini(notes.size(), nx + 12)): var n: Dictionary = notes[i]; if n.s == 0 and (n.k == k or k < 0) and absf(n.t - pos) < bd: bd = absf(n.t - pos); o = n
	return o
func meter(c: Control) -> void:
	tx("x%d" % mult(), Vector2(UI.margin() + 4, 76), 66, [CREAM, Color("5ad06a"), Color("5ab0ff"), GOLD][mult() - 1]); var r := Rect2(UI.margin() + 104, 34, 190, 22); UI.bar(c, r, Color(0, 0, 0, .8), 0, CREAM, .3); UI.bar(c, Rect2(r.position + Vector2(3, 3), Vector2((r.size.x - 6) * juice, 16)), Color("ff5a4c").lerp(Color("5ad06a"), juice), 0, CREAM, .3); tx("%d" % combo, Vector2(UI.margin() + 104, 92), 30, CREAM)
	if word[1] > 0.0: tx(word[0], Vector2(size.x * .5, size.y * .40), 44, Color(word[2], minf(1.0, word[1] * 5.0)), true)

const HUE := [Color("ff5a5a"), Color("ffc93c"), Color("4ad07a"), Color("4aa8ff")]
## -------------------------------------------------------------- the guitar one
class Guitar extends Beat:
	var pads := []; var keys := {}; var hold_ := [null, null, null, null]; var hero: Human; var buddy: Human; var bar_ := []; var spark := []; var amps := []; const LW := .34; const Z0 := .62; const SP := 3.0
	func lx(k: int) -> float: return (k - 1.5) * LW
	func view() -> void: var a := size.x / maxf(1.0, size.y); cam.fov = clampf(rad_to_deg(2.0 * atan(.78 / a)), 44.0, 62.0); cam.look_at_from_position(Vector3(0, 1.42, 1.95), Vector3(0, .12, -1.25))
	func build() -> void:
		var m := MK.new(); m.box(Vector3(0, -.03, -2.2), Vector3(LW * 4 + .06, .04, 6.6), Color("1c2038")); for i in 5: m.box(Vector3((i - 2) * LW, -.006, -2.2), Vector3(.008, .006, 6.6), Color("8a94c0")); 
		for s: float in [-1.0, 1.0]: m.box(Vector3(s * (LW * 2 + .05), .0, -2.2), Vector3(.05, .07, 6.6), Color("e8b84a"))
		m.box(Vector3(0, -.75, -3.4), Vector3(9.0, .1, 5.0), Color("2a1f3a")); for i in 12: m.box(Vector3(-4.1 + i * .75, -.695, -3.4), Vector3(.02, .01, 5.0), Color("3a2c50"))
		m.box(Vector3(0, 1.2, -6.0), Vector3(9.5, 4.2, .1), Color("3a1f5a")); for i in 9: m.box(Vector3(-4.0 + i * 1.0, 1.2, -5.93), Vector3(.5, 4.2, .02), Color("4a2a70"))
		for s: float in [-1.0, 1.0]:
			for j in 2: m.box(Vector3(s * 3.1, -.25 + j * .92, -4.9), Vector3(1.15, .88, .5), Color("1a1a24")); m.box(Vector3(s * 3.1, -.25 + j * .92, -4.64), Vector3(1.02, .76, .02), Color("4a4a5c")); m.cyl(Vector3(s * 3.1 - .24, -.25 + j * .92, -4.63), Vector3(s * 3.1 - .24, -.25 + j * .92, -4.60), .20, .17, 22, Color("2a2a36")); m.cyl(Vector3(s * 3.1 + .24, -.25 + j * .92, -4.63), Vector3(s * 3.1 + .24, -.25 + j * .92, -4.60), .20, .17, 22, Color("2a2a36"))
			m.cyl(Vector3(s * 4.2, -.7, -4.2), Vector3(s * 4.2, 2.7, -4.2), .04, .04, 10, Color("8a94a0"))
		m.box(Vector3(0, 2.7, -4.2), Vector3(8.6, .10, .10), Color("8a94a0")); put(m); for i in 9: amps.append(glow(Vector3(.30, .20, .06), Vector3(-3.6 + i * .9, 2.52, -4.12), HUE[i % 4]))
		for i in 4: var q := MK.new(); q.cyl(Vector3.ZERO, Vector3(0, .02, 0), .135, .135, 28, Color("e8e4f0")); q.cyl(Vector3(0, .02, 0), Vector3(0, .045, 0), .118, .100, 28, HUE[i].darkened(.25)); pads.append(put(q, Vector3(lx(i), -.008, Z0)))
		for i in 10: bar_.append(glow(Vector3(LW * 4, .003, .012), Vector3(0, -.006, 0), Color("5a6494")))
		hero = Human.make(G.s.look); vp.add_child(hero); if hero is Hero: hero.live = false
		hero.position = Vector3(-1.75, -.70, -2.5); hero.rotation.y = PI - .35; hero.studio(Vector3(-.5, .7, .52)); hero.hold("guitar"); hero.play("guitar", 1.2); var ids: Array = Cast.P.keys().filter(func(i): return Cast.P[i][2] >= 19 and Cast.P[i][2] < 50); buddy = Stalls.person(self, ids[R.randi() % ids.size()] if mate.is_empty() else str(mate.id), Vector3(1.75, -.70, -2.7), "guitar"); buddy.rotation.y = PI + .35; buddy.hold("guitar"); tunes()
	func chart() -> void:
		for c in vp.get_children(): if c.has_meta("note"): c.queue_free()
		hold_ = [null, null, null, null]; for n in notes: n.n = null
	func _note(n: Dictionary) -> Node3D:
		var c: Color = HUE[n.k]; var o := Node3D.new(); o.set_meta("note", true); vp.add_child(o); var m := MK.new(); m.cyl(Vector3.ZERO, Vector3(0, .030, 0), .125, .118, 24, c); m.cyl(Vector3(0, .030, 0), Vector3(0, .052, 0), .078, .062, 22, Color("fff8ee")); put(m, Vector3.ZERO, .004, o); if n.l > 0.0: var z: float = n.l * SP; var g := glow(Vector3(.075, .012, z), Vector3(0, .008, -z * .5), c.lightened(.1), o); o.set_meta("tail", g)
		return o
	func lane(p: Vector2) -> int: return clampi(int((p.x - size.x * .5) / (size.x * .125) + 2.0), 0, 3) if p.x > size.x * .06 and p.x < size.x * .94 else -1
	func tap(p: Vector2, i: int) -> void:
		if not on or p.y < size.y * .30: return
		var k := lane(p); if k < 0: return
		keys[i] = k; press(k)
	func press(k: int) -> void:
		pads[k].position.y = -.030; var n := near(k)
		if n.is_empty():
			if nx > 0 and notes[mini(nx, notes.size() - 1)].t - pos < .5: miss(); Au.play("back", 1.6, -12)
			return
		n.s = 1; good(pos - n.t); spark.append([k, 0.0]); if n.l > 0.0: hold_[k] = n
		elif n.n: n.n.queue_free(); n.n = null
	func lift(_p: Vector2, i: int) -> void: if keys.has(i): var k: int = keys[i]; keys.erase(i); let(k)
	func let(k: int) -> void:
		var n = hold_[k]; if n == null: return
		hold_[k] = null; if pos < n.t + n.l - .18: mutet = .3
		if n.n: n.n.queue_free(); n.n = null
	func tick(d: float) -> void:
		run(d); bopp = maxf(0.0, bopp - d * 4.0); var bt := beat()
		for i in 10: bar_[i].position.z = Z0 - fposmod((i * 2.0 - bt) * 60.0 / bpm * SP, 20.0 * 60.0 / bpm * SP); bar_[i].visible = on and bar_[i].position.z > -5.4
		for i in amps.size(): (amps[i].material_override as StandardMaterial3D).albedo_color = HUE[i % 4].lightened(.35) if on and posmod(int(floor(bt)) + i, 3) == 0 else HUE[i % 4].darkened(.62)
		for i in 4: pads[i].position.y = lerpf(pads[i].position.y, -.030 if i in keys.values() else -.008, minf(1.0, d * 22.0)); if hold_[i] != null: score += roundi(d * base * 1.4 * mult()); if pos > hold_[i].t + hold_[i].l: let(i)
		for i in range(maxi(0, nx - 6), notes.size()):
			var n: Dictionary = notes[i]; var z: float = Z0 - (n.t - pos) * SP; if z < -5.4: break
			if n.s == 1 and hold_[n.k] != n: continue
			if n.n == null:
				if z > 1.6: continue
				n.n = _note(n)
			var held_: bool = n.s == 1; n.n.position = Vector3(lx(n.k), .0, Z0 if held_ else z); if held_: var lf: float = maxf(.01, (n.t + n.l - pos) * SP); var g: Node3D = n.n.get_meta("tail"); g.scale.z = lf / (n.l * SP); g.position.z = -lf * .5
			if n.s == -1 and z > 1.5: n.n.queue_free(); n.n = null; n.s = -2
		for s in spark: s[1] += d
		spark = spark.filter(func(s): return s[1] < .28); if on: for h in [hero, buddy]: h.position.y = -.70 + absf(sin(bt * PI)) * .035
	func draw_(c: Control) -> void:
		if not on: return
		meter(c); for s in spark: var k: float = s[1] / .28; var p := at(Vector3(lx(s[0]), .02, Z0)); c.draw_arc(p, 40 + k * 60, 0, TAU, 28, Color(HUE[s[0]].lightened(.4), 1.0 - k), 9 * (1.0 - k) + 1); for j in 7: var a: float = j * TAU / 7.0 + s[0]; c.draw_line(p + Vector2.from_angle(a) * (30 + k * 60), p + Vector2.from_angle(a) * (44 + k * 90), Color(1, .95, .7, 1.0 - k), 4)
		for k in 4: if hold_[k] != null: var p := at(Vector3(lx(k), .02, Z0)); c.draw_circle(p, 34 + 6 * sin(t * 40), Color(HUE[k].lightened(.4), .55))
		if pos < 1.0: for k in 4: var x := size.x * (.5 + (k - 1.5) * .125); tx("TAP", Vector2(x, size.y - 30), 26, Color(CREAM, .8), true)
	func demo(_i: int) -> void:
		for n in notes.slice(nx, nx + 4): if n.s == 0 and pos >= n.t - .01: press(n.k)

## -------------------------------------------------------------- the dancing one
class Dance extends Beat:
	var hero: Human; var tiles := []; var flash := [0.0, 0.0, 0.0, 0.0]; var step_ := 0.0; const DIRS := [Vector2.LEFT, Vector2.DOWN, Vector2.UP, Vector2.RIGHT]; var wall := []; var lean := Vector2.ZERO; var mv := 0.0
	func view() -> void: var a := size.x / maxf(1.0, size.y); cam.fov = clampf(rad_to_deg(2.0 * atan(.80 / a)), 36.0, 54.0); cam.look_at_from_position(Vector3(0, 1.25, 3.3), Vector3(0, .82, 0))
	func build() -> void:
		var m := MK.new(); m.box(Vector3(0, -.06, 0), Vector3(2.5, .12, 1.9), Color("2a2f5a")); m.box(Vector3(0, -.5, -1.2), Vector3(9, .1, 6), Color("1a1430")); for s: float in [-1.0, 1.0]: m.cyl(Vector3(s * 1.15, 0, -.85), Vector3(s * 1.15, 2.3, -.85), .05, .05, 14, Color("e8b84a")); m.cyl(Vector3(s * 1.15, 1.0, -.85), Vector3(s * .5, 1.0, -.95), .035, .035, 12, Color("ff5a8a"))
		m.cyl(Vector3(-.5, 1.0, -.95), Vector3(.5, 1.0, -.95), .035, .035, 12, Color("ff5a8a")); put(m); var cs := [Vector3(-.55, .004, 0), Vector3(0, .004, .55), Vector3(0, .004, -.55), Vector3(.55, .004, 0)]
		for i in 4: var g := glow(Vector3(.52, .012, .52), cs[i], HUE[i].darkened(.5)); tiles.append(g); var ar := MK.new(); _arrow(ar, DIRS[i]); put(ar, cs[i] + Vector3(0, .012, 0), .0)
		glow(Vector3(.52, .010, .52), Vector3(0, .003, 0), Color("e8e4f4")); for y in 6: for x in 13: wall.append(glow(Vector3(.62, .48, .04), Vector3((x - 6) * .68, -.2 + y * .54, -2.7), Color("2a2050")))
		hero = Human.make(G.s.look); vp.add_child(hero); if hero is Hero: hero.live = false
		hero.rotation.y = PI; hero.studio(Vector3(-.5, .7, .52)); hero.play("dance"); tunes()
	func _arrow(m: MK, d: Vector2) -> void:
		var f := Vector3(d.x, 0, d.y); var r := Vector3(-d.y, 0, d.x); var c := Color("fff8ee"); m.quad(f * .17, r * -.15 + f * .01, r * .15 + f * .01, f * .17 + r * .001, c, [], Vector3.UP); m.quad(r * .055 + f * .01, r * -.055 + f * .01, r * -.055 - f * .16, r * .055 - f * .16, c, [], Vector3.UP); m.quad(f * .17 + r * .001, r * .15 + f * .01, r * -.15 + f * .01, f * .17, c, [], Vector3.UP); m.quad(r * .055 - f * .16, r * -.055 - f * .16, r * -.055 + f * .01, r * .055 + f * .01, c, [], Vector3.UP)
	func pad(k: int) -> Vector2: var z := size.y * .19; var x := UI.margin() + z * .62; return [Vector2(x, size.y - z * 1.75), Vector2(x + z * 1.02, size.y - z * .68), Vector2(size.x - x - z * 1.02, size.y - z * .68), Vector2(size.x - x, size.y - z * 1.75)][k]
	func tap(p: Vector2, _i: int) -> void:
		if not on: return
		var b_ := -1; var bd := size.y * .24; for k in 4: if p.distance_to(pad(k)) < bd: bd = p.distance_to(pad(k)); b_ = k
		if b_ >= 0: press(b_)
	func press(k: int) -> void:
		flash[k] = 1.0; lean = DIRS[k]; mv = 1.0; var n := near(k)
		if n.is_empty(): miss(); Au.play("back", 1.4, -14)
		else: n.s = 1; n.h = pos; good(pos - n.t)
	func tick(d: float) -> void:
		run(d); var bt := beat() if on else t * 1.6; mv = maxf(0.0, mv - d * 3.2); for i in 4: flash[i] = maxf(0.0, flash[i] - d * 3.0); (tiles[i].material_override as StandardMaterial3D).albedo_color = HUE[i].darkened(.5).lerp(HUE[i].lightened(.35), flash[i])
		var bb := int(floor(bt * 2.0)); if bb != int(step_): step_ = bb; for i in wall.size(): var x := i % 13 - 6; var y := i / 13; var pt: int = posmod(bb / 16, 4); var v := [float(posmod(absi(x) + y + bb, 4) == 0), float(posmod(x + y - bb, 5) == 0), float(y <= int(3.0 + 2.6 * sin(x * 1.1 + bb * .9))), float(maxi(absi(x), absi(y - 3) * 2) == posmod(bb, 7))][pt] as float; (wall[i].material_override as StandardMaterial3D).albedo_color = Color("2a2050").lerp([Color("ff4fa0"), Color("4ac8ff"), Color("ffc93c"), Color("9a6aff")][posmod(bb / 8 + (y if pt == 2 else 0), 4)], v * (.9 if on else .35))
		var j := sin(minf(mv, 1.0) * PI); hero.position = Vector3(lean.x * .26 * j, .02 + absf(sin(bt * PI)) * .03 + j * .10, lean.y * .22 * j); hero.rotation.y = PI + lean.x * .35 * j
	func arrow(c: Control, p: Vector2, k: int, z: float, col: Color, line := 6.0) -> void: var d: Vector2 = DIRS[k]; var r := d.orthogonal(); var pt := PackedVector2Array([p + d * z, p + r * z * .92, p + r * z * .36, p + r * z * .36 - d * z * .82, p - r * z * .36 - d * z * .82, p - r * z * .36, p - r * z * .92]); c.draw_colored_polygon(pt, col); pt.append(pt[0]); c.draw_polyline(pt, UI.INK, line, true)
	func col_(k: int) -> float: return size.x * .5 + (k - 1.5) * size.y * .135 - size.x * .0
	func draw_(c: Control) -> void:
		if not on: return
		var y0 := size.y * .235; var sp := size.y * .52; var z := size.y * .052; UI.bar(c, Rect2(col_(0) - z * 1.45, 0, col_(3) - col_(0) + z * 2.9, size.y), Color(.02, .02, .08, .52), 0, CREAM, 0.0)
		for k in 4: arrow(c, Vector2(col_(k), y0), k, z * (1.0 + flash[k] * .18), Color(1, 1, 1, .20 + flash[k] * .6), 5.0)
		for i in range(maxi(0, nx - 8), notes.size()):
			var n: Dictionary = notes[i]; var y: float = y0 + (n.t - pos) * sp; if y > size.y + 60: break
			var x := col_(n.k)
			if n.s == 1:
				var k: float = (pos - n.h) / .25; if k < 1.0: arrow(c, Vector2(x, y0), n.k, z * (1.0 + k * .8), Color(HUE[n.k].lightened(.5), 1.0 - k), 1.0)
				continue
			if y > -80: arrow(c, Vector2(x, y), n.k, z, HUE[n.k] if n.s == 0 else HUE[n.k].darkened(.6))
		for k in 4: var p := pad(k); var r := size.y * .092; c.draw_circle(p, r + 7, Color(0, 0, 0, .55)); c.draw_circle(p, r, Color(HUE[k], .55 + flash[k] * .45)); arrow(c, p, k, r * .58, CREAM, 4.0)
		meter(c)
	func demo(_i: int) -> void: for n in notes.slice(nx, nx + 4): if n.s == 0 and pos >= n.t - .01: press(n.k)

## -------------------------------------------------------------- the one with the goggles on
class Blade extends Beat:
	var halves := []; var cuts := []; const SP := 6.2; const WX := .52; var ring := []; var trail := {}; var blade := [null, null]; var tip := [Vector3(-.5, .7, .6), Vector3(.5, .7, .6)]; const C2 := [Color("ff4f7a"), Color("3fc4ff")]
	func view() -> void: var a := size.x / maxf(1.0, size.y); cam.fov = clampf(rad_to_deg(2.0 * atan(.98 / a)), 54.0, 72.0); cam.look_at_from_position(Vector3(0, 1.10, 1.7), Vector3(0, .92, -3.0))
	func build() -> void:
		var m := MK.new(); m.box(Vector3(0, -.05, -6.0), Vector3(1.9, .08, 16.0), Color("1a1c44")); for i in 5: m.box(Vector3((i - 2) * .46, -.006, -6.0), Vector3(.010, .006, 16.0), Color("6a5ae0"))
		put(m); for s: float in [-1.0, 1.0]: glow(Vector3(.05, .05, 16.0), Vector3(s * .97, .0, -6.0), C2[int(s > 0)])
		for i in 9:
			var n := Node3D.new(); vp.add_child(n); n.position.z = -2.0 - i * 2.0; for s: float in [-1.0, 1.0]: var g := glow(Vector3(.05, 2.7, .05), Vector3(s * 1.7, 1.0, 0), C2[int(s > 0)].lerp(Color("8a5aff"), .45), n); g.rotation.z = s * -.20
			glow(Vector3(3.0, .05, .05), Vector3(0, 2.32, 0), Color("8a5aff"), n); ring.append(n)
		for i in 60: var a := R.randf() * TAU; var r := R.randf_range(3.5, 9.0); glow(Vector3.ONE * R.randf_range(.02, .06), Vector3(cos(a) * r, 1.5 + sin(a) * r * .6, R.randf_range(-16, -5)), [CREAM, C2[0], C2[1]][i % 3])
		for i in 2: var b_ := Node3D.new(); vp.add_child(b_); var q := MK.new(); q.cyl(Vector3(0, -.14, 0), Vector3.ZERO, .020, .022, 14, Color("2a2c3a")); q.cyl(Vector3(0, -.012, 0), Vector3(0, .012, 0), .034, .034, 16, Color("e8b84a")); put(q, Vector3.ZERO, .003, b_); glow(Vector3(.018, .82, .018), Vector3(0, .43, 0), C2[i].lightened(.55), b_); var au := glow(Vector3(.042, .86, .042), Vector3(0, .43, 0), Color(C2[i], .45), b_); (au.material_override as StandardMaterial3D).transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; blade[i] = b_
		tunes()
	func chart() -> void:
		for c in vp.get_children(): if c.has_meta("note"): c.queue_free()
		var r := RandomNumberGenerator.new(); r.seed = hash([song, dif]); var last := [Vector2.DOWN, Vector2.DOWN]
		for i in notes.size():
			var n: Dictionary = notes[i]; n.l = 0.0; n.c = 0 if n.k < 2 else 1; n.y = [.62, .98, 1.28][r.randi() % 3]; var d: Vector2 = [Vector2.DOWN, Vector2.UP, Vector2.LEFT, Vector2.RIGHT][r.randi() % 4]; if d == last[n.c] or r.randf() < .5: d = -last[n.c]
			n.d = d; last[n.c] = d; n.n = null
	func _cube(n: Dictionary) -> Node3D:
		var o := Node3D.new(); o.set_meta("note", true); vp.add_child(o); var m := MK.new(); var c: Color = C2[n.c]; m.box(Vector3.ZERO, Vector3(.30, .30, .30), c); m.box(Vector3(0, 0, .152), Vector3(.25, .25, .004), c.darkened(.45)); var d := Vector3(n.d.x, -n.d.y, 0); var s := Vector3(-d.y, d.x, 0); var z := Vector3(0, 0, .158); var w_ := Color("fff8ee")
		m.quad(z + d * .02 + s * .095, z + d * .02 - s * .095, z + d * .100, z + d * .1001, w_, [], Vector3.BACK); m.quad(z + d * .1001, z + d * .100, z + d * .02 - s * .095, z + d * .02 + s * .095, w_, [], Vector3.BACK); m.quad(z + s * .03 - d * .09, z - s * .03 - d * .09, z - s * .03 + d * .03, z + s * .03 + d * .03, w_, [], Vector3.BACK); m.quad(z + s * .03 + d * .03, z - s * .03 + d * .03, z - s * .03 - d * .09, z + s * .03 - d * .09, w_, [], Vector3.BACK); put(m, Vector3.ZERO, .006, o); return o
	func where(n: Dictionary) -> Vector3: return Vector3((n.k - 1.5) * WX * .82, n.y, .30 - (n.t - pos) * SP)
	func tap(p: Vector2, i: int) -> void: trail[i] = [[p, t]]
	func drag(p: Vector2, r: Vector2, i: int) -> void:
		if not trail.has(i): return
		var tr: Array = trail[i]; tr.append([p, t]); if tr.size() > 12: tr.pop_front()
		var w3 := ray_z(p, .55); var side := 0 if p.x < size.x * .5 else 1; tip[side] = w3; if not on: return
		var a: Array = tr[maxi(0, tr.size() - 4)]; var v := p - (a[0] as Vector2); if v.length() < size.y * .045: return
		for j in range(nx, mini(notes.size(), nx + 8)):
			var n: Dictionary = notes[j]; if n.s != 0 or absf(n.t - pos) > .20: continue
			var s := at(where(n)); if s.distance_to(Geometry2D.get_closest_point_to_segment(s, a[0], p)) < size.y * .115: slash(n, v.normalized()); return
	func lift(_p: Vector2, i: int) -> void: trail.erase(i)
	func slash(n: Dictionary, v: Vector2) -> void: ## through it, and hopefully the way it said
		var ok := v.dot(n.d) > .55; n.s = 1; var p := where(n); if ok: good((pos - n.t) * .55)
		else: miss(); word = ["WRONG WAY", .45, Color("ff5a4c")]
		Au.play("whoosh", 1.5, -9); Au.play("tick", .8, -4); if n.n: n.n.queue_free(); n.n = null
		var nn := Vector3(v.y, v.x, 0); for s: float in [-1.0, 1.0]: # two halves, parting along the cut
			var m := MK.new(); var c: Color = C2[n.c] if ok else Color("5a5a6a"); m.box(Vector3.ZERO, Vector3(.30, .148, .30), c); m.box(Vector3(0, -s * .0745, 0), Vector3(.28, .004, .28), Color("fff2c8")); var h := put(m, p + nn * s * .08, .005); h.set_meta("note", true); h.rotation.z = nn.angle_to(Vector3.UP) * (-1.0 if nn.x > 0 else 1.0); halves.append([h, nn * s * 1.5 + Vector3(v.x, -v.y, 0) * 1.1 + Vector3(0, .5, 1.0), 0.0, Vector3(R.randf_range(-5, 5), R.randf_range(-3, 3), s * 5.0)])
		cuts.append([at(p), v, 0.0, C2[n.c]])
	func tick(d: float) -> void:
		run(d); var bt := beat() if on else t * .8; for i in ring.size(): var z := -2.0 - i * 2.0 + fposmod((pos if on else t * .3) * SP * .35, 2.0); ring[i].position.z = z; ring[i].scale = Vector3.ONE * (1.0 + .05 * maxf(0.0, 1.0 - fposmod(bt, 1.0) * 3.0))
		for i in range(maxi(0, nx - 6), notes.size()):
			var n: Dictionary = notes[i]; if n.s == 1: continue
			var p := where(n); if p.z < -13.0: break
			if n.n == null:
				if n.s != 0: continue
				n.n = _cube(n)
			n.n.position = p; n.n.rotation.z = (1.0 - smoothstep(-12.0, -8.0, p.z)) * 2.0; if n.s < 0 and p.z > 1.6: n.n.queue_free(); n.n = null; n.s = -2
		for h in halves: h[1].y -= 5.5 * d; h[0].position += h[1] * d; h[0].rotation += h[3] * d; h[2] += d; if h[2] > .9: h[0].queue_free()
		halves = halves.filter(func(h): return h[2] <= .9); for c in cuts: c[2] += d
		cuts = cuts.filter(func(c): return c[2] < .25); for i in 2: var rest := Vector3(-.46 if i == 0 else .46, .52 + .02 * sin(t * 2.0 + i), .78); var g: Vector3 = tip[i] if trail.size() > 0 and tip[i].distance_to(rest) > .01 and on else rest; var hand_ := Vector3(rest.x * .75, .46, 1.02); var to := (g + Vector3(0, .0, -.30) - hand_).normalized() if trail.size() > 0 else Vector3(rest.x * -.25, .8, -.6).normalized(); var bs: Node3D = blade[i]; bs.position = bs.position.lerp(hand_, minf(1.0, d * 18.0)); var q := Quaternion(Vector3.UP, to); bs.quaternion = bs.quaternion.slerp(q, minf(1.0, d * 26.0))
	func draw_(c: Control) -> void:
		for i in trail: var tr: Array = trail[i]; for j in range(1, tr.size()): var k: float = 1.0 - (t - tr[j][1]) / .22; if k > 0.0: c.draw_line(tr[j - 1][0], tr[j][0], Color(1, 1, 1, k * .8), 14.0 * k); 
		for u in cuts: var k: float = u[2] / .25; var v: Vector2 = u[1] * (170 + k * 160); c.draw_line(u[0] - v, u[0] + v, Color(1, 1, 1, 1.0 - k), 12.0 * (1.0 - k) + 1); c.draw_line(u[0] - v * .8, u[0] + v * .8, Color(u[3], 1.0 - k), 26.0 * (1.0 - k) + 1)
		if on: meter(c)
	func demo(_i: int) -> void: for n in notes.slice(nx, nx + 4): if n.s == 0 and pos >= n.t - .01: slash(n, n.d)
