class_name Throng
extends Node3D
## The rest of the town. Well over a thousand people out walking, each on their own pavement at their own pace, wherever the player happens to be.
## Where somebody is depends only on the clock, so nobody far away costs anything. The ones in sight are drawn from a handful of body shapes
## in one go each; anybody the player gets close to is handed over to a real person (Ped), and handed back once left behind.
const SHAPES := 8; const FRAMES := 12; const REACH := 165.0; const TAKE := 36.0; const GIVE := 50.0
class One:
	var loop: Town.Walk; var s0 := 0.0; var v := 1.3; var side := 0.0; var who := 0; var shape := 0; var phase := 0.0; var stand := 0; var ped: Ped; var rank := 0.0
	var slot := -1; var pos := Vector3.ZERO; var vel := Vector3.ZERO; var yaw := 0.0; var mate: One; var f := 0.0; var to := 0.0 # f: 0 there, 1 faded away
var w: World; var folk := {} # pavement -> everybody on it
var total := 0; var near: Array[One] = []; var mm := []; var buf := []; var free := []; var rows := 0; var shapes := [] # [sex of each shape]
var clock := 0.0; var _t := 0.0; var _i := 0; var _rows := [] # looks row -> ped number
var shown := 0; var full := 0; var hands := 0
const MOST := [9, 15, 22] # how many real people the crowd is given at once. Past that only whoever is right beside him
const CAP := [110, 200, 300]
func setup(w_: World) -> void:
	w = w_; var r := RandomNumberGenerator.new(); r.seed = 4107; var mat := Mats.shader("throng"); rows = w.peds.size(); var im := Image.create(12, maxi(1, rows), false, Image.FORMAT_RGBA8)
	for i in rows:
		var p := People.palette(w.peds[i].look); for k in 12: im.set_pixel(k, i, p[k])
	var tx := ImageTexture.create_from_image(im); var per: int = ceili(CAP[int(G.settings.quality)] / float(SHAPES) * 1.5)
	for i in SHAPES:
		var l: Dictionary = {}
		for q in 60: # plain shapes: nothing that only one person in town would wear
			l = Look.random(r); if int(l.get("sex", 0)) == i % 2 and int(l.hat) in [0, 1] and not l.get("old", false): break
		var h := Human.make(l, 1); add_child(h); var b := _bake(h, l); h.queue_free(); shapes.append(i % 2)
		var m := ShaderMaterial.new(); m.shader = mat; m.set_shader_parameter("vat", b[1]); m.set_shader_parameter("looks", tx); m.set_shader_parameter("frames", FRAMES); m.set_shader_parameter("poses", FRAMES + 2)
		var M := MultiMesh.new(); M.transform_format = MultiMesh.TRANSFORM_3D; M.use_custom_data = true; M.mesh = b[0]; M.instance_count = per; var mi := MultiMeshInstance3D.new(); mi.multimesh = M; mi.material_override = m; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.custom_aabb = AABB(Vector3(-5000, -60, -5000), Vector3(10000, 200, 10000)); add_child(mi); mm.append(M)
		var z := PackedFloat32Array(); z.resize(per * 16); z.fill(0.0); buf.append(z); M.buffer = z; var f := range(per); f.reverse(); free.append(f)
	_people(r)
## One body in every pose of a stride, and two of standing about
func _bake(h: Human, l: Dictionary) -> Array:
	var n := People.names(l); var V := PackedVector3Array(); var B := PackedInt32Array(); var W := PackedFloat32Array(); var I := PackedInt32Array(); var S := PackedVector2Array(); var want := ["skin" + n.s, "head" + n.s, n.top, n.legs, n.shoes]
	if l.hair > 0: want.append("hair%d%s" % [l.hair, "h" if l.hat in [1, 2, 3, 4, 7] else ""])
	if l.hat > 0: want.append("hat%d%s" % [l.hat, n.s])
	for nm: String in want:
		var p := People.part(nm + "2"); if p.is_empty(): continue
		var o := V.size(); var J: PackedInt32Array = p.I.duplicate(); for i in J.size(): J[i] += o
		I.append_array(J); V.append_array(People._morph(p, l)); B.append_array(p.B); W.append_array(p.W); var C = p.get("C")
		for i in p.V.size(): S.append(Vector2(9.0 if nm.begins_with("head") or nm.begins_with("skin") else (10.0 if nm.begins_with("hair") else clampf(roundf(C[i].r * 255.0), 0.0, 11.0) if C != null else 0.0), 0))
	var nv := V.size(); var per := B.size() / nv; var all := FRAMES + 2; var im := Image.create(nv, all * 2, false, Image.FORMAT_RGBF); var sk := h.mi.skin; var walk := "walk_f" if int(l.sex) == 1 else "walk"; var X: Array[Transform3D] = []
	h.ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL; h.ap.playback_default_blend_time = 0.0
	for f in all:
		h.ap.stop(); h.ap.play(walk if f < FRAMES else ["idle", "talk"][f - FRAMES], 0.0); h.ap.seek(float(f) / FRAMES * h.ap.get_animation(walk).length if f < FRAMES else .4, true); X.clear()
		for b in sk.get_bind_count(): var bi := sk.get_bind_bone(b); X.append(h.skel.get_bone_global_pose(bi if bi >= 0 else h.skel.find_bone(sk.get_bind_name(b))) * sk.get_bind_pose(b))
		var P := PackedVector3Array(); P.resize(nv); var N := PackedVector3Array(); N.resize(nv)
		for i in nv:
			var q := Vector3.ZERO; for k in per: var wt := W[i * per + k]; if wt > .001: q += (X[B[i * per + k]] * V[i]) * wt
			P[i] = q; im.set_pixel(i, f, Color(q.x, q.y, q.z))
		for i in range(0, I.size(), 3): var a := P[I[i]]; var c := (P[I[i + 2]] - a).cross(P[I[i + 1]] - a); N[I[i]] += c; N[I[i + 1]] += c; N[I[i + 2]] += c
		for i in nv: var u := N[i].normalized(); im.set_pixel(i, f + all, Color(u.x, u.y, u.z))
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = V; a[Mesh.ARRAY_TEX_UV] = S; a[Mesh.ARRAY_INDEX] = I; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return [m, ImageTexture.create_from_image(im)]
func _people(r: RandomNumberGenerator) -> void:
	folk.clear(); total = 0; var k: float = [.55, .8, 1.0][int(G.settings.quality)]
	for b: Town.Walk in w.town.blocks:
		if b.total < 20.0: continue
		var l: Array[One] = []; var n := clampi(roundi(b.total / 7.5 * (.55 + .45 * minf(b.busy, 5.0)) * k), 2, 420)
		for i in n:
			var q := One.new(); q.loop = b; q.s0 = r.randf() * b.total; q.v = r.randf_range(1.1, 1.6) * (1.0 if r.randf() < .5 else -1.0); q.side = r.randf_range(-b.room, b.room); q.who = r.randi() % rows; q.phase = r.randf(); q.rank = r.randf(); q.shape = _shape(q.who, r)
			if i > 0 and r.randf() < .28 and l[-1].mate == null: var o: One = l[-1]; q.mate = o; q.s0 = o.s0 + .1; q.v = o.v; o.side = -.36; q.side = .36; q.stand = o.stand; q.rank = o.rank
			elif r.randf() < .10: q.stand = 1 + r.randi() % 2
			if q.stand > 0: q.v = 0.0
			l.append(q)
		folk[b] = l; total += n
func _shape(who: int, r: RandomNumberGenerator) -> int: var sx := int(w.peds[who].look.get("sex", 0)); return (r.randi() % (SHAPES / 2)) * 2 + sx
func share() -> float: return Bustle.now(w.dn.rainy) * Pace.busy() / Pace.BUSY[int(G.settings.quality)]
func out_now() -> int: return roundi(total * minf(1.0, share())) ## how many are about at this hour, near or far
func _at(q: One) -> void:
	var s := q.s0 + q.v * clock; var a := q.loop.at(s, q.side); var b := q.loop.at(s + (signf(q.v) if q.v != 0.0 else 1.0) * .9, q.side); var d := b - a; q.pos = a; q.vel = d / .9 * absf(q.v) if q.v != 0.0 else Vector3.ZERO
	q.yaw = atan2(-d.x, -d.z) if q.v != 0.0 else (q.phase * TAU if q.mate == null else atan2(-(q.mate.pos - a).x, -(q.mate.pos - a).z))
func _write(q: One, on: bool) -> void:
	var B: PackedFloat32Array = buf[q.shape]; var o := q.slot * 16
	if not on: for i in 12: B[o + i] = 0.0
	else:
		var c := cos(q.yaw); var s := sin(q.yaw); B[o] = c; B[o + 1] = 0.0; B[o + 2] = s; B[o + 3] = q.pos.x; B[o + 4] = 0.0; B[o + 5] = 1.0; B[o + 6] = 0.0; B[o + 7] = q.pos.y; B[o + 8] = -s; B[o + 9] = 0.0; B[o + 10] = c; B[o + 11] = q.pos.z
		B[o + 12] = q.phase; B[o + 13] = q.who; B[o + 14] = absf(q.v) / (1.47 if shapes[q.shape] == 0 else 1.36); B[o + 15] = q.stand + q.f * .4
	buf[q.shape] = B
func _drop(q: One) -> void:
	if q.slot >= 0: _write(q, false); free[q.shape].append(q.slot); q.slot = -1; q.f = 0.0; q.to = 0.0
func _gather(pp: Vector3) -> void: ## who is near enough to be seen
	var cap: int = CAP[int(G.settings.quality)]; var sh := share(); var l: Array[One] = []
	for b: Town.Walk in folk:
		if not b.near(pp, REACH): continue
		for q: One in folk[b]:
			if q.rank > sh and (q.slot < 0 or not w.on_screen(q.pos)): continue # at home by now, but nobody vanishes while you look at them
			var s := q.s0 + q.v * clock; var p := b.pts[mini(b.cum.bsearch(fposmod(s, b.total)), b.pts.size() - 1)]; if q.slot < 0 and q.ped == null: q.pos.x = p.x; q.pos.z = p.y # anybody already drawn is where they are: this is only near enough
			if Vector2(p.x - pp.x, p.y - pp.z).length_squared() < REACH * REACH: l.append(q)
	if l.size() > cap: l.sort_custom(func(a, b): return Vector2(a.pos.x - pp.x, a.pos.z - pp.z).length_squared() < Vector2(b.pos.x - pp.x, b.pos.z - pp.z).length_squared()); l = l.slice(0, cap)
	var keep := {}; for q in l: keep[q] = true
	for q in near:
		if keep.has(q) or q.ped: continue
		if q.slot >= 0 and w.on_screen(q.pos) and q.f < 1.0: q.to = 1.0; l.append(q); keep[q] = true
		else: _drop(q)
	for q in near: if q.ped and not keep.has(q): keep[q] = true; l.append(q)
	near = l
func tick(dt: float) -> void:
	if w.inside or not w.player.visible and w.player.car == null and not visible: visible = false; return
	visible = true; clock += dt; _t -= dt; var pp := w.player.global_position if w.player.car == null else w.player.car.global_position
	if _t <= 0.0: _t = .8; _gather(pp)
	# everybody glides on in a straight line between looks...
	var n := near.size(); shown = 0; var each := maxi(10, ceili(n / 12.0)); full = 0; hands = 0
	for i in n:
		var q := near[i]
		if q.ped:
			full += 1
			if q.slot >= 0: # the one drawn from far off thins out over the real one
				if q.f >= 1.0 or not is_instance_valid(q.ped): _drop(q)
				else: q.f = minf(1.0, q.f + dt * 3.0); q.pos = q.ped.global_position; q.yaw = q.ped.rotation.y; _write(q, true)
			continue
		if q.slot >= 0: shown += 1
		if q.slot >= 0 and q.f != q.to: q.f = move_toward(q.f, q.to, dt * 2.5); buf[q.shape][q.slot * 16 + 15] = q.stand + q.f * .4
		if q.slot >= 0 and q.v != 0.0: q.pos += q.vel * dt; var B: PackedFloat32Array = buf[q.shape]; var o := q.slot * 16; B[o + 3] = q.pos.x; B[o + 7] = q.pos.y; B[o + 11] = q.pos.z
	for e in mini(each, n): # ...and a few at a time are put back exactly where the clock says
		_i = (_i + 1) % n; var q := near[_i]
		if q.ped: _check(q, pp); continue
		_at(q); var d := q.pos.distance_to(pp)
		if q.to > 0.0:
			if q.f >= 1.0: _drop(q)
			else: _write(q, true)
			continue
		if d > TAKE and d < 90.0 and not _idle(w.peds[q.who]) and not w.on_screen(q.pos): _claim(q)
		if d < (TAKE if full < MOST[int(G.settings.quality)] else 9.0) and hands < 2 and (d < 11.0 or _idle(w.peds[q.who]) or not w.on_screen(q.pos)) and _hand(q, d): hands += 1; full += 1; continue
		if d < 2.2 or (d < 8.0 and q.slot >= 0 and (clock < 2.5 or not w.on_screen(q.pos))): _drop(q); continue
		if d < 8.0: # nobody free to be them: gone before he can see they are only a sketch
			if q.slot >= 0: q.to = 1.0
			continue
		if q.slot < 0:
			if d < 30.0 and w.on_screen(q.pos) and _t < .59 and clock > 2.0: continue
			if free[q.shape].is_empty(): continue
			q.slot = free[q.shape].pop_back(); q.f = 1.0 if clock > 2.0 and w.on_screen(q.pos) else 0.0; q.to = 0.0
		_write(q, true)
	for i in SHAPES: mm[i].buffer = buf[i]
## Somebody close: a real person takes over from here
func _hand(q: One, d: float) -> bool:
	if q.v == 0.0 and d > 26.0: return false
	var p := _spare(q); if p == null: return false
	var sp := w.get_world_3d().direct_space_state; var s := fposmod(q.s0 + q.v * clock, q.loop.total); var m := q.loop.lanes(s, sp); if m == 0: return false
	var mate: Ped = q.mate.ped if q.mate else null
	p.reset(); p.on_loop(q.loop, s); p.sgn = signf(q.v) if q.v != 0.0 else 1.0; p.side = q.side; var ln := Town.Walk.pick(m, q.side); p.lane = ln if ln != INF else p.lane; p.global_position = q.loop.at(s, p.lane); p.rotation.y = q.yaw; p.visible = true
	if q.v != 0.0: p.pace = absf(q.v)
	if mate and mate.loop == p.loop: p.pace = mate.pace; p.sgn = mate.sgn
	p.set_meta("one", q); q.ped = p; q.to = 1.0; if d < 3.0 or not w.on_screen(q.pos): _drop(q)
	return true
func _claim(q: One) -> void: ## somebody else is being the person he was drawn as. While nobody's looking, be someone who's free
	for k in 6: var i := randi() % rows; var p: Ped = w.peds[i]; if _idle(p) and int(p.look.get("sex", 0)) == q.shape % 2: q.who = i; return
func _spare(q: One) -> Ped:
	var other: Ped = null; var a: Ped = w.peds[q.who]
	if _idle(a): return a
	for i in rows: var p: Ped = w.peds[i]; if int(p.look.get("sex", 0)) == q.shape % 2 and _idle(p): other = p; if p.look.get("old", false) == a.look.get("old", false): break
	if other: q.who = w.peds.find(other)
	return other
func _idle(p: Ped) -> bool: return p.state == "off" and not p.resident and not p.has_meta("one") and not p.together
func _check(q: One, pp: Vector3) -> void:
	var p := q.ped
	if not is_instance_valid(p) or p.get_meta("one", null) != q: q.ped = null; return
	if p.state == "off": p.remove_meta("one"); q.ped = null; return
	if p.global_position.distance_to(pp) < GIVE or p.state != "walk" or p.together or p.dog: return
	p.remove_meta("one"); q.ped = null; q.loop = q.loop
	if p.loop == q.loop: q.v = absf(q.v) * p.sgn; q.s0 = p.along - q.v * clock; q.side = p.lane
	_at(q); p.global_position = Vector3(0, -500, 0); p.state = "off"; p.visible = false
	q.f = 0.0; q.to = 0.0; if q.slot < 0 and not free[q.shape].is_empty(): q.slot = free[q.shape].pop_back()
	if q.slot >= 0: _write(q, true)
func fresh() -> void: ## after a cut: everybody where they ought to be, straight away
	for q in near: if q.ped: if is_instance_valid(q.ped): q.ped.remove_meta("one"); q.ped = null
	for p in w.peds: if p.has_meta("one"): p.remove_meta("one")
	for q in near: _drop(q)
	near = []; clock += 30.0; _t = 0.0
	var pp := w.player.global_position; _gather(pp)
	for q in near: _at(q); if q.slot < 0 and q.pos.distance_to(pp) > 6.0 and not free[q.shape].is_empty(): q.slot = free[q.shape].pop_back(); _write(q, true)
