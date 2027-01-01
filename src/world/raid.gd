class_name Raid extends Node3D
## Being in somebody else's house: who is home, what they get on with, what they can see and what they hear.
## They are people having an evening in. Their sight is a wedge drawn on the floor that walls and furniture cut short, and the drawing and the rule are the same rays.
const HALF := .60; const FAR := 6.2; const RAYS := 34
const SEATS := ["sofa_tat", "sofa", "sofa_3", "sofa2", "sofa_ch", "arm", "arm_w"]
const HM := ["Hello?", "Is that you?", "Who's there?", "Did you leave that window open?", "...Mr Tibbs?"]
const NOTHING := ["Must be the pipes.", "Bloody seagulls.", "I'm going mad.", "Old houses.", "Nothing. Course it's nothing."]
const SPOTTED := ["Who the hell are you?!", "GET OUT! Get out of my house!", "Oh my God. Oh my God!", "I'm ringing the police!"]
class One:
	var h: Human; var st := "day"; var t := 0.0; var jobs := []; var job := 0; var path := PackedVector2Array(); var sus := 0.0; var wake := 0.0; var fan: MeshInstance3D; var im: ImmediateMesh; var mark: Label3D; var last := Vector3.ZERO; var nerve := .5; var trusts := false; var there := false; var from := 0.0; var rise := 0.0; var sit: Tween; var up := Vector3.ZERO
var w: World; var I: Interior; var g := AStarGrid2D.new(); var folk := []; var step_t := 0.0; var touch_t := 0.0; var seen := false; var called := false; var fmat: StandardMaterial3D; var b := {}

static func make(ww: World, bb: Dictionary, s: Dictionary, how: String) -> Raid:
	var r := Raid.new(); r.w = ww; r.I = ww.inside; r.b = bb; ww.inside.add_child(r); r._grid(); r.fmat = StandardMaterial3D.new(); r.fmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; r.fmat.vertex_color_use_as_albedo = true; r.fmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; r.fmat.cull_mode = BaseMaterial3D.CULL_DISABLED; r.fmat.disable_fog = true
	var p: Dictionary = ww.acts.doors.who(bb); var F: Dictionary = Doors.FOLK[p.k]
	if how == "force": var o := r.add(p.look, F.nerve); o.h.position = ww.inside.spawn + Vector3(1.3, 0, -1.7); o.h.rotation.y = PI * .85; r.go(o, "beat"); r.called = true
	elif how == "con": var o := r.add(p.look, F.nerve); o.trusts = true; r.settle(o, "kitchen")
	elif s.home:
		if not s.get("back", false): r.settle(r.add(p.look, F.nerve), "bed" if s.asleep else "") # else that is them out in the garden
		var rr := RandomNumberGenerator.new(); rr.seed = hash([int(bb.id), 5]) # who else lives here never changes
		if bb.tier >= 1 and rr.randf() < .36: var l := Look.random(rr); r.settle(r.add(l, rr.randf()), "bed" if s.asleep else "other")
	return r

func _grid() -> void:
	var P := I.plan; var gz: int = P.reach.size() / maxi(1, P.gx); g.region = Rect2i(0, 0, P.gx, gz); g.cell_size = Vector2.ONE * .2; g.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES; g.update()
	for i in P.reach.size(): if P.reach[i] != 2: g.set_point_solid(Vector2i(i % P.gx, i / P.gx), true)
func _cell(p: Vector2) -> Vector2i: ## the nearest place to stand
	var c := Vector2i(int((p.x + I.size.x * .5) / .2), int((p.y + I.size.y * .5) / .2)); var best := Vector2i(-1, -1); var bd := 1e9
	for r in 9:
		for x in range(-r, r + 1): for y in range(-r, r + 1):
			if maxi(absi(x), absi(y)) == r and g.is_in_boundsv(c + Vector2i(x, y)) and not g.is_point_solid(c + Vector2i(x, y)): var d := Vector2(x, y).length(); if d < bd: bd = d; best = c + Vector2i(x, y)
		if best.x >= 0: return best
	return best
func _pt(c: Vector2i) -> Vector2: return Vector2((c.x + .5) * .2 - I.size.x * .5, (c.y + .5) * .2 - I.size.y * .5)
func way(a: Vector3, z: Vector3) -> PackedVector2Array:
	var c := _cell(Vector2(a.x, a.z)); var d := _cell(Vector2(z.x, z.z)); var o := PackedVector2Array(); if c.x < 0 or d.x < 0: return o
	var ids := g.get_id_path(c, d); var l := []
	for q in ids: l.append(_pt(q))
	var i := 0 # straight lines wherever there is room for one
	while i < l.size():
		o.append(l[i]); var j := l.size() - 1
		while j > i + 1 and not _open(l[i], l[j]): j -= 1
		if i == l.size() - 1: break
		i = j
	return o
func _open(a: Vector2, z: Vector2) -> bool:
	var n := int(a.distance_to(z) / .12) + 1
	for i in n + 1: var q := a.lerp(z, float(i) / n); var c := Vector2i(int((q.x + I.size.x * .5) / .2), int((q.y + I.size.y * .5) / .2)); if not g.is_in_boundsv(c) or g.is_point_solid(c): return false
	return true

func add(l: Dictionary, nerve: float) -> One:
	var o := One.new(); o.h = Human.make(l, 0); add_child(o.h); o.nerve = nerve; o.jobs = _jobs(); folk.append(o)
	o.im = ImmediateMesh.new(); o.fan = MeshInstance3D.new(); o.fan.mesh = o.im; o.fan.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(o.fan)
	o.mark = Label3D.new(); o.mark.font = UI.F_TITLE; o.mark.font_size = 120; o.mark.pixel_size = .0036; o.mark.outline_size = 34; o.mark.outline_modulate = Color(.02, .05, .12); o.mark.billboard = BaseMaterial3D.BILLBOARD_ENABLED; o.mark.no_depth_test = true; o.mark.visible = false; add_child(o.mark); return o
## Everything there is to do in this house, from the furniture that is in it: {k, at, y, rot, stand, a, secs}
func _jobs() -> Array:
	var o := []; var P := I.plan
	for it in I.layout:
		var k: String = it[0]; var m := Plan.mesh_of(k); var x := Plan.xf(it[1], it[2], it[3]); var bx := Plan.bb(k); var fr: float = bx[3]; var yaw := deg_to_rad(it[3] + 180.0)
		if k in SEATS: var dx: float = 0.0 if k in ["arm", "arm_w"] else [-.42, .42].pick_random(); o.append({k = "sit", at = x * Vector3(dx, 0, -.10), rot = yaw, stand = x * Vector3(dx, 0, fr - .35), a = "sofa" if dx > 0.0 else ["sit", "read", "sofa"].pick_random(), secs = randf_range(24, 46)})
		elif k.begins_with("kitchen") or k.begins_with("k_"):
			for dx: float in ([-.19, .62] if m[0] == "*" else [0.0]): var c := x * Vector3(dx, 0, fr - .34); o.append({k = "kitchen", at = c, rot = yaw + PI, stand = c, a = ["use", "tea"][int(dx < 0)], secs = randf_range(10, 20)})
		elif m in ["shelf_bk", "bookcase", "record", "sideboard", "cabinet_g"]: var c := x * Vector3(0, 0, fr - .42); o.append({k = "browse", at = c, rot = yaw + PI, stand = c, a = "browse", secs = randf_range(7, 14)})
		elif m in ["basin", "vanity"]: var c := x * Vector3(0, 0, fr - .30); o.append({k = "wash", at = c, rot = yaw + PI, stand = c, a = "use", secs = randf_range(8, 13)})
		elif m.begins_with("bed_"): for dx: float in ([0.0] if m == "bed_s" else [-.36, .36]): o.append({k = "bed", at = x * Vector3(dx, Quilt.top(k) - .04, (bx[3] + bx[4]) * .5 + .02), rot = yaw, stand = x * Vector3(bx[1] + .35, 0, 0), a = "sleep", secs = 1e9})
	for q in P.win:
		var s := I._side_of(q[0], q[1]); var c: Vector3 = s.at + s.n * .62; c.y = 0.0
		if absf(s.n.z) > .5: c.x = q[3]
		else: c.z = q[3]
		if P.can_stand(Vector2(c.x, c.z)): o.append({k = "window", at = c, rot = atan2(s.n.x, s.n.z), stand = c, a = ["idle", "phone", "tea"].pick_random(), secs = randf_range(7, 13)})
	var R: Dictionary = P.rooms.pick_random(); var mid := _cell((R.r as Rect2).get_center()); if mid.x >= 0: var v := _pt(mid); o.append({k = "room", at = Vector3(v.x, 0, v.y), rot = randf() * TAU, stand = Vector3(v.x, 0, v.y), a = "phone", secs = randf_range(8, 14)})
	var out := []
	for j in o: # only what can really be walked up to
		var c := _cell(Vector2(j.stand.x, j.stand.z)); if c.x < 0: continue
		var v := _pt(c); if v.distance_to(Vector2(j.stand.x, j.stand.z)) > .75: continue
		if j.k in ["sit", "bed"]: j.stand = Vector3(v.x, 0, v.y)
		else: j.stand = Vector3(v.x, 0, v.y); j.at = j.stand
		out.append(j)
	out.shuffle(); return out
## Already in the middle of something when he gets there
func settle(o: One, what: String) -> void:
	var taken := folk.filter(func(q): return q != o and not q.jobs.is_empty()).map(func(q): return q.jobs[q.job].at); var pp := w.player.global_position - World.IN; var pick := -1
	for i in o.jobs.size():
		var j: Dictionary = o.jobs[i]; if taken.any(func(q): return q.distance_to(j.at) < .5): continue
		if what in ["bed", "kitchen"]:
			if j.k == what: pick = i; break
		elif j.k != "bed" and j.at.distance_to(pp) > 2.4 and (pick < 0 or j.k == "sit" and what == ""): pick = i
	if pick < 0: for i in o.jobs.size(): if o.jobs[i].k != "bed" and o.jobs[i].at.distance_to(pp) > 1.8: pick = i; break
	if pick < 0: o.h.position = I.spawn; go(o, "day"); return
	o.job = pick; o.there = true; o.t = o.jobs[pick].secs * randf_range(.4, 1.0); _pose(o); o.st = "sleep" if o.jobs[pick].k == "bed" else "day"
func _pose(o: One) -> void:
	var j: Dictionary = o.jobs[o.job]
	if j.k == "bed" and w.inside.quilt(j.at): var Q: Quilt = w.inside.quilt(j.at); Q.set_to(.80); Bedding.sleeper(Q.item, (Q.transform.affine_inverse() * (j.at as Vector3)).x, true)
	o.h.position = j.at; o.h.rotation.y = j.rot; o.h.play(j.a); o.h.hold("phone" if j.a == "phone" else ("mug" if j.a == "tea" else ""))
func go(o: One, st: String) -> void:
	o.st = st; o.t = 0.0; o.h.hold("")
	match st:
		"day":
			o.there = false; o.path = PackedVector2Array(); if o.jobs.is_empty(): return
			for i in 8: o.job = (o.job + 1 + randi() % 3) % o.jobs.size(); if o.jobs[o.job].k != "bed" and not folk.any(func(q): return q != o and not q.jobs.is_empty() and q.jobs[q.job].at.distance_to(o.jobs[o.job].at) < .5): break
			o.path = way(o.up if o.rise > 0.0 else o.h.position, o.jobs[o.job].stand)
		"hear": _stand(o); o.h.play("idle"); w.bark(o.h, HM.pick_random(), 1.6)
		"go": o.path = way(o.up if o.rise > 0.0 else o.h.position, o.last)
		"look": o.h.play("idle"); o.from = o.h.rotation.y
		"shout": _stand(o); o.h.express("shock"); o.h.play("idle"); Au.play("horn", 1.6, -12)
		"call": o.h.hold("phone"); o.h.play("call")
		"beat": o.h.play("handsup"); o.h.express("shock")
func _stand(o: One) -> void: # up off the sofa, or out of bed
	if o.sit and o.sit.is_valid(): o.sit.kill()
	if o.there and not o.jobs.is_empty() and o.jobs[o.job].k in ["sit", "bed"]: o.rise = .42; o.up = o.jobs[o.job].stand
	if o.h.position.y > .01 or (o.there and not o.jobs.is_empty() and o.jobs[o.job].k in ["sit", "bed"]): var s: Vector3 = o.jobs[o.job].stand; o.h.create_tween().tween_property(o.h, "position", Vector3(s.x, 0, s.z), .34).set_trans(Tween.TRANS_SINE)
	if o.there and not o.jobs.is_empty() and o.jobs[o.job].k == "bed" and w.inside.quilt(o.jobs[o.job].at): var Q2: Quilt = w.inside.quilt(o.jobs[o.job].at); Q2.set_to(.12); Bedding.sleeper(Q2.item, 0.0, false)
	o.there = false

## Something was heard at p. r: how far it carries; walls take a third of that away.
func noise(p: Vector3, r: float) -> void:
	r *= (1.0 - minf(.45, G.lvl("stealth") * .006)) * Feats.with("ghost", .8) * Perk.w("bg_soft", .88) * Perk.fx("quiet") * Perk.w("sh_feet", .88); var rm = I.room_at(p)
	for o in folk:
		var d: float = o.h.position.distance_to(p); var c := r * (1.0 if I.room_at(o.h.position) == rm else .68); if d > c or o.trusts: continue
		if o.st == "sleep":
			o.wake += (.5 if d < c * .5 else .3); o.last = p
			if o.wake >= 1.0: go(o, "hear")
		elif o.st in ["day", "look"]: o.last = p; go(o, "hear")
		elif o.st == "go" and o.last.distance_to(p) > 1.2: o.last = p; o.path = way(o.up if o.rise > 0.0 else o.h.position, p)
func touch() -> void: touch_t = 1.4 # hands on something that isn't his
## Home from work, or from the pub
func arrive() -> void:
	var p: Dictionary = w.acts.doors.who(b); var o := add(p.look, Doors.FOLK[p.k].nerve); o.h.position = Vector3(0, 0, I.size.y * .5 - .8); o.h.rotation.y = 0.0; o.there = false; Au.play("door"); go(o, "day"); UI.toast("The front door. Somebody's home.", UI.CORAL)
func caller(pp: Vector3) -> One: ## somebody within reach who is about to ring, or ringing
	for o in folk: if o.st in ["shout", "call"] and (o.h.position + World.IN).distance_to(pp) < 1.7: return o
	return null
func snatch(o: One) -> void:
	var pl := w.player; var to: Vector3 = o.h.global_position - pl.global_position; pl.rotation.y = atan2(-to.x, -to.z); pl.h.play("pick", 1.4, true); pl.busy = .5; await get_tree().create_timer(.3).timeout
	if not is_instance_valid(o.h) or not o.st in ["shout", "call"]: return
	if randf() < .5 + G.lvl("brawling") * .008 + (.35 if G.s.weapon != "" else 0.0) - o.nerve * .25: go(o, "beat"); o.mark.visible = false; G.s.loot.phone = G.s.loot.get("phone", 0) + 1; Au.play("cloth"); G.add_xp("holdups", 40); UI.toast("You've got the phone. They'll find another one soon enough.", UI.ACID)
	else: Au.play("hit"); pl.hurt(7, o.h.global_position); G.add_xp("brawling", 12); UI.toast("They hang on to it, and then hit you with it.", UI.CORAL)

func sees(o: One, p: Vector3, low: bool) -> bool:
	if o.st in ["sleep", "beat"]: return false
	var a := o.h.position; var d := Vector2(p.x - a.x, p.z - a.z); var L := d.length(); if L > FAR or L < .01: return L < .01
	var f := -o.h.basis.z; if L > .7 and (f.x * d.x + f.z * d.y) / L < cos(HALF): return false
	if L < 1.5 and not low: return not w.wall_between(World.IN + Vector3(a.x, 2.3, a.z), World.IN + Vector3(p.x, 2.3, p.z)) # at arm's length only a real wall hides somebody standing up
	return not _cut(a, p, low)
func _cut(a: Vector3, z: Vector3, low: bool) -> bool: var y := .64 if low else 1.30; return w.wall_between(World.IN + Vector3(a.x, y, a.z), World.IN + Vector3(z.x, y, z.z))
func most() -> float:
	var m := 0.0
	for o in folk: if not o.st in ["shout", "call", "beat"]: m = maxf(m, o.sus)
	return m
func tick(dt: float) -> void:
	var pl := w.player; var p := pl.global_position - World.IN; var low := pl.sneaking; var v := Vector2(pl.velocity.x, pl.velocity.z).length(); step_t -= dt; touch_t -= dt
	if v > .5 and step_t <= 0.0: step_t = .42; noise(p, (0.0 if v < 1.55 else 4.6) if low else 5.4)
	for o in folk: _one(o, dt, p, low)
func _one(o: One, dt: float, p: Vector3, low: bool) -> void:
	o.t += dt; o.rise -= dt; o.mark.position = o.h.position + Vector3(0, 2.05 if o.st != "sleep" else .9, 0); var got := sees(o, p, low)
	if got and o.st in ["day", "hear", "go", "look"]:
		o.last = p; if not o.trusts or touch_t > 0.0: o.sus += dt * lerpf(2.8, .8, o.h.position.distance_to(p) / FAR) * (.72 if low else 1.15) * (1.0 - minf(.4, G.lvl("stealth") * .005)) * Perk.w("sh_shadow", .88)
		if o.sus >= 1.0: _spotted(o); return
		if o.sus > .42 and o.st == "day" and not o.trusts: go(o, "hear")
	else: o.sus = maxf(0.0, o.sus - dt * .26); o.wake = maxf(0.0, o.wake - dt * .10)
	o.mark.visible = o.st in ["hear", "go", "look", "shout", "call", "sleep"]; o.mark.text = {shout = "!", call = "999", sleep = "Zz"}.get(o.st, "?"); o.mark.modulate = UI.CORAL if o.st in ["shout", "call"] else (UI.PAPER if o.st == "sleep" else UI.ACID); o.mark.scale = Vector3.ONE * (.6 if o.st in ["sleep", "call"] else 1.0)
	match o.st:
		"day":
			if o.there:
				if o.t > o.jobs[o.job].secs: _stand(o); go(o, "day")
			elif _follow(o, dt, 1.15):
				if o.jobs.is_empty(): return
				o.there = true; o.t = 0.0; var j: Dictionary = o.jobs[o.job]
				if j.k == "sit":
					if not j.has("q"): j.q = Seat.find(Seat.near(w.inside, Transform3D(Basis(Vector3.UP, j.rot), j.at), 1.3), Seat.joint(o.h, "sofa" if j.a == "sofa" else "sit").z); if not j.q.is_empty(): j.at += Basis(Vector3.UP, j.rot) * (Seat.solve(o.h, "sofa" if j.a == "sofa" else "sit", j.q).by as Vector3)
					Seat.perch(o.h, j.q)
					o.h.play("idle"); var tw := o.h.create_tween().set_parallel(); o.h.rotation.y = wrapf(o.h.rotation.y, j.rot - PI, j.rot + PI); tw.tween_property(o.h, "rotation:y", j.rot, .3); o.sit = tw; tw.tween_property(o.h, "position", j.at, .5).set_delay(.2); tw.chain().tween_callback(func(): if o.there and o.st == "day": _pose(o))
				else: _pose(o)
		"hear":
			_face(o, o.last, dt); if o.t > 1.3: go(o, "go")
		"go": if _follow(o, dt, 1.45) or (o.h.position.distance_to(o.last) < .8): go(o, "look")
		"look":
			o.h.rotation.y = o.from + sin(o.t * 1.5) * 1.25
			if o.t > 4.6: w.bark(o.h, NOTHING.pick_random(), 1.8); o.wake = 0.0; go(o, "day")
		"shout":
			_face(o, p, dt); if o.t > 1.1: go(o, "call" if not called else "beat"); called = true
		"call":
			_face(o, p, dt); if o.t > 4.6 and not w.burgle.get("rung", false): w.burgle.rung = true; w.burgle.over = 0.0; UI.toast("They've got through to the police. Get out.", UI.CORAL); Au.play("alarm"); G.commit("Burglary", 3.5)
	_fan(o, low)
func _spotted(o: One) -> void:
	seen = true; w.burgle.seen = true; go(o, "shout"); w.bark(o.h, "What are you doing with that?!" if o.trusts else SPOTTED.pick_random(), 2.0); w.kick(.12)
	UI.pad.tip("They've seen you and they're going for the phone. Take it off them, or get out.", 4.5)
	for q in folk: if q != o and q.st in ["sleep", "day"]: q.last = w.player.global_position - World.IN; go(q, "hear")
func _face(o: One, p: Vector3, dt: float) -> void: var d := p - o.h.position; if Vector2(d.x, d.z).length() > .1: o.h.rotation.y = lerp_angle(o.h.rotation.y, atan2(-d.x, -d.z), 1.0 - exp(-dt * 7.0))
func _follow(o: One, dt: float, sp: float) -> bool: # true once there
	if o.rise > 0.0: o.h.play("idle"); return false
	if o.path.is_empty(): o.h.play("idle"); return true
	var a := Vector2(o.h.position.x, o.h.position.z); var d := o.path[0] - a; var L := d.length(); if L < .09: o.path.remove_at(0); return false
	var y := atan2(-d.x, -d.y); var off := absf(angle_difference(o.h.rotation.y, y)); o.h.rotation.y = lerp_angle(o.h.rotation.y, y, 1.0 - exp(-dt * 8.0)); var s := sp * clampf(1.25 - off, .15, 1.0); a += d / L * minf(L, s * dt); o.h.position = Vector3(a.x, 0, a.y); o.h.go(maxf(s, .5)); return false
func _fan(o: One, low: bool) -> void:
	o.im.clear_surfaces(); if o.st in ["sleep", "beat", "shout", "call"]: return
	var a := o.h.position; var y0 := o.h.rotation.y; var hot: float = clampf(o.sus * 1.5, 0.0, 1.0) if o.st == "day" else maxf(.45, clampf(o.sus * 1.5, 0.0, 1.0)); var c := Color("35c8ff").lerp(Color("ffc23a"), minf(1.0, hot * 2.0)).lerp(Color("ff4a3d"), maxf(0.0, hot * 2.0 - 1.0)); var y := .64 if low else 1.30; var rim := []
	for i in RAYS + 1:
		var an := y0 - HALF + 2.0 * HALF * i / RAYS; var d := Vector3(-sin(an), 0, -cos(an)); var from := World.IN + Vector3(a.x, y, a.z); var hit := w.ray(from, from + d * FAR); var L: float = FAR if hit.is_empty() else maxf(.1, from.distance_to(hit.position) - .02); rim.append([Vector3(a.x, .035, a.z) + d * L, L / FAR])
	o.im.surface_begin(Mesh.PRIMITIVE_TRIANGLES, fmat); var k := .55 if o.trusts else 1.0
	for i in RAYS:
		o.im.surface_set_color(Color(c, .50 * k)); o.im.surface_add_vertex(Vector3(a.x, .035, a.z))
		for q in [rim[i], rim[i + 1]]: o.im.surface_set_color(Color(c, (.50 - .36 * q[1]) * k)); o.im.surface_add_vertex(q[0])
	o.im.surface_end()
