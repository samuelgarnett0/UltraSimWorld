class_name Life
extends Node3D
## What everybody else is doing: people busy in gardens, squares and yards, dogs out with their owners, cats on their rounds.

var w: World; var folk := []; var dogs := []; var cats := []; var lead: ImmediateMesh; var t := 0.0; var scan := 0.0; var used := {}
const DOGS := ["Biscuit", "Winston", "Nelson", "Bella", "Duke", "Mabel", "Poppy", "Rolo", "Gravy", "Keith", "Barry", "Marmite", "Pickle", "Dave"]
const CATS := ["Mr Tibbs", "Smudge", "Tinker", "Kevin", "Pudding", "Lord Percy", "Socks", "Mabel", "Gary", "Beans"]
## What two people standing about might be saying. Pairs: one line, then the answer.
const NATTER := [["They've put the bins up again.", "Up where?"], ["Eight quid for a sandwich.", "Was it a good one, at least?"], ["He's moved back in with his mum.", "At forty-one?"], ["I said to her, I said, no.", "And what did she say?"], ["Council's digging the road up.", "They only just did it."], ["My knee says rain.", "Your knee always says rain."], ["Did you see that light over Portland?", "Drone, they said. Drone my arse."], ["She's selling. Two hundred and forty.", "For that? It's got damp!"], ["Our Kyle's gone to Southampton.", "Top plate or bottom?"], ["Bloke at work can lift a van.", "They never last, them ones."], ["Gull had my whole bag of chips.", "Mine took a pasty. Hot."], ["You coming down the pub later?", "I'm off it. Till six."], ["Somebody's been over my back fence.", "Get one of them alarms."], ["Forty quid to fill the car.", "I've stopped looking."], ["The doctor said cut down.", "On what?", ], ["They've shut the library Wednesdays.", "Only day I go."], ["He won three grand at the casino.", "And lost four, I heard."], ["Tide's right out.", "Always is when you want a swim."]]

func _exit_tree() -> void: Ped.benches_done()
func setup(ww: World) -> void:
	w = ww; var mi := MeshInstance3D.new(); lead = ImmediateMesh.new(); mi.mesh = lead; var m := StandardMaterial3D.new(); m.albedo_color = Color("2b3038"); m.roughness = 1.0; mi.material_override = m; mi.extra_cull_margin = 200.0; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(mi)
	var q: int = G.settings.quality; var kinds := ["lab", "staff", "collie", "jack", "sausage", "grey", "shep", "lab", "jack"]
	for i in [4, 6, 8][q]:
		var b := Beast.make(kinds[i], "", randf_range(.94, 1.06)); add_child(b); dogs.append({b = b, own = null, name = DOGS[(i * 5 + 2) % DOGS.size()], p = Vector3(0, -600, 0), v = 0.0, st = "off", t = 0.0, side = 1.0, next = 5.0, yap = 0.0, cd = 0.0, loose = 0.0}); b.visible = false
	var cc: Array = Beast.coats("cat")
	for i in [4, 6, 7][q]:
		var b := Beast.make("cat", cc[i % cc.size()], randf_range(.95, 1.12)); add_child(b); cats.append({b = b, name = CATS[i], p = Vector3(0, -600, 0), v = 0.0, st = "off", t = 0.0, to = Vector3.ZERO, cd = 0.0, a = Vector3.ZERO, z = Vector3.ZERO, dur = 1.0}); b.visible = false
## People for the spots. They join the ordinary crowd, so they can be talked to, robbed, bumped and run over like anyone else.
func staff(r: RandomNumberGenerator) -> void:
	for i in [10, 18, 26][G.settings.quality]:
		var l := Look.random(r); if i < 5: l.sex = 1; l.old = true; l.hair_col = 9 + i % 2; l.hair = [8, 10, 12, 8, 10][i]; l.top = [7, 6, 9, 13, 6][i]; l.legs = [0, 4, 0, 4, 0][i]
		var p := Ped.make(w, l); w.add_child(p); w.peds.append(p); p.reset(); p.resident = true; p.state = "off"; p.visible = false; p.global_position = Vector3(0, -500, 0); folk.append(p)

func _hidden(p: Vector3, fresh: bool) -> bool: return fresh or not w.on_screen(p) or p.distance_to(w.cam.global_position) > 62.0
func _open(i: int) -> bool: return not used.has(i)
## Sends spare people to places worth being, closest first, never where the player can see them arrive.
## Only the first look round, behind the loading picture, does it all at once. After that it is a few places looked at and one person sent in any frame: a dozen in one go was a stumble every time.
func assign(fresh := false) -> void:
	_at = 0; _near = []; _clear(fresh)
	while _look(9999, fresh): pass
	while _send(fresh): pass
	_at = -1
var _at := -1; var _near := []
func _clear(fresh: bool) -> void:
	var me := w.outside_pos()
	for p: Ped in folk:
		if p.spot >= 0 and p.state != "off" and (p.global_position.distance_to(me) > 84.0 or (fresh and p.global_position.distance_to(me) > 60.0)): _free(p)
func _look(n: int, fresh := false) -> bool: # true while there are more places to look at
	var me := w.outside_pos(); var S: Array = w.town.backs.spots; var wet := Weather.raining(w); var h := G.h(); var night := h > 22.0 or h < 6.0; var near := _near; var end := mini(S.size(), _at + n)
	for i in range(_at, end):
		var d: float = S[i][0].distance_to(me); if d < 62.0 and d > 3.0 and not used.has(i) and not (night and S[i][2] in ["dig", "water", "harvest", "yoga", "detect", "sit", "lounge", "swing", "waltz", "paint", "preach", "serve"]) and not (wet and S[i][2] in Weather.INDOORS) and _hidden(S[i][0], fresh): near.append([d + (14.0 if S[i][2] == "idle" else 0.0) - (30.0 if S[i][2] in ["serve", "yoga", "detect", "waltz", "guitar", "preach", "paint"] else 0.0), i])
	_at = end
	if _at < S.size(): return true
	near.sort_custom(func(a, b): return a[0] < b[0]); return false
func _send(fresh := false) -> bool: # one person, or two who are to talk to each other. True while there is more to do
	var S: Array = w.town.backs.spots; var idle := folk.filter(func(p): return p.spot < 0); var cap := maxi(1, roundi(folk.size() * clampf(Bustle.now(w.dn.rainy) * 1.05, .08, 1.0)))
	if _near.is_empty() or idle.is_empty() or folk.size() - idle.size() >= cap: _near = []; return false
	var i: int = _near.pop_front()[1]; if i >= S.size() or used.has(i): return true
	var s: Array = S[i]; var act: String = s[2]; if not _hidden(s[0], fresh): return true # he has turned round since
	if act == "sit" and not fresh and not (idle[-1] as Ped).bench_known(i, s[0], s[1]): _near.append([0.0, i]); return true
	if act == "talk":
		if idle.size() < 2: act = "phone"
		else: var o: Ped = idle.pop_back(); o.take_spot(i, s[0] + s[1] * 1.12, -s[1], "listen"); o.mate = idle[-1]; idle[-1].mate = o
	if act in ["yoga", "waltz"]: var old := idle.filter(func(p): return p.look.get("old", false)); if not old.is_empty(): idle.erase(old[0]); idle.append(old[0])
	used[i] = true; idle[-1].take_spot(i, s[0], s[1], act); return true
func _staffing() -> void:
	if scan < 0.0 and _at < 0: scan = .7; _at = 0; _near = []; _clear(false)
	elif _at >= 0 and _at < w.town.backs.spots.size(): _look(48)
	elif _at >= 0 and not _send(): _at = -1
func _free(p: Ped) -> void:
	used.erase(p.spot); p.spot = -1; p.mate = null; p.state = "off"; p.visible = false; p.global_position = Vector3(0, -500, 0); p.h.hold(""); p.h.position = Vector3.ZERO

func fresh() -> void: # the scene has just loaded
	for p: Ped in folk: if p.spot >= 0: _free(p)
	assign(true)
	for d in dogs: d.own = null; d.st = "off"; d.b.visible = false
	for p: Ped in w.peds: if p.state == "walk" and p.visible and not p.resident and randf() < .34: walkies(p)
	for c in cats: _home(c, true)

# ---------------------------------------------------------------- dogs
func walkies(p: Ped) -> void: ## this person has a dog with them today
	if p.cop or p.dog or p.together or p.gait == "jog" and randf() < .5: return
	for d in dogs:
		if d.own == null or not is_instance_valid(d.own) or d.own.state == "off" or d.own.dog != d:
			if d.p.distance_to(w.outside_pos()) < 60.0 and d.st != "off": continue
			d.own = p; p.dog = d; d.side = -1.0 if randf() < .5 else 1.0; var f := -p.global_basis.z; d.p = p.global_position + f * .9 + p.global_basis.x * d.side * .4; d.p.y = Town.height(d.p.x, d.p.z); d.st = "heel"; d.next = randf_range(4, 12); d.b.position = d.p; d.b.rotation.y = p.rotation.y; d.b.visible = true; d.v = p.pace; d.loose = 0.0
			p.gait = "walk_bag" if not p.look.get("old", false) else "walk_old"; p.pace = clampf(p.pace, .95, 1.45); return
func _dog(d: Dictionary, dt: float) -> void:
	var b: Beast = d.b; if d.st == "off": b.visible = false; return
	var me := w.player.global_position; var dp: float = d.p.distance_to(me)
	if dp > 82.0: d.st = "off"; b.visible = false; if d.own and is_instance_valid(d.own) and d.own.dog == d: d.own.dog = null; d.own = null
	if d.st == "off": return
	var o: Ped = d.own; var on: bool = o != null and is_instance_valid(o) and o.dog == d and o.state != "off" and o.global_position.distance_to(d.p) < 14.0
	var up: bool = on and o.state in ["walk", "chat", "static"]; d.t -= dt; d.next -= dt; d.yap -= dt; d.cd -= dt; var tgt: Vector3 = d.p; var fast := 0.0; var ps := {wag = .45, up = .6}; b.look = null
	if up:
		var f := -o.global_basis.z; var r := o.global_basis.x; var od: float = o.global_position.distance_to(d.p)
		match d.st:
			"heel":
				tgt = o.global_position + f * (1.05 + .25 * sin(t * .37 + d.side)) + r * d.side * (.42 + .10 * sin(t * .53)); fast = o.pace if o.vis_speed > .1 else 0.0
				if o.vis_speed < .1 and d.p.distance_to(tgt) < .5: d.st = "wait"; d.t = 2.0
				if d.next < 0.0 and o.vis_speed > .1: # something smells interesting
					var l := _lamp(d.p, 2.2); d.st = "sniff"; d.t = randf_range(1.8, 3.6); d.at = (l + (d.p - l).normalized() * .42) if l != Vector3.INF else d.p + r * d.side * .35; d.cock = l != Vector3.INF and randf() < .65; o.wait = d.t + 1.3 + (2.0 if d.cock else 0.0); o.minding = b
				if dp < 3.0 and w.player.velocity.length() < 1.2 and d.cd < 0.0: d.st = "greet"; d.t = randf_range(2.5, 5.0); d.cd = 25.0; o.wait = d.t + .6; o.minding = b
			"sniff":
				tgt = d.at; ps = {sniff = 1.0, wag = .5, up = .75}
				if d.t < 0.0: d.st = "cock" if d.cock else "heel"; d.t = 2.0; d.next = randf_range(9, 24); if not d.cock and randf() < .4: o.bark(["Come on, %s." % d.name, "%s, leave it." % d.name, "What've you found?", "Don't eat that."], 1.7)
			"cock":
				ps = {cock = 1.0, up = .85, wag = .0}
				if d.t < 0.0: d.st = "heel"; o.bark(["Good lad.", "Finished?", "Every single lamp post.", "Come on then, %s." % d.name], 1.6)
			"greet":
				var tm: Vector3 = me - d.p; tm.y = 0; tgt = me - tm.normalized() * .75; var lim: Vector3 = tgt - o.global_position; if lim.length() > 1.9: tgt = o.global_position + lim.normalized() * 1.9
				b.look = w.player; ps = {wag = 1.0, up = .9}; if d.p.distance_to(tgt) < .25: ps.sit = 1.0 if d.get("pet", 0.0) > 0.0 or d.t < 1.6 else 0.0
				if G.s.weapon != "" : d.st = "guard"
				if d.t < 0.0 or dp > 5.0: d.st = "heel"; d.next = randf_range(6, 14)
			"wait":
				ps = {sit = 1.0, wag = .5}; b.look = w.player if dp < 5.0 else o
				if o.vis_speed > .1: d.st = "heel"; d.next = maxf(d.next, 3.0)
				if dp < 2.6 and w.player.velocity.length() < .8 and d.cd < 0.0: d.st = "greet"; d.t = 4.0; d.cd = 25.0; o.wait = 4.6; o.minding = b
			"guard":
				b.look = w.player; ps = {low = .35, up = .9, wag = .05}; if d.yap < 0.0 and dp < 8.0: _yap(d)
				if G.s.weapon == "" or dp > 9.0: d.st = "heel"
			_: d.st = "heel"
		if od > 2.05: tgt = o.global_position + f * .8 + r * d.side * .4; fast = 2.6
		if G.s.weapon != "" and dp < 6.0: d.st = "guard"
	elif o != null and is_instance_valid(o) and o.state in ["down", "dead", "tumble"]: # stays with them
		tgt = o.global_position + (d.p - o.global_position).normalized() * .8; ps = {sit = 1.0 if o.state != "tumble" else 0.0, wag = .0, up = .15}; b.look = w.player if dp < 6 else o; if d.yap < 0.0 and dp < 9.0: _yap(d)
		if o.state == "tumble": ps = {up = .9, low = .2}
	elif o != null and is_instance_valid(o) and o.state == "fight": # has a go too
		var tm: Vector3 = d.p - me; tm.y = 0; tgt = me + tm.normalized().rotated(Vector3.UP, sin(t * 1.3) * .8) * 1.25; fast = 3.4; b.look = w.player; ps = {low = .3, up = 1.0, wag = .1}; if d.yap < 0.0: _yap(d)
	else: # on its own: legs it, then wanders
		d.loose += dt; if d.st != "loose": d.st = "loose"; d.t = 0.0; d.away = (d.p - me).normalized()
		if d.loose < 5.0: tgt = d.p + d.away * 4.0; fast = 6.0; ps = {up = .1}
		else:
			if d.t < 0.0: d.t = randf_range(2, 6); d.at = d.p + Vector3(randf_range(-6, 6), 0, randf_range(-6, 6)); d.sn = randf() < .5
			tgt = d.at if d.has("at") else d.p; ps = {sniff = 1.0 if d.get("sn", false) and d.p.distance_to(tgt) < .4 else 0.0}
	if d.get("pet", 0.0) > 0.0: d.pet -= dt; ps = {sit = 1.0, wag = 1.0, up = .8}; b.look = w.player; tgt = d.p; d.t = maxf(d.t, .5)
	_go(d, tgt, fast, dt, 6.5 if d.st == "loose" or not up else 3.2); b.pose(ps)
func _yap(d: Dictionary) -> void: d.yap = randf_range(.55, 1.5); d.b.bark(); Au.play("bark", clampf(.62 / d.b.H, .8, 1.7) * randf_range(.94, 1.06), -3.0 - minf(20.0, d.p.distance_to(w.player.global_position)) * .8)
func _lamp(p: Vector3, r: float) -> Vector3:
	for l: Vector3 in w.town.lamps: if Vector2(l.x - p.x, l.z - p.z).length_squared() < r * r: return Vector3(l.x, Town.height(l.x, l.z), l.z)
	return Vector3.INF
## Moves an animal towards a point: speeds up, slows down, turns before it goes, and goes round things.
func _go(d: Dictionary, tgt: Vector3, base: float, dt: float, top: float) -> void:
	var b: Beast = d.b; var to: Vector3 = tgt - d.p; to.y = 0; var L := to.length(); var want := 0.0 if L < .12 else clampf(base * .9 + (L - .10) * 1.7, .35, top); d.v = move_toward(d.v, want, dt * (9.0 if want > d.v else 11.0))
	if L > .12:
		var dir := to / L; var a := atan2(-dir.x, -dir.z); b.rotation.y = lerp_angle(b.rotation.y, a, 1.0 - exp(-dt * (5.0 + d.v * 1.6))); var f := -Basis(Vector3.UP, b.rotation.y).z; var al := maxf(0.0, f.dot(dir)); f = f.lerp(dir, .45).normalized()
		if (Engine.get_process_frames() + b.get_index()) % 4 == 0 and d.v > .3: d.wall = w.wall_between(d.p + Vector3(0, .28, 0), d.p + Vector3(0, .28, 0) + f * (.45 + d.v * .1))
		if d.get("wall", false): f = f.rotated(Vector3.UP, 1.3 if fposmod(t * .2 + b.get_index() * .31, 1.0) < .5 else -1.3); d.v = minf(d.v, 1.2); if w.wall_between(d.p + Vector3(0, .28, 0), d.p + Vector3(0, .28, 0) + f * .4): al = 0.0
		d.p += f * minf(d.v * al, L / maxf(dt, .001)) * dt
	elif b.look and is_instance_valid(b.look) and d.v < .1: var q: Vector3 = b.look.global_position - d.p; if absf(wrapf(atan2(-q.x, -q.z) - b.rotation.y, -PI, PI)) > .7: b.rotation.y = lerp_angle(b.rotation.y, atan2(-q.x, -q.z), 1.0 - exp(-dt * 3.0))
	d.p.y = lerpf(d.p.y, Town.height(d.p.x, d.p.z), 1.0 - exp(-dt * 14.0)); var mv: Vector3 = d.p - b.position; mv.y = 0; b.position = d.p
	if d.p.distance_squared_to(w.cam.global_position) < 2300.0: b.tick(dt, mv.length() / maxf(dt, .001))
	if d.v > .8 and Engine.get_process_frames() % 12 == 0: w.birds.startle(d.p, 1.5)

func _leads() -> void:
	lead.clear_surfaces(); var any := false
	for d in dogs:
		if d.st == "off" or not d.b.visible or d.own == null or not is_instance_valid(d.own) or not d.own.state in ["walk", "chat", "static"] or d.own.dog != d or d.p.distance_to(w.cam.global_position) > 34.0: continue
		var a: Vector3 = d.own.h.hand.global_position - Vector3(0, .07, 0); var z: Vector3 = d.b.collar(); var L := a.distance_to(z); if L > 3.2: continue
		if not any: lead.surface_begin(Mesh.PRIMITIVE_TRIANGLES); any = true
		var sag := sqrt(maxf(0.0, 2.1 * 2.1 - L * L)) * .34; var pv := Vector3.ZERO; var n := 9
		for i in n + 1:
			var u := float(i) / n; var p := a.lerp(z, u) - Vector3(0, sin(u * PI) * sag, 0); p.y = maxf(p.y, Town.height(p.x, p.z) + .03)
			if i > 0:
				var dir := (p - pv).normalized(); var x := dir.cross(Vector3.UP).normalized() * .0075; var y := x.cross(dir).normalized() * .0075
				for q in [[x, y], [y, -x], [-x, -y], [-y, x]]: for k in [pv + q[0], pv + q[1], p + q[0], p + q[0], pv + q[1], p + q[1]]: lead.surface_set_normal((q[0] + q[1]).normalized()); lead.surface_add_vertex(k)
			pv = p
	if any: lead.surface_end()

# ---------------------------------------------------------------- cats
func _home(c: Dictionary, fresh_ := false) -> void:
	var me: Vector3 = w.outside_pos(); var L: PackedVector3Array = w.town.backs.cats; c.st = "off"; c.b.visible = false
	for i in 14:
		if L.is_empty(): return
		var p: Vector3 = L[randi() % L.size()]; var d: float = p.distance_to(me); if d > 58.0 or d < 5.0 or not _hidden(p, fresh_) or cats.any(func(o): return o.b != c.b and o.st != "off" and o.p.distance_to(p) < 5.0): continue
		var h := w.ray(p + Vector3(0, 2.6, 0), p + Vector3(0, -.4, 0)); c.p = Vector3(p.x, h.position.y if not h.is_empty() else Town.height(p.x, p.z), p.z); c.st = "rest"; c.t = randf_range(4, 16); c.mood = ["sit", "lie", "groom", "sit"].pick_random(); c.b.position = c.p; c.b.rotation.y = randf() * TAU; c.b.visible = true; c.v = 0.0; c.b.pose({"sit": {sit = 1.0}, "lie": {lie = 1.0}, "groom": {sit = 1.0, groom = 1.0}}[c.mood]); c.b.snap(); return
func _cat(c: Dictionary, dt: float) -> void:
	var b: Beast = c.b; var me := w.player.global_position
	if c.st == "off":
		if randf() < dt * .8: _home(c)
		return
	var dm: float = c.p.distance_to(me); c.t -= dt; c.cd -= dt; var ps := {wag = .5, up = .6}; b.look = null
	if dm > 66.0 or (me.y > 200.0): c.st = "off"; b.visible = false; return
	var sp := Vector2(w.player.velocity.x, w.player.velocity.z).length() if not w.player.car else absf(w.player.car.speed) * 1.5
	if c.st in ["rest", "stroll"] and c.cd < 0.0:
		for d: Dictionary in dogs: if d.st != "off" and d.p.distance_to(c.p) < 3.0: c.st = "arch"; c.t = 1.2; c.cd = 6.0; c.from = d.p; Au.play("hiss", 1.0, -8.0)
		if (sp > 3.6 and dm < 6.5) or (w.player.car and dm < 8.0 and sp > 5.0): _flee(c, me)
	match c.st:
		"rest":
			if dm < 6.0: b.look = w.player
			ps = {"sit": {sit = 1.0, wag = .4}, "lie": {lie = 1.0, wag = .3}, "groom": {sit = 1.0, groom = 1.0 if fmod(t + b.get_index(), 9.0) < 6.0 else 0.0}}[c.mood]
			if dm < 1.9 and sp < 1.0 and c.t < 6.0 and c.p.y - me.y < .5: c.st = "rub"; c.t = 5.0
			elif c.t < 0.0: _stroll(c)
		"stroll":
			ps = {up = .85, wag = .4}; _go(c, c.to, .55, dt, 1.0)
			if c.p.distance_to(c.to) < .3 or c.t < 0.0: c.st = "rest"; c.t = randf_range(5, 18); c.mood = ["sit", "lie", "groom"].pick_random(); c.b.pose({})
			b.pose(ps); return
		"rub": # decides you will do, and winds round your legs
			var a: float = t * 1.5; _go(c, me + Vector3(cos(a), 0, sin(a)) * .48, .6, dt, 1.4); b.pose({up = 1.0, wag = .7}); if dm < 1.2 and fmod(t, 1.6) < dt: Au.play("purr", 1.0, -12.0)
			if c.t < 0.0 or sp > 2.4 or dm > 3.0: c.st = "rest"; c.t = 8.0; c.mood = "sit"
			return
		"arch":
			ps = {arch = 1.0, up = 1.0, wag = .1}; if c.t < 0.0: _flee(c, c.from)
		"flee":
			b.pose({up = .15, low = .15}); var f: Vector3 = (c.to - c.p); f.y = 0; f = f.normalized(); _go(c, c.p + f * 3.0, 5.0, dt, 6.2)
			var h := w.ray(c.p + Vector3(0, .25, 0), c.p + Vector3(0, .25, 0) + f * .8)
			if not h.is_empty(): # over the fence, or onto it
				var top := w.ray(h.position + f * .10 + Vector3(0, 2.7, 0), h.position + f * .10); if not top.is_empty() and top.position.y - c.p.y < 2.5 and top.position.y - c.p.y > .2: _leap(c, top.position, .46 + (top.position.y - c.p.y) * .10, "perch"); return
				c.to = c.p + f.rotated(Vector3.UP, [1.4, -1.4].pick_random()) * 10.0
			if c.p.distance_to(c.to) < .8 or c.t < 0.0: c.st = "rest"; c.t = randf_range(5, 12); c.mood = "sit"; c.cd = 1.0
			return
		"leap":
			c.k += dt / c.dur; var k := clampf(c.k, 0, 1); var p: Vector3 = c.a.lerp(c.z, smoothstep(-.1, 1.0, k)); p.y = lerpf(c.a.y, c.z.y, k * (2.0 - k)) + sin(k * PI) * .22; var dy: float = p.y - c.p.y; c.p = p; b.position = p; b.rotation.x = lerpf(b.rotation.x, clampf(dy / maxf(dt, .001) * .16, -.7, .9) * (1.0 - smoothstep(.75, 1.0, k)), 1.0 - exp(-dt * 18)); b.pose({up = .2}); b.tick(dt, 4.0)
			if k >= 1.0: b.rotation.x = 0.0; c.st = c.after; c.t = randf_range(1.5, 6.0); c.mood = "sit"; c.v = 0.0
			return
		"perch": # sat on top, judging
			b.rotation.x = 0.0; ps = {sit = 1.0, wag = .7}; b.look = w.player if dm < 12.0 else null; b.position = c.p; b.tick(dt, 0.0); b.pose(ps)
			if c.t < 0.0 or (dm < 1.8 and sp > 1.0): var f := -Basis(Vector3.UP, b.rotation.y).z; if (me - c.p).dot(f) > 0 and dm < 5.0: f = -f
			if c.t < 0.0 or (dm < 1.8 and sp > 1.0):
				var f := -Basis(Vector3.UP, b.rotation.y).z; if (me - c.p).dot(f) > 0 and dm < 5.0: f = -f
				var z: Vector3 = c.p + f * 1.1; var h := w.ray(z + Vector3(0, .5, 0), z - Vector3(0, 3.0, 0)); z.y = h.position.y if not h.is_empty() else Town.height(z.x, z.z); b.rotation.y = atan2(-f.x, -f.z); c.cd = 2.0; _leap(c, z, .42, "rest")
			return
	b.pose(ps); b.position = c.p; if c.p.distance_squared_to(w.cam.global_position) < 1600.0: b.tick(dt, 0.0)
	elif not b.visible: b.visible = true
func _leap(c: Dictionary, z: Vector3, dur: float, after: String) -> void: c.a = c.p; c.z = z; c.k = 0.0; c.dur = dur; c.after = after; c.st = "leap"; var d: Vector3 = z - c.p; if Vector2(d.x, d.z).length() > .05: c.b.rotation.y = atan2(-d.x, -d.z)
func _flee(c: Dictionary, from: Vector3) -> void: var d: Vector3 = c.p - from; d.y = 0; d = d.normalized().rotated(Vector3.UP, randf_range(-.5, .5)) if d.length() > .1 else Vector3.FORWARD; c.to = c.p + d * 14.0; c.st = "flee"; c.t = 4.0; c.cd = 1.0
func _stroll(c: Dictionary) -> void:
	for i in 5:
		var a := randf() * TAU; var q: Vector3 = c.p + Vector3(cos(a), 0, sin(a)) * randf_range(2.0, 7.0); if not w.wall_between(c.p + Vector3(0, .2, 0), q + Vector3(0, .2, 0)): c.to = q; c.st = "stroll"; c.t = 14.0; return
	c.t = 6.0; c.mood = ["sit", "lie", "groom"].pick_random()

# ---------------------------------------------------------------- every frame
func near_pet(p: Vector3) -> Dictionary: ## a dog or cat close enough to fuss
	for d in dogs: if d.st in ["greet", "wait", "heel", "sniff"] and d.p.distance_to(p) < 1.35 and d.get("pet", 0.0) <= 0.0: return d
	for c in cats: if c.st in ["rest", "rub"] and Vector2(c.p.x - p.x, c.p.z - p.z).length() < 1.15 and c.p.y - p.y < 1.2: return c
	return {}
func tick(dt: float, on: bool) -> void:
	visible = on; if not on: return
	t += dt; scan -= dt
	var a := Time.get_ticks_usec()
	_staffing(); a = w._took("staffing", a)
	Weather.tick(w, dt); a = w._took("weather", a); Famous.tick(w, dt); a = w._took("famous", a); Guide.tick(w, dt); a = w._took("guide", a)
	for d in dogs: _dog(d, dt)
	for c in cats: _cat(c, dt)
	_leads()
