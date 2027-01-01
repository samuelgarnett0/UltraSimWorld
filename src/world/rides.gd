class_name Rides
extends Node3D
## Aethel's own two wheels: a bicycle or an electric scooter. Stands where he left it; tap to get on, tap to get off.
const KIND := {wreck = ["Old bike", 4.3, 6.8, 0.0], bike = ["Bicycle", 6.8, 12.0, 6500.0], bike2 = ["Racing bike", 8.2, 15.5, 5200.0], scoot = ["Electric scooter", 7.4, 7.4, 7000.0]} # name, cruising speed, flat out (metres a second), how far between services
var w: World; var kind := ""; var body: Node3D; var on := false; var whl := []; var crank: Node3D; var roll := 0.0; var turn_ := 0.0; var on_t := 0.0; var turn_was := 0.0; var sway := 0.0; var lean := 0.0; var bar: Node3D; var pivot := Vector3.ZERO; var axis := Vector3.UP; var wheel := 0.0; var slip := 0.0; var hand := 0.0 # wheel: how far the bars are turned. hand: what he is asking for, eased
static func _m(c: String, met := false) -> StandardMaterial3D: var m := StandardMaterial3D.new(); m.albedo_color = Color(c); m.roughness = .55; m.metallic = .25 if met else 0.0; m.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON; m.specular_mode = BaseMaterial3D.SPECULAR_TOON; return m
static func _tube(p: Node3D, a: Vector3, b: Vector3, r: float, m: Material) -> void:
	var c := CylinderMesh.new(); c.top_radius = r; c.bottom_radius = r; c.height = a.distance_to(b); c.radial_segments = 8; c.rings = 1; var i := MeshInstance3D.new(); i.mesh = c; i.material_override = m; p.add_child(i); i.position = (a + b) * .5; var d := (b - a).normalized(); i.quaternion = Quaternion(Vector3.UP, d) if absf(d.y) < .999 else Quaternion.IDENTITY
static func _wheel(p: Node3D, at: Vector3, r: float, th: float, spokes: bool) -> Node3D:
	var n := Node3D.new(); p.add_child(n); n.position = at; var t := TorusMesh.new(); t.outer_radius = r; t.inner_radius = r - th; t.rings = 28; t.ring_segments = 8; var i := MeshInstance3D.new(); i.mesh = t; i.rotation.z = PI * .5; i.material_override = _m("1d2028"); n.add_child(i)
	if spokes: for k in 7: var a := TAU * k / 14.0; _tube(n, Vector3(0, cos(a), sin(a)) * (r - th), -Vector3(0, cos(a), sin(a)) * (r - th), .0022, _m("c3cad4", true))
	else: var c := CylinderMesh.new(); c.top_radius = r - th; c.bottom_radius = r - th; c.height = .03; var j := MeshInstance3D.new(); j.mesh = c; j.rotation.z = PI * .5; j.material_override = _m("8a919c", true); n.add_child(j)
	return n
var paint := "" # its colour, if not the usual one
func make(k: String, col := "") -> void:
	paint = col
	kind = k; if body: body.queue_free()
	body = Node3D.new(); add_child(body); whl = []; crank = null; pivot = Vector3(0, .60, -.445) if k == "scoot" else Vector3(0, .84, -.36); axis = Vector3(0, .96, .12).normalized() if k == "scoot" else Vector3(0, .24, .05).normalized()
	bar = Node3D.new(); bar.position = pivot; body.add_child(bar); var fr := Node3D.new(); fr.position = -pivot; bar.add_child(fr) # everything that turns with the handlebars
	var dark := _m("23262e"); var met := _m("aeb6c2", true)
	if k == "scoot":
		var f := _m("2b3038"); var ac := _m(col if col != "" else "35b6c4"); whl = [_wheel(fr, Vector3(0, .115, -.50), .115, .035, false), _wheel(body, Vector3(0, .115, .46), .115, .035, false)]; var dk := BoxMesh.new(); dk.size = Vector3(.17, .05, .74); var i := MeshInstance3D.new(); i.mesh = dk; i.position = Vector3(0, .155, .02); i.material_override = f; body.add_child(i)
		var gp := BoxMesh.new(); gp.size = Vector3(.14, .008, .62); var j := MeshInstance3D.new(); j.mesh = gp; j.position = Vector3(0, .185, .04); j.material_override = dark; body.add_child(j); _tube(body, Vector3(0, .16, -.34), Vector3(0, .20, -.46), .028, f); _tube(fr, Vector3(0, .12, -.50), Vector3(0, 1.08, -.38), .021, ac); _tube(fr, Vector3(-.24, 1.08, -.38), Vector3(.24, 1.08, -.38), .014, f)
		for s: float in [-1.0, 1.0]: _tube(fr, Vector3(s * .15, 1.08, -.38), Vector3(s * .25, 1.08, -.38), .019, dark)
	else:
		var old := k == "wreck"; var race := k == "bike2"; var f := _m(col if col != "" else {"bike": "2f7f9a", "bike2": "d8dde4"}.get(k, "7c6a4e")); var rust := _m("8a4b2c"); var r := .335; var bb := Vector3(0, .29, .06); var st := Vector3(0, .82, .22); var hd := Vector3(0, .84, -.36); var g2 := rust if old else met
		whl = [_wheel(fr, Vector3(0, r, -.52), r, .022 if race else .034, true), _wheel(body, Vector3(0, r, .50), r, .022 if race else .034, true)]
		for q in whl: for s: float in [-1.0, 1.0]: _tube(q, Vector3(s * .03, 0, 0), Vector3(s * .05, 0, 0), .014, g2)
		for e in [[bb, st, .017], [st, hd, .016], [bb, hd + Vector3(0, -.10, -.015), .021], [st, Vector3(.05, r, .50), .009], [st, Vector3(-.05, r, .50), .009], [bb, Vector3(.05, r, .50), .011], [bb, Vector3(-.05, r, .50), .011], [hd + Vector3(0, -.14, -.02), hd + Vector3(0, .10, .03), .023]]: _tube(body, e[0], e[1], e[2], f)
		for x: float in [-1.0, 1.0]: _tube(fr, hd + Vector3(0, -.12, -.02), Vector3(x * .05, r, -.52), .013, f)
		_tube(body, st, st + Vector3(0, .09, .025), .013, g2); var sd := CapsuleMesh.new(); sd.radius = .055 if race else .075; sd.height = .27; var i := MeshInstance3D.new(); i.mesh = sd; i.rotation.x = PI * .5 + (.12 if old else 0.0); i.scale = Vector3(1.15, 1, .55); i.position = st + Vector3(0, .115, .02); i.material_override = _m("3a2d26") if old else dark; body.add_child(i)
		if old: _tube(body, st + Vector3(-.05, .150, .06), st + Vector3(.06, .148, .02), .018, _m("b9bcc0")) # tape over the split
		var top := hd + Vector3(0, .17, -.03); _tube(fr, hd + Vector3(0, .10, .03), top, .014, g2)
		if race: # drop bars
			_tube(fr, top + Vector3(-.20, 0, 0), top + Vector3(.20, 0, 0), .012, dark)
			for s: float in [-1.0, 1.0]: _tube(fr, top + Vector3(s * .20, 0, 0), top + Vector3(s * .21, -.01, -.10), .014, dark); _tube(fr, top + Vector3(s * .21, -.01, -.10), top + Vector3(s * .22, -.12, -.09), .014, dark); _tube(fr, top + Vector3(s * .22, -.12, -.09), top + Vector3(s * .22, -.14, .02), .014, dark)
		else:
			_tube(fr, top + Vector3(-.12, 0, 0), top + Vector3(.12, 0, 0), .012, g2)
			for s: float in [-1.0, 1.0]: _tube(fr, top + Vector3(s * .12, 0, 0), top + Vector3(s * .235, .03, .035), .012, g2); _tube(fr, top + Vector3(s * .235, .03, .035), top + Vector3(s * .345, .03, .085), .018, dark); _tube(fr, top + Vector3(s * .22, .015, .0), top + Vector3(s * .33, .01, .025), .006, g2)
		_tube(fr, top + Vector3(.10, 0, .02), hd + Vector3(.02, .02, -.02), .004, dark); _tube(fr, hd + Vector3(.02, .02, -.02), Vector3(.03, r + .34, -.45), .004, dark) # brake cable
		if not race: # mudguards. The old one has lost its front one, and the back one hangs off
			for w0 in ([1] if old else [0, 1]):
				var c: Vector3 = Vector3(0, r, -.52) if w0 == 0 else Vector3(0, r, .50); var pr := Vector3.INF
				for z in 9: var a := lerpf(-.35, 1.75, z / 8.0) if w0 == 1 else lerpf(-1.2, .75, z / 8.0); var q := c + Vector3(0, cos(a), sin(a)) * (r + .028 + (.03 * z / 8.0 if old else 0.0)); _tube(fr if w0 == 0 else body, pr if pr != Vector3.INF else q + Vector3(0, .001, 0), q, .021, rust if old else dark); pr = q
		_tube(body, Vector3(.045, .355, .06), Vector3(.045, r + .035, .50), .006, dark); _tube(body, Vector3(.045, .215 if not old else .17, .08), Vector3(.045, r - .035, .50), .006, dark) # chain
		var rf := _m("d23b32"); _tube(body, Vector3(-.028, .845, .262), Vector3(.028, .845, .262), .018, rf)
		if k == "bike": # wire basket and a lamp
			for y in 3: for e in [[Vector3(-.16, 0, 0), Vector3(.16, 0, 0)], [Vector3(-.16, 0, -.22), Vector3(.16, 0, -.22)], [Vector3(-.16, 0, 0), Vector3(-.16, 0, -.22)], [Vector3(.16, 0, 0), Vector3(.16, 0, -.22)]]: _tube(fr, top + e[0] + Vector3(0, -.22 + y * .09, -.05), top + e[1] + Vector3(0, -.22 + y * .09, -.05), .005, met)
			for x in 5: for z in [0.0, -.22]: _tube(fr, top + Vector3(-.16 + x * .08, -.22, z - .05), top + Vector3(-.16 + x * .08, -.04, z - .05), .004, met)
			for x in 4: _tube(fr, top + Vector3(-.12 + x * .08, -.22, -.05), top + Vector3(-.12 + x * .08, -.22, -.27), .004, met)
		crank = Node3D.new(); crank.position = bb; body.add_child(crank); var ch := CylinderMesh.new(); ch.top_radius = .085; ch.bottom_radius = .085; ch.height = .008; var g := MeshInstance3D.new(); g.mesh = ch; g.rotation.z = PI * .5; g.position.x = .06; g.material_override = g2; crank.add_child(g)
		for s: float in [-1.0, 1.0]: _tube(crank, Vector3(s * .07, 0, 0), Vector3(s * .075, s * .165, 0), .010, g2); _tube(crank, Vector3(s * .075, s * .165, 0), Vector3(s * .15, s * .165, 0), .016, dark)
func refresh() -> void: ## what he owns and where it was left
	var r: Dictionary = G.s.get("ride", {}); visible = not r.is_empty() and w.inside == null
	if r.is_empty(): return
	if kind != r.k or paint != r.get("col", ""): make(r.k, r.get("col", ""))
	if not on: global_position = Vector3(r.x, Town.height(r.x, r.z), r.z); rotation = Vector3(0, r.get("y", 0.0), .16)
func near(p: Vector3) -> bool: return not on and not (G.s.get("ride", {}) as Dictionary).is_empty() and w.inside == null and global_position.distance_to(p) < 1.9
static func give(k: String, p: Vector3) -> void: G.s.ride = {k = k, x = p.x, z = p.z, y = 0.0, m = 0.0}
static func has() -> bool: return G.s.ride.get("k", "") != "" and not G.s.ride.get("broke", false)
# ---- wear: the old one gives up after two trips to work and back. Decent ones last if somebody looks after them
var v := 0.0; var slope := 0.0; var stood := false; var bump := 0.0; var bump_v := 0.0; var squeak := 0.0; var told := 0
func lasts() -> float:
	if kind != "wreck": return KIND[kind][3]
	var a: Vector3 = w.town.places.flat.pos; var b: Vector3 = w.town.places.costless.pos; return (absf(a.x - b.x) + absf(a.z - b.z)) * 4.0 * 1.03
func cond() -> float: return clampf(1.0 - float(G.s.ride.get("m", 0.0)) / maxf(lasts(), 1.0), 0.0, 1.0) if not (G.s.ride as Dictionary).is_empty() and kind != "" else 1.0
func wear(m: float) -> void:
	G.s.ride.m = float(G.s.ride.get("m", 0.0)) + m * Perk.w("re_bike", .7) * Perk.fx("wear", "bike"); var c := cond(); var st := 0 if c > .5 else (1 if c > .25 else (2 if c > .02 else 3)); var was: int = G.s.ride.get("st", 0)
	if st == was: return
	G.s.ride.st = st; if st < was: return
	if kind == "wreck": UI.pad.tip(["", "The chain's slipping. This bike hasn't got long", "Something's grinding in the back wheel", ""][st], 6.0)
	else: UI.pad.tip(["", "The bike could do with a service soon", "It needs a service. Tyred & Emotional will do it", ""][st], 6.0)
	if st == 3 and (kind == "wreck" or randf() < .7): snap()
	elif st == 3: G.s.ride.m = lasts() * .9; G.s.ride.st = 2
func snap() -> void: ## that's that
	G.s.ride.broke = true; Au.play("spring", .7, 2); Au.play("crash", 1.9, -12); v = 0.0; w.player.h.flex.stagger(-w.player.global_basis.z, .4, .5); hop_off(); w.acts.run("broken", null)
func jolt(k: float) -> void: bump_v += k
## Speed and steering for one step. Returns how far he turned.
func push(dt: float, steer: float, go: bool, stop: bool, sprint: bool, tired: bool) -> float:
	var K: Array = KIND[kind]; var c := cond(); var top: float = K[2] if sprint else K[1]
	if kind != "scoot": top *= Perk.fx("bike")
	if tired: top *= .7
	if c < .25: top *= .82 if kind == "wreck" else .75
	var pull: float = {scoot = 2.8, bike2 = 3.2, bike = 2.6}.get(kind, 1.5) as float
	var g := -9.8 * slope if grounded_() and absf(slope) > .004 else 0.0 # the hill does its share, either way
	top /= 1.0 + maxf(slope, 0.0) * (5.0 if kind != "scoot" else 2.5)
	if g > 0.0: v = maxf(0.0, v + g * dt) # down it goes
	elif g < 0.0 and v > 0.0 and not (go and v < top): v = maxf(0.0, v + g * dt)
	if go and v < top: v = minf(top, v + pull * (2.3 if sprint else 1.0) * clampf(1.15 - v / maxf(top, .1), .12, 1.0) * dt)
	elif stop: v = maxf(0.0, v - (7.5 if kind != "wreck" else 4.2) * dt)
	else: v = maxf(0.0, v - (.20 + v * v * .012 + (.16 + v * .03 if kind == "wreck" else 0.0) + (v * .02 if kind == "scoot" else 0.0)) * dt)
	if v > .3 and grounded_(): wear(v * dt)
	squeak -= dt
	if kind == "wreck" and v > 1.0 and squeak < 0.0: squeak = 2.4 / v + randf() * .3; Au.play("wood", randf_range(2.2, 2.6), -20)
	var rad := 1.5 + v * v * .085; var rate := (v / rad) if v > .7 else (.9 if go or absf(steer) > .3 else 0.0); hand = lerpf(hand, steer * absf(steer), 1.0 - exp(-dt * (9.0 if absf(steer) > .05 else 13.0))); return -hand * rate * dt
func grounded_() -> bool: return w.player.grounded
func hop_on() -> void:
	G.s.last = {k = "bike"}; on = true; v = 0.0; slip = 0.0; w.aim.clear(); w.player.sneaking = false; w.player.global_position = Vector3(global_position.x, w.player.global_position.y, global_position.z); w.player.rotation.y = rotation.y; Au.play("clunk", 1.4, -6); w.player.h.flex.stop()
func hop_off() -> void:
	if not on: return
	on = false; wheel = 0.0; hand = 0.0; bar.basis = Basis.IDENTITY; w.player.h.flex.bars = Transform3D.IDENTITY; var p := w.player; var q := p.global_position; G.s.ride.x = q.x; G.s.ride.z = q.z; G.s.ride.y = p.rotation.y; refresh(); p.global_position += p.global_basis * Vector3(-.42, 0, .12); p.h.position = Vector3.ZERO; p.h.rotation = Vector3.ZERO; p.h.play("idle")
func ride(dt: float, sp: float, turn: float) -> void: ## follows him along
	var p := w.player; global_position = p.global_position; G.s.ride.x = snappedf(global_position.x, .01); G.s.ride.z = snappedf(global_position.z, .01); _steer(dt, sp, turn); rotation = Vector3(Hill.nose(p.global_position, -p.global_basis.z, .55), p.rotation.y, lean); p.h.rotation.x = rotation.x; roll += sp * dt / (.115 if kind == "scoot" else .335); for q in whl: q.rotation.x = -roll
	var pedalling: bool = UI.pad.held.has("gas") or UI.pad.held.has("run") or UI.pad.move.y < -.45; if pedalling: turn_ += sp * dt / .335 * .42
	if crank: crank.rotation.x = -(turn_ + PI)
	if kind == "wreck": whl[1].rotation.z = sin(roll) * .035; whl[0].rotation.z = sin(roll * .97 + 1.0) * .012 # not quite round any more
	p.h.rotation.z = lean; bump_v += (-bump * 160.0 - bump_v * 13.0) * minf(dt, .03); bump += bump_v * minf(dt, .03); body.position.y = bump * .02
	if kind == "scoot": p.h.position = Vector3(0, .185, .06).rotated(Vector3.BACK, lean); p.h.play("scootride")
	else: p.h.position = Vector3.ZERO; _pedal(dt)
## A gentle turn is all in the handlebars. Only a proper corner tips the bike over as well, and never by much.
func _steer(dt: float, sp: float, turn: float) -> void:
	var real := atan(sp * turn / 9.8); var want := signf(real) * minf(maxf(0.0, absf(real) - .13) * .62, .30); lean = lerpf(lean, want, 1.0 - exp(-dt * 5.0))
	var st := clampf(atan(1.05 * turn / maxf(sp, .9)) * 1.7, -.62, .62); wheel = lerpf(wheel, st, 1.0 - exp(-dt * 11.0)); bar.basis = Basis(axis, wheel); w.player.h.flex.bars = Transform3D(Basis(axis, wheel), pivot - Basis(axis, wheel) * pivot) if absf(wheel) > .004 else Transform3D.IDENTITY
func _pedal(dt: float) -> void: ## feet stay on the pedals, turning or not
	var h := w.player.h; var up: bool = kind != "bike2" and stood and v > 1.5
	sway = lerpf(sway, 1.0 if up else 0.0, 1.0 - exp(-dt * 6.0)); body.rotation.z = -.075 * sway * cos(turn_) # the bike rocks from side to side when he stands on the pedals
	var c := "cycle2" if kind == "bike2" else ("cycle3" if up else "cycle")
	if h.cur == "mount": h.cur = c; h.ap.play(h._clip(c), 0.0); on_t = 1.0 # already sitting exactly like this
	if h.cur != c: var ph := fposmod(turn_ / TAU, 1.0); h.play(c, 1.0); h.ap.seek(ph * h.ap.current_animation_length); on_t = 0.0
	var L := maxf(h.ap.current_animation_length, .01); on_t += dt
	if on_t < .30: h.ap.speed_scale = 1.0; turn_ += dt / L * TAU - (turn_ - turn_was); turn_was = turn_; return # the pose blends in while the legs keep turning
	turn_was = turn_; h.ap.speed_scale = 0.0; h.ap.seek(fposmod(turn_ / TAU, 1.0) * L, true)
## A leg over, and off again. He stands beside it before and sits in the saddle after.
func mount() -> void:
	var p := w.player; var h := p.h
	if kind == "scoot" or on: hop_on(); return
	var to := global_position + global_basis * Vector3(-.42, 0, .12); to.y = p.global_position.y; var far := p.global_position.distance_to(to); h.flex.stop(); body.rotation.z = 0.0
	if far > .12:
		var s := clampf(far / 2.6, .12, .6); var d := to - p.global_position; h.play("walk", 1.0); p.rotation.y = atan2(-d.x, -d.z); var tw := create_tween(); tw.tween_property(p, "global_position", to, s)
		tw.parallel().tween_property(p, "rotation:y", p.rotation.y + wrapf(rotation.y - p.rotation.y, -PI, PI), .14).set_delay(s - .12); await tw.finished
	p.global_position = Vector3(global_position.x, to.y, global_position.z); p.rotation.y = rotation.y; h.play("mount", 1.0, true); Au.play("clunk", 1.3, -8); await get_tree().create_timer(.88).timeout; turn_ = 0.0; turn_was = 0.0; hop_on()
func dismount() -> void:
	if not on: return
	var h := w.player.h
	if kind == "scoot" or v > 4.0 or not w.player.grounded: hop_off(); return
	v = 0.0; w.player.velocity = Vector3.ZERO; h.flex.stop(); lean = 0.0; wheel = 0.0; bar.basis = Basis.IDENTITY; h.flex.bars = Transform3D.IDENTITY; h.rotation.z = 0.0; body.rotation.z = 0.0; rotation.z = 0.0; h.play("mount", 1.0, true); h.ap.play_backwards(h._clip("mount"), .12); Au.play("clunk", 1.2, -8); await get_tree().create_timer(.88).timeout; hop_off()
